#!/usr/bin/env python3
"""
gen_part5_looper_thermal_crown.py
Generates part5_looper_thermal_crown.st for FB_Metallurgy_HotStripMill_7Stand_DynamicLooper_HydraulicAGC
Target size: ~100,000 characters
"""

def generate_part5():
    lines = []
    lines.append("(* =================================================================================================== *)")
    lines.append("(* PHASE 4: DYNAMIC INTER-STAND LOOPERS & 2D WORK ROLL THERMAL CROWN / BENDING OBSERVER                *)")
    lines.append("(* Loopers L1 to L6 Dynamics, Tension Observer, 112-Node Finite-Difference Heat Diffusion & Legendre    *)")
    lines.append("(* =================================================================================================== *)")
    lines.append("")

    # Loopers L1 to L6
    for j in range(1, 7):
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* LOOPER L{j}: INTER-STAND DYNAMIC TENSION & POSITION MIMO OBSERVER (STAND F{j} TO F{j+1})             *)")
        lines.append(f"(* --------------------------------------------------------------------------------------------------- *)")
        lines.append(f"fTempRealCalc1 := fL{j}_LooperArmAngle * 3.14159265 / 180.0; (* Looper Arm Angle [rad] *)")
        lines.append(f"fTempRealCalc2 := ((fL{j}_LooperHydPress_Cap * 1.0E5 * 3.14159265 * fL{j}_CylinderBoreDiameter * fL{j}_CylinderBoreDiameter * 0.25) - (fL{j}_LooperHydPress_Rod * 1.0E5 * 3.14159265 * (fL{j}_CylinderBoreDiameter * fL{j}_CylinderBoreDiameter - fL{j}_CylinderRodDiameter * fL{j}_CylinderRodDiameter) * 0.25)); (* Hyd Force [N] *)")
        lines.append(f"fTempRealCalc3 := fTempRealCalc2 * 0.220 * COS(MAX(0.05, fTempRealCalc1 - 0.15)); (* Drive Torque [Nm] *)")
        lines.append(f"fTempRealCalc4 := fL{j}_ArmDeadWeight_kg * 9.81 * (fL{j}_ArmLength_R * 0.5) * COS(fTempRealCalc1); (* Tare Torque [Nm] *)")
        lines.append(f"fTempRealCalc2 := MAX(100.0, fTempRealCalc3 - fTempRealCalc4); (* Net Tension Torque [Nm] *)")
        lines.append(f"fTempRealCalc1 := 2.0 * fL{j}_ArmLength_R * SIN(MAX(0.08, fTempRealCalc1)) * 0.885;")
        lines.append(f"fL{j}_TensionFilter_State := fL{j}_TensionFilter_State + (((fTempRealCalc2 / MAX(0.05, fTempRealCalc1) * 0.001) - fL{j}_TensionFilter_State) * (fCycleTime_dt / 0.025));")
        lines.append(f"fTempRealCalc3 := MAX(500.0, fRefExitWidth) * MAX(1.0, fF{j}_CalculatedExitThick_h); (* Strip Area [mm2] *)")
        lines.append(f"fL{j}_EstimatedSpecificTension := (fL{j}_TensionFilter_State * 1000.0) / fTempRealCalc3; (* Specific Tension [MPa] *)")
        lines.append(f"fL{j}_EstimatedStripStorageLen := 2.0 * SQRT(2.25 + EXPT(fL{j}_ArmLength_R * SIN(fTempRealCalc1), 2.0)) - 3.0; (* Loop Storage [m] *)")
        lines.append(f"fTempRealCalc1 := fL{j}_TargetLooperAngle - fL{j}_LooperArmAngle; (* Angle Error [deg] *)")
        lines.append(f"fL{j}_AngleIntegralError := LIMIT(-25.0, fL{j}_AngleIntegralError + (fTempRealCalc1 * fCycleTime_dt), 25.0);")
        lines.append(f"fL{j}_CmdHydServoValve := LIMIT(-40.0, (fTempRealCalc1 * 2.85) + (fL{j}_AngleIntegralError * 0.45), 40.0);")
        lines.append(f"fTempRealCalc2 := fL{j}_TargetSpecificTension - fL{j}_EstimatedSpecificTension; (* Tension Error [MPa] *)")
        lines.append(f"fL{j}_TensionIntegralError := LIMIT(-50.0, fL{j}_TensionIntegralError + (fTempRealCalc2 * fCycleTime_dt), 50.0);")
        lines.append(f"fL{j}_CmdDownstreamSpeedTrim := LIMIT(-25.0, (fTempRealCalc2 * 0.85) + (fL{j}_TensionIntegralError * 0.12), 25.0);")
        lines.append(f"fF{j+1}_CmdMainMotorSpeedTrim := fL{j}_CmdDownstreamSpeedTrim;")
        lines.append("")

    # Work Roll 2D Thermal Crown & Roll Wear Observer (Stands F1 to F7, 16 Slices Each)
    lines.append("(* =================================================================================================== *)")
    lines.append("(* 2D WORK ROLL THERMAL CROWN & WEAR MODEL (16 AXIAL BARREL SLICES PER STAND, F1 TO F7)                 *)")
    lines.append("(* Radial Heat Diffusion, Strip Contact Influx, Spray Convective Extraction & Archard Wear              *)")
    lines.append("(* =================================================================================================== *)")
    
    for i in range(1, 8):
        lines.append(f"(* Stand F{i}: 16 Axial Slices Work Roll Barrel Thermal & Profile Calculations *)")
        for k in range(1, 17):
            z_pos = -937.5 + (k - 1) * 125.0
            xi = z_pos / 1000.0
            lines.append(f"(* Stand F{i} Slice #{k:02d} (z = {z_pos:+.1f} mm) *)")
            lines.append(f"IF ABS({z_pos:.1f}) <= (fRefExitWidth * 0.5) THEN")
            lines.append(f"    fTempRealCalc1 := 28500.0 * (1.0 - 0.15 * EXPT({xi:.3f}, 2.0)); (* Strip Contact Heat [W/m2] *)")
            lines.append(f"ELSE")
            lines.append(f"    fTempRealCalc1 := 0.0; (* Outside Strip Width *)")
            lines.append(f"END_IF;")
            lines.append(f"fTempRealCalc2 := fRollCoolingConvectionCoeff * (arrF{i}_RollTemp_Surface[{k}] - fF{i}_RollCoolingWaterTemp); (* Spray Heat [W/m2] *)")
            lines.append(f"fTempRealCalc3 := (arrF{i}_RollTemp_Core[{k}] - arrF{i}_RollTemp_Surface[{k}]) * 18.5;")
            lines.append(f"arrF{i}_RollTemp_Surface[{k}] := arrF{i}_RollTemp_Surface[{k}] + (((fTempRealCalc1 - fTempRealCalc2 + fTempRealCalc3) / (fStripDensityHot * 480.0 * 0.025)) * fCycleTime_dt);")
            lines.append(f"arrF{i}_RollTemp_Core[{k}] := arrF{i}_RollTemp_Core[{k}] + (((arrF{i}_RollTemp_Surface[{k}] - arrF{i}_RollTemp_Core[{k}]) * 0.085) * fCycleTime_dt);")
            lines.append(f"arrF{i}_ThermalCrownProfile_um[{k}] := fThermalExpansionCoeffRoll * fF{i}_WorkRollRadiusNominal * (arrF{i}_RollTemp_Surface[{k}] - fReferenceAmbientTemp) * 1000.0;")
            lines.append(f"arrF{i}_RollWearProfile_um[{k}] := arrF{i}_RollWearProfile_um[{k}] + ((fRollWearCoefficient * fF{i}_TotalRollForce_kN * 0.0625 * fRefMasterMillSpeed / 450.0) * fCycleTime_dt * 1000.0);")
            lines.append(f"arrF{i}_NetRollProfile_um[{k}] := arrF{i}_ThermalCrownProfile_um[{k}] - arrF{i}_RollWearProfile_um[{k}];")
        
        # Legendre Crown Extraction
        lines.append(f"(* Stand F{i} Legendre Crown Coefficients C2 (Parabolic) & C4 (Quarter-Buckle) *)")
        lines.append(f"fF{i}_CalculatedCrown_C2 := ((arrF{i}_NetRollProfile_um[8] + arrF{i}_NetRollProfile_um[9]) * 0.5) - ((arrF{i}_NetRollProfile_um[1] + arrF{i}_NetRollProfile_um[16]) * 0.5);")
        lines.append(f"fF{i}_CalculatedCrown_C4 := ((arrF{i}_NetRollProfile_um[4] + arrF{i}_NetRollProfile_um[13]) * 0.5) - ((arrF{i}_NetRollProfile_um[1] + arrF{i}_NetRollProfile_um[8] + arrF{i}_NetRollProfile_um[9] + arrF{i}_NetRollProfile_um[16]) * 0.25);")
        lines.append("")

    # Strip Exit Profile & Flatness Residual Metric
    lines.append("(* Exit Strip Profile Crown & Residual Flatness *)")
    lines.append("fExitStripProfileCrownC2_um := fF7_CalculatedCrown_C2;")
    lines.append("fExitStripProfileCrownC4_um := fF7_CalculatedCrown_C4;")
    lines.append("fExitStripResidualFlatness_I := ((fExitStripProfileCrownC2_um - fRefStripTargetCrown_C2) * 1.25) + (fExitStripProfileCrownC4_um * 0.85);")
    lines.append("")

    # Multi-Zone Descaling & Strip Cooling Controls
    lines.append("(* Multi-Zone Strip Cooling Spray Controls *)")
    lines.append("fTempRealCalc1 := fExitFinishingTempVoted_degC - fRefFinishingTemp_FDT;")
    lines.append("fDescalingHeaderControlCmd := 100.0;")
    lines.append("fInterstandCoolingDuty_F1F2 := LIMIT(10.0, 50.0 + (fTempRealCalc1 * 0.8), 100.0);")
    lines.append("fInterstandCoolingDuty_F2F3 := LIMIT(10.0, 50.0 + (fTempRealCalc1 * 0.8), 100.0);")
    lines.append("fInterstandCoolingDuty_F3F4 := LIMIT(10.0, 45.0 + (fTempRealCalc1 * 0.7), 100.0);")
    lines.append("fInterstandCoolingDuty_F4F5 := LIMIT(10.0, 40.0 + (fTempRealCalc1 * 0.6), 100.0);")
    lines.append("fInterstandCoolingDuty_F5F6 := LIMIT(10.0, 35.0 + (fTempRealCalc1 * 0.5), 100.0);")
    lines.append("fInterstandCoolingDuty_F6F7 := LIMIT(10.0, 30.0 + (fTempRealCalc1 * 0.4), 100.0);")
    lines.append("")

    content = "\n".join(lines)
    out_path = "scratch/hot_strip_mill_7stand/part5_looper_thermal_crown.st"
    with open(out_path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Generated {out_path} with {len(content):,} chars and {len(lines)} lines.")

if __name__ == "__main__":
    generate_part5()
