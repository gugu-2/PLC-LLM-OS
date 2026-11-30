(* =================================================================================================== *)
(* PHASE 3: BISRA GAUGE METER, ROLL ECCENTRICITY FILTERING & DYNAMIC HYDRAULIC AGC (F1 TO F7)          *)
(* Sims Hot Rolling Mechanics, Hitchcock Flattening, Feedforward Gauge Control & Non-Linear Servos    *)
(* =================================================================================================== *)

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F1: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 38.50 mm -> 24.00 mm | Modulus M = 5150.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F1 Summed Actual Total Roll Force [kN] *)
fF1_TotalRollForce_kN := fF1_RollForceLoadCell_DS + fF1_RollForceLoadCell_OS;
fTempRealCalc1 := fF1_RollForceLoadCell_DS - fF1_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F1 *)
fTempRealCalc2 := MAX(0.10, 38.500 - 24.000); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF1_WorkRollRadiusNominal * (1.0 + (fF1_HitchcockConstant * fF1_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F1 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 38.500 / MAX(0.5, 24.000)));
(* Strip Surface Speed at Stand F1 [m/s] *)
fTempRealCalc2 := (fF1_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF1_WorkRollRadiusNominal / 60000.0) * (1.0 + fF1_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F1 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF1_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF1_WorkRollRadiusNominal / fF1_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF1_EccentricityFilter_x1 := fF1_EccentricityFilter_x1 + (fF1_EccentricityFilter_x2 * fCycleTime_dt);
fF1_EccentricityFilter_x2 := fF1_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF1_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF1_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF1_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF1_RollEccentricityMag := SQRT((fF1_EccentricityFilter_x1 * fF1_EccentricityFilter_x1) + (fF1_EccentricityFilter_x2 * fF1_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF1_RollGapEccentricityComp := - (fF1_EccentricityFilter_x1 / fF1_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF1_RollGapEccentricityComp > 120.0 THEN
    fF1_RollGapEccentricityComp := 120.0;
ELSIF fF1_RollGapEccentricityComp < -120.0 THEN
    fF1_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F1 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF1_CylinderLVDT_Pos_DS + fF1_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF1_TotalRollForce_kN - 20000.0) / fF1_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF1_CalculatedCrown_C2 * 0.001) - (arrF1_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF1_CalculatedExitThick_h := fF1_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF1_RollGapEccentricityComp * 0.001);

(* Stand F1 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF1_CmdRollGapPosition_DS - fF1_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF1_CmdRollGapPosition_OS - fF1_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF1_CylPressure_Cap_DS));
fF1_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF1_CylPressure_Cap_OS));
fF1_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF1_CmdServoValve_DS > 40.0 THEN
    fF1_CmdServoValve_DS := 40.0;
ELSIF fF1_CmdServoValve_DS < -40.0 THEN
    fF1_CmdServoValve_DS := -40.0;
END_IF;
IF fF1_CmdServoValve_OS > 40.0 THEN
    fF1_CmdServoValve_OS := 40.0;
ELSIF fF1_CmdServoValve_OS < -40.0 THEN
    fF1_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F1 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF1_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF1_RollForceLoadCell_DS - fF1_RollForceLoadCell_OS) * 0.0125;
fF1_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF1_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF1_CmdWorkRollBending_DS > 260.0 THEN
    fF1_CmdWorkRollBending_DS := 260.0;
ELSIF fF1_CmdWorkRollBending_DS < 20.0 THEN
    fF1_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF1_CmdWorkRollBending_OS > 260.0 THEN
    fF1_CmdWorkRollBending_OS := 260.0;
ELSIF fF1_CmdWorkRollBending_OS < 20.0 THEN
    fF1_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF1_CmdWorkRollShiftPos := (fF1_CalculatedCrown_C4 * 1.45);
IF fF1_CmdWorkRollShiftPos > 150.0 THEN
    fF1_CmdWorkRollShiftPos := 150.0;
ELSIF fF1_CmdWorkRollShiftPos < -150.0 THEN
    fF1_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F2: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 24.00 mm -> 15.50 mm | Modulus M = 5500.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F2 Summed Actual Total Roll Force [kN] *)
fF2_TotalRollForce_kN := fF2_RollForceLoadCell_DS + fF2_RollForceLoadCell_OS;
fTempRealCalc1 := fF2_RollForceLoadCell_DS - fF2_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F2 *)
fTempRealCalc2 := MAX(0.10, 24.000 - 15.500); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF2_WorkRollRadiusNominal * (1.0 + (fF2_HitchcockConstant * fF2_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F2 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 24.000 / MAX(0.5, 15.500)));
(* Strip Surface Speed at Stand F2 [m/s] *)
fTempRealCalc2 := (fF2_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF2_WorkRollRadiusNominal / 60000.0) * (1.0 + fF2_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F2 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF2_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF2_WorkRollRadiusNominal / fF2_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF2_EccentricityFilter_x1 := fF2_EccentricityFilter_x1 + (fF2_EccentricityFilter_x2 * fCycleTime_dt);
fF2_EccentricityFilter_x2 := fF2_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF2_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF2_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF2_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF2_RollEccentricityMag := SQRT((fF2_EccentricityFilter_x1 * fF2_EccentricityFilter_x1) + (fF2_EccentricityFilter_x2 * fF2_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF2_RollGapEccentricityComp := - (fF2_EccentricityFilter_x1 / fF2_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF2_RollGapEccentricityComp > 120.0 THEN
    fF2_RollGapEccentricityComp := 120.0;
ELSIF fF2_RollGapEccentricityComp < -120.0 THEN
    fF2_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F2 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF2_CylinderLVDT_Pos_DS + fF2_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF2_TotalRollForce_kN - 20000.0) / fF2_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF2_CalculatedCrown_C2 * 0.001) - (arrF2_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF2_CalculatedExitThick_h := fF2_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF2_RollGapEccentricityComp * 0.001);

(* Stand F2 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF2_CmdRollGapPosition_DS - fF2_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF2_CmdRollGapPosition_OS - fF2_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF2_CylPressure_Cap_DS));
fF2_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF2_CylPressure_Cap_OS));
fF2_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF2_CmdServoValve_DS > 40.0 THEN
    fF2_CmdServoValve_DS := 40.0;
ELSIF fF2_CmdServoValve_DS < -40.0 THEN
    fF2_CmdServoValve_DS := -40.0;
END_IF;
IF fF2_CmdServoValve_OS > 40.0 THEN
    fF2_CmdServoValve_OS := 40.0;
ELSIF fF2_CmdServoValve_OS < -40.0 THEN
    fF2_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F2 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF2_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF2_RollForceLoadCell_DS - fF2_RollForceLoadCell_OS) * 0.0125;
fF2_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF2_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF2_CmdWorkRollBending_DS > 260.0 THEN
    fF2_CmdWorkRollBending_DS := 260.0;
ELSIF fF2_CmdWorkRollBending_DS < 20.0 THEN
    fF2_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF2_CmdWorkRollBending_OS > 260.0 THEN
    fF2_CmdWorkRollBending_OS := 260.0;
ELSIF fF2_CmdWorkRollBending_OS < 20.0 THEN
    fF2_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF2_CmdWorkRollShiftPos := (fF2_CalculatedCrown_C4 * 1.45);
IF fF2_CmdWorkRollShiftPos > 150.0 THEN
    fF2_CmdWorkRollShiftPos := 150.0;
ELSIF fF2_CmdWorkRollShiftPos < -150.0 THEN
    fF2_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F3: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 15.50 mm -> 9.80 mm | Modulus M = 5850.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F3 Summed Actual Total Roll Force [kN] *)
fF3_TotalRollForce_kN := fF3_RollForceLoadCell_DS + fF3_RollForceLoadCell_OS;
fTempRealCalc1 := fF3_RollForceLoadCell_DS - fF3_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F3 *)
fTempRealCalc2 := MAX(0.10, 15.500 - 9.800); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF3_WorkRollRadiusNominal * (1.0 + (fF3_HitchcockConstant * fF3_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F3 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 15.500 / MAX(0.5, 9.800)));
(* Strip Surface Speed at Stand F3 [m/s] *)
fTempRealCalc2 := (fF3_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF3_WorkRollRadiusNominal / 60000.0) * (1.0 + fF3_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F3 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF3_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF3_WorkRollRadiusNominal / fF3_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF3_EccentricityFilter_x1 := fF3_EccentricityFilter_x1 + (fF3_EccentricityFilter_x2 * fCycleTime_dt);
fF3_EccentricityFilter_x2 := fF3_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF3_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF3_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF3_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF3_RollEccentricityMag := SQRT((fF3_EccentricityFilter_x1 * fF3_EccentricityFilter_x1) + (fF3_EccentricityFilter_x2 * fF3_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF3_RollGapEccentricityComp := - (fF3_EccentricityFilter_x1 / fF3_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF3_RollGapEccentricityComp > 120.0 THEN
    fF3_RollGapEccentricityComp := 120.0;
ELSIF fF3_RollGapEccentricityComp < -120.0 THEN
    fF3_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F3 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF3_CylinderLVDT_Pos_DS + fF3_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF3_TotalRollForce_kN - 20000.0) / fF3_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF3_CalculatedCrown_C2 * 0.001) - (arrF3_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF3_CalculatedExitThick_h := fF3_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF3_RollGapEccentricityComp * 0.001);

(* Stand F3 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF3_CmdRollGapPosition_DS - fF3_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF3_CmdRollGapPosition_OS - fF3_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF3_CylPressure_Cap_DS));
fF3_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF3_CylPressure_Cap_OS));
fF3_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF3_CmdServoValve_DS > 40.0 THEN
    fF3_CmdServoValve_DS := 40.0;
ELSIF fF3_CmdServoValve_DS < -40.0 THEN
    fF3_CmdServoValve_DS := -40.0;
END_IF;
IF fF3_CmdServoValve_OS > 40.0 THEN
    fF3_CmdServoValve_OS := 40.0;
ELSIF fF3_CmdServoValve_OS < -40.0 THEN
    fF3_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F3 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF3_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF3_RollForceLoadCell_DS - fF3_RollForceLoadCell_OS) * 0.0125;
fF3_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF3_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF3_CmdWorkRollBending_DS > 260.0 THEN
    fF3_CmdWorkRollBending_DS := 260.0;
ELSIF fF3_CmdWorkRollBending_DS < 20.0 THEN
    fF3_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF3_CmdWorkRollBending_OS > 260.0 THEN
    fF3_CmdWorkRollBending_OS := 260.0;
ELSIF fF3_CmdWorkRollBending_OS < 20.0 THEN
    fF3_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF3_CmdWorkRollShiftPos := (fF3_CalculatedCrown_C4 * 1.45);
IF fF3_CmdWorkRollShiftPos > 150.0 THEN
    fF3_CmdWorkRollShiftPos := 150.0;
ELSIF fF3_CmdWorkRollShiftPos < -150.0 THEN
    fF3_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F4: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 9.80 mm -> 6.20 mm | Modulus M = 6200.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F4 Uses High-Integrity 2oo3 TMR Voted Total Roll Force *)
fF4_TotalRollForce_kN := fF4_TotalRollForce_kN; (* Assigned by TMR Triad 2 *)
fTempRealCalc1 := fF4_RollForceLoadCell_DS - fF4_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F4 *)
fTempRealCalc2 := MAX(0.10, 9.800 - 6.200); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF4_WorkRollRadiusNominal * (1.0 + (fF4_HitchcockConstant * fF4_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F4 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 9.800 / MAX(0.5, 6.200)));
(* Strip Surface Speed at Stand F4 [m/s] *)
fTempRealCalc2 := (fF4_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF4_WorkRollRadiusNominal / 60000.0) * (1.0 + fF4_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F4 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF4_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF4_WorkRollRadiusNominal / fF4_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF4_EccentricityFilter_x1 := fF4_EccentricityFilter_x1 + (fF4_EccentricityFilter_x2 * fCycleTime_dt);
fF4_EccentricityFilter_x2 := fF4_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF4_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF4_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF4_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF4_RollEccentricityMag := SQRT((fF4_EccentricityFilter_x1 * fF4_EccentricityFilter_x1) + (fF4_EccentricityFilter_x2 * fF4_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF4_RollGapEccentricityComp := - (fF4_EccentricityFilter_x1 / fF4_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF4_RollGapEccentricityComp > 120.0 THEN
    fF4_RollGapEccentricityComp := 120.0;
ELSIF fF4_RollGapEccentricityComp < -120.0 THEN
    fF4_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F4 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF4_CylinderLVDT_Pos_DS + fF4_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF4_TotalRollForce_kN - 20000.0) / fF4_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF4_CalculatedCrown_C2 * 0.001) - (arrF4_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF4_CalculatedExitThick_h := fF4_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF4_RollGapEccentricityComp * 0.001);

(* Stand F4 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF4_CmdRollGapPosition_DS - fF4_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF4_CmdRollGapPosition_OS - fF4_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF4_CylPressure_Cap_DS));
fF4_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF4_CylPressure_Cap_OS));
fF4_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF4_CmdServoValve_DS > 40.0 THEN
    fF4_CmdServoValve_DS := 40.0;
ELSIF fF4_CmdServoValve_DS < -40.0 THEN
    fF4_CmdServoValve_DS := -40.0;
END_IF;
IF fF4_CmdServoValve_OS > 40.0 THEN
    fF4_CmdServoValve_OS := 40.0;
ELSIF fF4_CmdServoValve_OS < -40.0 THEN
    fF4_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F4 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF4_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF4_RollForceLoadCell_DS - fF4_RollForceLoadCell_OS) * 0.0125;
fF4_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF4_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF4_CmdWorkRollBending_DS > 260.0 THEN
    fF4_CmdWorkRollBending_DS := 260.0;
ELSIF fF4_CmdWorkRollBending_DS < 20.0 THEN
    fF4_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF4_CmdWorkRollBending_OS > 260.0 THEN
    fF4_CmdWorkRollBending_OS := 260.0;
ELSIF fF4_CmdWorkRollBending_OS < 20.0 THEN
    fF4_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF4_CmdWorkRollShiftPos := (fF4_CalculatedCrown_C4 * 1.45);
IF fF4_CmdWorkRollShiftPos > 150.0 THEN
    fF4_CmdWorkRollShiftPos := 150.0;
ELSIF fF4_CmdWorkRollShiftPos < -150.0 THEN
    fF4_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F5: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 6.20 mm -> 4.10 mm | Modulus M = 6550.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F5 Summed Actual Total Roll Force [kN] *)
fF5_TotalRollForce_kN := fF5_RollForceLoadCell_DS + fF5_RollForceLoadCell_OS;
fTempRealCalc1 := fF5_RollForceLoadCell_DS - fF5_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F5 *)
fTempRealCalc2 := MAX(0.10, 6.200 - 4.100); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF5_WorkRollRadiusNominal * (1.0 + (fF5_HitchcockConstant * fF5_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F5 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 6.200 / MAX(0.5, 4.100)));
(* Strip Surface Speed at Stand F5 [m/s] *)
fTempRealCalc2 := (fF5_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF5_WorkRollRadiusNominal / 60000.0) * (1.0 + fF5_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F5 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF5_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF5_WorkRollRadiusNominal / fF5_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF5_EccentricityFilter_x1 := fF5_EccentricityFilter_x1 + (fF5_EccentricityFilter_x2 * fCycleTime_dt);
fF5_EccentricityFilter_x2 := fF5_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF5_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF5_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF5_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF5_RollEccentricityMag := SQRT((fF5_EccentricityFilter_x1 * fF5_EccentricityFilter_x1) + (fF5_EccentricityFilter_x2 * fF5_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF5_RollGapEccentricityComp := - (fF5_EccentricityFilter_x1 / fF5_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF5_RollGapEccentricityComp > 120.0 THEN
    fF5_RollGapEccentricityComp := 120.0;
ELSIF fF5_RollGapEccentricityComp < -120.0 THEN
    fF5_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F5 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF5_CylinderLVDT_Pos_DS + fF5_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF5_TotalRollForce_kN - 20000.0) / fF5_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF5_CalculatedCrown_C2 * 0.001) - (arrF5_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF5_CalculatedExitThick_h := fF5_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF5_RollGapEccentricityComp * 0.001);

(* Stand F5 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF5_CmdRollGapPosition_DS - fF5_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF5_CmdRollGapPosition_OS - fF5_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF5_CylPressure_Cap_DS));
fF5_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF5_CylPressure_Cap_OS));
fF5_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF5_CmdServoValve_DS > 40.0 THEN
    fF5_CmdServoValve_DS := 40.0;
ELSIF fF5_CmdServoValve_DS < -40.0 THEN
    fF5_CmdServoValve_DS := -40.0;
END_IF;
IF fF5_CmdServoValve_OS > 40.0 THEN
    fF5_CmdServoValve_OS := 40.0;
ELSIF fF5_CmdServoValve_OS < -40.0 THEN
    fF5_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F5 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF5_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF5_RollForceLoadCell_DS - fF5_RollForceLoadCell_OS) * 0.0125;
fF5_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF5_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF5_CmdWorkRollBending_DS > 260.0 THEN
    fF5_CmdWorkRollBending_DS := 260.0;
ELSIF fF5_CmdWorkRollBending_DS < 20.0 THEN
    fF5_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF5_CmdWorkRollBending_OS > 260.0 THEN
    fF5_CmdWorkRollBending_OS := 260.0;
ELSIF fF5_CmdWorkRollBending_OS < 20.0 THEN
    fF5_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF5_CmdWorkRollShiftPos := (fF5_CalculatedCrown_C4 * 1.45);
IF fF5_CmdWorkRollShiftPos > 150.0 THEN
    fF5_CmdWorkRollShiftPos := 150.0;
ELSIF fF5_CmdWorkRollShiftPos < -150.0 THEN
    fF5_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F6: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 4.10 mm -> 3.00 mm | Modulus M = 6900.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F6 Summed Actual Total Roll Force [kN] *)
fF6_TotalRollForce_kN := fF6_RollForceLoadCell_DS + fF6_RollForceLoadCell_OS;
fTempRealCalc1 := fF6_RollForceLoadCell_DS - fF6_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F6 *)
fTempRealCalc2 := MAX(0.10, 4.100 - 3.000); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF6_WorkRollRadiusNominal * (1.0 + (fF6_HitchcockConstant * fF6_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F6 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 4.100 / MAX(0.5, 3.000)));
(* Strip Surface Speed at Stand F6 [m/s] *)
fTempRealCalc2 := (fF6_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF6_WorkRollRadiusNominal / 60000.0) * (1.0 + fF6_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F6 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF6_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF6_WorkRollRadiusNominal / fF6_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF6_EccentricityFilter_x1 := fF6_EccentricityFilter_x1 + (fF6_EccentricityFilter_x2 * fCycleTime_dt);
fF6_EccentricityFilter_x2 := fF6_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF6_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF6_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF6_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF6_RollEccentricityMag := SQRT((fF6_EccentricityFilter_x1 * fF6_EccentricityFilter_x1) + (fF6_EccentricityFilter_x2 * fF6_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF6_RollGapEccentricityComp := - (fF6_EccentricityFilter_x1 / fF6_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF6_RollGapEccentricityComp > 120.0 THEN
    fF6_RollGapEccentricityComp := 120.0;
ELSIF fF6_RollGapEccentricityComp < -120.0 THEN
    fF6_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F6 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF6_CylinderLVDT_Pos_DS + fF6_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF6_TotalRollForce_kN - 20000.0) / fF6_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF6_CalculatedCrown_C2 * 0.001) - (arrF6_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF6_CalculatedExitThick_h := fF6_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF6_RollGapEccentricityComp * 0.001);

(* Stand F6 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF6_CmdRollGapPosition_DS - fF6_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF6_CmdRollGapPosition_OS - fF6_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF6_CylPressure_Cap_DS));
fF6_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF6_CylPressure_Cap_OS));
fF6_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF6_CmdServoValve_DS > 40.0 THEN
    fF6_CmdServoValve_DS := 40.0;
ELSIF fF6_CmdServoValve_DS < -40.0 THEN
    fF6_CmdServoValve_DS := -40.0;
END_IF;
IF fF6_CmdServoValve_OS > 40.0 THEN
    fF6_CmdServoValve_OS := 40.0;
ELSIF fF6_CmdServoValve_OS < -40.0 THEN
    fF6_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F6 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF6_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF6_RollForceLoadCell_DS - fF6_RollForceLoadCell_OS) * 0.0125;
fF6_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF6_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF6_CmdWorkRollBending_DS > 260.0 THEN
    fF6_CmdWorkRollBending_DS := 260.0;
ELSIF fF6_CmdWorkRollBending_DS < 20.0 THEN
    fF6_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF6_CmdWorkRollBending_OS > 260.0 THEN
    fF6_CmdWorkRollBending_OS := 260.0;
ELSIF fF6_CmdWorkRollBending_OS < 20.0 THEN
    fF6_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF6_CmdWorkRollShiftPos := (fF6_CalculatedCrown_C4 * 1.45);
IF fF6_CmdWorkRollShiftPos > 150.0 THEN
    fF6_CmdWorkRollShiftPos := 150.0;
ELSIF fF6_CmdWorkRollShiftPos < -150.0 THEN
    fF6_CmdWorkRollShiftPos := -150.0;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* STAND F7: HIGH-SPEED HYDRAULIC AGC & GAUGE METER MECHANICS                                        *)
(* Nominal Reduction: 3.00 mm -> 2.50 mm | Modulus M = 7250.0 kN/mm               *)
(* --------------------------------------------------------------------------------------------------- *)
(* Stand F7 Summed Actual Total Roll Force [kN] *)
fF7_TotalRollForce_kN := fF7_RollForceLoadCell_DS + fF7_RollForceLoadCell_OS;
fTempRealCalc1 := fF7_RollForceLoadCell_DS - fF7_RollForceLoadCell_OS; (* Roll Tilt Differential Force [kN] *)

(* Sims Mechanics & Hitchcock Roll Flattening for Stand F7 *)
fTempRealCalc2 := MAX(0.10, 3.000 - 2.500); (* Draft Delta h [mm] *)
(* Deformed Roll Radius R prime using Hitchcock formula [mm] *)
fTempRealCalc3 := fF7_WorkRollRadiusNominal * (1.0 + (fF7_HitchcockConstant * fF7_TotalRollForce_kN / (MAX(500.0, fRefExitWidth) * fTempRealCalc2)));
(* Projected Arc of Contact Length Lc = SQRT(R prime * Delta h) [mm] *)
fTempRealCalc4 := SQRT(MAX(1.0, fTempRealCalc3 * fTempRealCalc2));

(* Stand F7 Hot Flow Stress via Shida Model Calibration [MPa] *)
(* Logarithmic True Strain: ln(h_in / h_out) *)
fTempRealCalc1 := LN(MAX(1.01, 3.000 / MAX(0.5, 2.500)));
(* Strip Surface Speed at Stand F7 [m/s] *)
fTempRealCalc2 := (fF7_MainMotorSpeedFeedback * 2.0 * 3.14159265 * fF7_WorkRollRadiusNominal / 60000.0) * (1.0 + fF7_ForwardSlipCoeff);
(* Effective Mean Strain Rate [1/s] *)
fTempRealCalc3 := (fTempRealCalc2 * 1000.0 / MAX(1.0, fTempRealCalc4)) * fTempRealCalc1;
(* Hot Yield Flow Stress Evaluation based on Temperature & Carbon Content [MPa] *)
fTempRealCalc4 := fSteelGradeFlowStressBase * EXP(-0.0028 * (fRefFinishingTemp_FDT - 850.0)) * (1.0 + 0.35 * fSteelGradeCarbonContent) * EXPT(MAX(0.01, fTempRealCalc1), 0.22) * EXPT(MAX(0.1, fTempRealCalc3), 0.13);

(* Stand F7 Backup Roll Rotational Eccentricity Dynamic Bandpass Filter *)
(* Backup Roll Angular Velocity [rad/s] *)
fTempRealCalc1 := (fF7_MainMotorSpeedFeedback * 2.0 * 3.14159265 / 60.0) * (fF7_WorkRollRadiusNominal / fF7_BackupRollRadiusNominal);
(* Discrete 2nd-Order Resonator State Updates *)
fF7_EccentricityFilter_x1 := fF7_EccentricityFilter_x1 + (fF7_EccentricityFilter_x2 * fCycleTime_dt);
fF7_EccentricityFilter_x2 := fF7_EccentricityFilter_x2 + ((- (fTempRealCalc1 * fTempRealCalc1 * fF7_EccentricityFilter_x1) - (2.0 * 0.08 * fTempRealCalc1 * fF7_EccentricityFilter_x2) + (2.0 * 0.08 * fTempRealCalc1 * (fF7_TotalRollForce_kN - 25000.0) * 0.001)) * fCycleTime_dt);
fF7_RollEccentricityMag := SQRT((fF7_EccentricityFilter_x1 * fF7_EccentricityFilter_x1) + (fF7_EccentricityFilter_x2 * fF7_EccentricityFilter_x2 / MAX(0.01, fTempRealCalc1 * fTempRealCalc1)));
(* Eccentricity Roll Gap Compensation Offset [um] *)
fF7_RollGapEccentricityComp := - (fF7_EccentricityFilter_x1 / fF7_MillModulus_M) * 1000.0;
(* Limit Maximum Eccentricity Compensation to +/- 120 um *)
IF fF7_RollGapEccentricityComp > 120.0 THEN
    fF7_RollGapEccentricityComp := 120.0;
ELSIF fF7_RollGapEccentricityComp < -120.0 THEN
    fF7_RollGapEccentricityComp := -120.0;
END_IF;

(* Stand F7 BISRA Mill Spring Gauge Meter Equation *)
(* Average Cylinder Mechanical Position [mm] *)
fTempRealCalc1 := (fF7_CylinderLVDT_Pos_DS + fF7_CylinderLVDT_Pos_OS) * 0.5;
(* Mill Housing Elastic Stretch: Delta F / M [mm] *)
fTempRealCalc2 := (fF7_TotalRollForce_kN - 20000.0) / fF7_MillModulus_M;
(* Net Work Roll Crown & Wear Correction [mm] *)
fTempRealCalc3 := (fF7_CalculatedCrown_C2 * 0.001) - (arrF7_RollWearProfile_um[8] * 0.001);
(* BISRA Computed Exit Strip Thickness [mm] *)
fF7_CalculatedExitThick_h := fF7_DatumZeroGap_S0 + fTempRealCalc1 + fTempRealCalc2 - fTempRealCalc3 + (fF7_RollGapEccentricityComp * 0.001);

(* Stand F7 Drive-Side & Operator-Side HAGC Hydraulic Servo Valve Control *)
(* Closed-Loop Gap Errors [mm] *)
fTempRealCalc1 := fF7_CmdRollGapPosition_DS - fF7_CylinderLVDT_Pos_DS; (* Error DS *)
fTempRealCalc2 := fF7_CmdRollGapPosition_OS - fF7_CylinderLVDT_Pos_OS; (* Error OS *)
(* Non-Linear Flow Square-Root Pressure Drop Compensation DS [bar] *)
fTempRealCalc3 := SQRT(MAX(15.0, 280.0 - fF7_CylPressure_Cap_DS));
fF7_CmdServoValve_DS := (fTempRealCalc1 * 28.5) / (fTempRealCalc3 / 16.73);
(* Non-Linear Flow Square-Root Pressure Drop Compensation OS [bar] *)
fTempRealCalc4 := SQRT(MAX(15.0, 280.0 - fF7_CylPressure_Cap_OS));
fF7_CmdServoValve_OS := (fTempRealCalc2 * 28.5) / (fTempRealCalc4 / 16.73);
(* Clamp Valve Current Commands to +/- 40 mA *)
IF fF7_CmdServoValve_DS > 40.0 THEN
    fF7_CmdServoValve_DS := 40.0;
ELSIF fF7_CmdServoValve_DS < -40.0 THEN
    fF7_CmdServoValve_DS := -40.0;
END_IF;
IF fF7_CmdServoValve_OS > 40.0 THEN
    fF7_CmdServoValve_OS := 40.0;
ELSIF fF7_CmdServoValve_OS < -40.0 THEN
    fF7_CmdServoValve_OS := -40.0;
END_IF;

(* Stand F7 Work Roll Bending & Leveling Pressure Commands *)
(* Baseline Symmetrical Bending Demand based on Parabolic Crown C2 [bar] *)
fTempRealCalc1 := 120.0 + (fRefStripTargetCrown_C2 - fF7_CalculatedCrown_C2) * 1.85;
(* Asymmetrical Differential Bending for Roll Leveling & Tilt Control [bar] *)
fTempRealCalc2 := (fF7_RollForceLoadCell_DS - fF7_RollForceLoadCell_OS) * 0.0125;
fF7_CmdWorkRollBending_DS := fTempRealCalc1 + fTempRealCalc2;
fF7_CmdWorkRollBending_OS := fTempRealCalc1 - fTempRealCalc2;
(* Clamp Bending Setpoints to Safe Operating Envelope [0 to 260 bar] *)
IF fF7_CmdWorkRollBending_DS > 260.0 THEN
    fF7_CmdWorkRollBending_DS := 260.0;
ELSIF fF7_CmdWorkRollBending_DS < 20.0 THEN
    fF7_CmdWorkRollBending_DS := 20.0;
END_IF;
IF fF7_CmdWorkRollBending_OS > 260.0 THEN
    fF7_CmdWorkRollBending_OS := 260.0;
ELSIF fF7_CmdWorkRollBending_OS < 20.0 THEN
    fF7_CmdWorkRollBending_OS := 20.0;
END_IF;
(* Work Roll Shifting Position Command Profile [mm] *)
fF7_CmdWorkRollShiftPos := (fF7_CalculatedCrown_C4 * 1.45);
IF fF7_CmdWorkRollShiftPos > 150.0 THEN
    fF7_CmdWorkRollShiftPos := 150.0;
ELSIF fF7_CmdWorkRollShiftPos < -150.0 THEN
    fF7_CmdWorkRollShiftPos := -150.0;
END_IF;

(* Exit Strip Thickness Error Calculation [um] *)
fExitStripThicknessError_um := (fExitStripThicknessVoted - fRefExitThickness) * 1000.0;
