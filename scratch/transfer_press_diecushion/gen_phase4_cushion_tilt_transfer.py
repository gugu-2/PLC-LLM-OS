#!/usr/bin/env python3
"""
gen_phase4_cushion_tilt_transfer.py
Generates Phase 3: 8-Point Servo-Hydraulic Active Die Cushion Force Profiling,
Dynamic Eccentric Off-Center Load Tilt Compensation, Multi-Axis Transfer Feeder Synchronization,
and Dynamic Tonnage Envelope & Hydraulic Relief Protection.
"""

def generate_cushion_tilt_transfer() -> str:
    lines = []
    lines.append("(* ============================================================================================== *)\n")
    lines.append("(* PHASE 3: 8-POINT ACTIVE DIE CUSHION PROFILING, ECCENTRIC TILT & TRANSFER SYNCHRONIZATION      *)\n")
    lines.append("(* Integrated Cyber-Physical Subsystems:                                                         *)\n")
    lines.append("(*  3.1 8-Point Dynamic Blankholder Force Profiling & Punch Impact Pre-Acceleration             *)\n")
    lines.append("(*  3.2 Closed-Loop Cushion Pin PID Dynamic Pressure Trimming & Controlled Decompression        *)\n")
    lines.append("(*  3.3 Dynamic 4-Corner Eccentric Off-Center Load Moment & Slide Tilt Compensation             *)\n")
    lines.append("(*  3.4 Multi-Axis Electronic Transfer Servo Feeder Dynamic E-CAM Interpolation & Collision Guard*)\n")
    lines.append("(*  3.5 Dynamic Tonnage Envelope Supervision & Ultra-Fast Hydraulic Decompression (<15 ms)       *)\n")
    lines.append("(* ============================================================================================== *)\n\n")

    # 3.1 8-Point Cushion Force Spline Interpolation
    lines.append("(* --- 3.1 8-Point Dynamic Blankholder Force Spline Interpolation --- *)\n")
    lines.append("(* Locate current slide position bracket within 10 profile nodes *)\n")
    lines.append("di_InterpolationIndex := 1;\n")
    for n in range(1, 10):
        lines.append(f"IF (r_SlideLinearEncoderPos_TMR_ChA <= r_CushionProfile_StrokeNodes[{n}]) AND (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[{n+1}]) THEN\n")
        lines.append(f"    di_InterpolationIndex := {n};\n")
        lines.append(f"END_IF;\n")
    lines.append("\n")

    lines.append("(* Compute Normalized Linear Interpolation Weight Ratio [0.0..1.0] *)\n")
    lines.append("IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN\n")
    lines.append("    r_TempScalar_A := r_CushionProfile_StrokeNodes[di_InterpolationIndex] - r_CushionProfile_StrokeNodes[di_InterpolationIndex + 1];\n")
    lines.append("    IF ABS(r_TempScalar_A) > 0.001 THEN\n")
    lines.append("        r_InterpolationFraction := (r_SlideLinearEncoderPos_TMR_ChA - r_CushionProfile_StrokeNodes[di_InterpolationIndex + 1]) / r_TempScalar_A;\n")
    lines.append("        IF r_InterpolationFraction < 0.0 THEN r_InterpolationFraction := 0.0; END_IF;\n")
    lines.append("        IF r_InterpolationFraction > 1.0 THEN r_InterpolationFraction := 1.0; END_IF;\n")
    lines.append("    ELSE\n")
    lines.append("        r_InterpolationFraction := 0.0;\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    r_InterpolationFraction := 0.0;\n")
    lines.append("END_IF;\n\n")

    # Interpolate instantaneous target force for all 8 pins
    for p in range(1, 9):
        lines.append(f"(* Cushion Pin P{p} Interpolated Target Blankholder Force [kN] *)\n")
        lines.append(f"IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 9) THEN\n")
        lines.append(f"    r_CushionInstantTargetForce[{p}] := r_CushionProfile_TargetForceMatrix[{p}, di_InterpolationIndex + 1] +\n")
        lines.append(f"        (r_InterpolationFraction * (r_CushionProfile_TargetForceMatrix[{p}, di_InterpolationIndex] - r_CushionProfile_TargetForceMatrix[{p}, di_InterpolationIndex + 1]));\n")
        lines.append(f"ELSE\n")
        lines.append(f"    r_CushionInstantTargetForce[{p}] := 0.0;\n")
        lines.append(f"END_IF;\n\n")

    # Pre-acceleration to mitigate punch impact shock
    lines.append("(* --- Pre-Acceleration Impact Mitigation --- *)\n")
    lines.append("(* If slide is within pre-acceleration travel above blankholder impact, accelerate cushion downward *)\n")
    lines.append("IF (r_SlideLinearEncoderPos_TMR_ChA <= (r_CushionProfile_StrokeNodes[3] + r_CushionPreAccelerationTravel)) AND\n")
    lines.append("   (r_SlideLinearEncoderPos_TMR_ChA > r_CushionProfile_StrokeNodes[3]) AND (r_SlideVelocityMeasured < -10.0) THEN\n")
    lines.append("    b_DieCushionPreAccelerationActive := TRUE;\n")
    for p in range(1, 9):
        lines.append(f"    r_CushionInstantTargetForce[{p}] := r_CushionInstantTargetForce[{p}] * 0.45; (* Soften cushion resistance during pre-drop *)\n")
    lines.append("ELSE\n")
    lines.append("    b_DieCushionPreAccelerationActive := FALSE;\n")
    lines.append("END_IF;\n\n")

    # 3.2 Closed-Loop PID Cushion Pin Pressure & Servo Trims
    lines.append("(* --- 3.2 Closed-Loop PID Cushion Pin Force Regulation & Servo Trims --- *)\n")
    pin_force_inputs = [
        "r_CushionPointForce_P1", "r_CushionPointForce_P2", "r_CushionPointForce_P3", "r_CushionPointForce_P4",
        "r_CushionPointForce_P5", "r_CushionPointForce_P6", "r_CushionPointForce_P7", "r_CushionPointForce_P8"
    ]
    pin_servo_outputs = [
        "r_CushionServoValveCommand_P1", "r_CushionServoValveCommand_P2", "r_CushionServoValveCommand_P3", "r_CushionServoValveCommand_P4",
        "r_CushionServoValveCommand_P5", "r_CushionServoValveCommand_P6", "r_CushionServoValveCommand_P7", "r_CushionServoValveCommand_P8"
    ]

    for p in range(1, 9):
        f_in = pin_force_inputs[p-1]
        u_out = pin_servo_outputs[p-1]
        lines.append(f"(* Cushion Pin P{p} Closed-Loop Force PID Loop *)\n")
        lines.append(f"r_CushionForceTrackingError[{p}] := r_CushionInstantTargetForce[{p}] - {f_in};\n")
        lines.append(f"(* Euler Integration with Anti-Windup Clamping *)\n")
        lines.append(f"r_CushionPID_IntegralState[{p}] := r_CushionPID_IntegralState[{p}] + (r_CushionForceTrackingError[{p}] * r_TaskScanTime_DeltaT);\n")
        lines.append(f"IF r_CushionPID_IntegralState[{p}] > 500.0 THEN r_CushionPID_IntegralState[{p}] := 500.0; END_IF;\n")
        lines.append(f"IF r_CushionPID_IntegralState[{p}] < -500.0 THEN r_CushionPID_IntegralState[{p}] := -500.0; END_IF;\n")
        lines.append(f"(* Derivative with First-Order Low-Pass Smoothing *)\n")
        lines.append(f"r_TempScalar_B := (r_CushionForceTrackingError[{p}] - r_CushionPID_DerivativeState[{p}]) / r_TaskScanTime_DeltaT;\n")
        lines.append(f"r_CushionPID_DerivativeState[{p}] := r_CushionForceTrackingError[{p}];\n")
        lines.append(f"(* Proportional + Integral + Derivative Output Demand *)\n")
        lines.append(f"{u_out} := (r_CushionPID_Kp * r_CushionForceTrackingError[{p}]) +\n")
        lines.append(f"          (r_CushionPID_Ki * r_CushionPID_IntegralState[{p}]) +\n")
        lines.append(f"          (r_CushionPID_Kd * r_TempScalar_B);\n")
        lines.append(f"(* Output Saturation Limiter [-100.0..+100.0 %] *)\n")
        lines.append(f"IF {u_out} > 100.0 THEN {u_out} := 100.0; END_IF;\n")
        lines.append(f"IF {u_out} < -100.0 THEN {u_out} := -100.0; END_IF;\n\n")

    # Aggregate cushion force calculation
    lines.append("(* Total Consolidated Blankholder Cushion Force [kN] *)\n")
    lines.append("r_EstimatedCushionTotalForce := r_CushionPointForce_P1 + r_CushionPointForce_P2 + r_CushionPointForce_P3 + r_CushionPointForce_P4 +\n")
    lines.append("                               r_CushionPointForce_P5 + r_CushionPointForce_P6 + r_CushionPointForce_P7 + r_CushionPointForce_P8;\n\n")

    # 3.3 Dynamic Eccentric Off-Center Load Moments & Slide Tilt Compensation
    lines.append("(* --- 3.3 Dynamic 4-Corner Eccentric Off-Center Load Moments & Active Tilt Compensation --- *)\n")
    lines.append("(* Moment arms: Longitudinal distance X = 3.700m (span +/-1.85m), Lateral distance Y = 2.400m (span +/-1.20m) *)\n")
    lines.append("r_EstimatedEccentricMoment_Mx := ((r_SlideCornerTonnage_LF + r_SlideCornerTonnage_RF) - (r_SlideCornerTonnage_LR + r_SlideCornerTonnage_RR)) * 1.200; (* [kN*m] *)\n")
    lines.append("r_EstimatedEccentricMoment_My := ((r_SlideCornerTonnage_RF + r_SlideCornerTonnage_RR) - (r_SlideCornerTonnage_LF + r_SlideCornerTonnage_LR)) * 1.850; (* [kN*m] *)\n\n")

    lines.append("(* Geometric angular tilt calculated from 4 linear position encoders [mm/m] *)\n")
    lines.append("r_SlideTiltAngle_Roll_X := ((r_SlideCornerPosition_RF + r_SlideCornerPosition_RR) - (r_SlideCornerPosition_LF + r_SlideCornerPosition_LR)) / (2.0 * 3.700);\n")
    lines.append("r_SlideTiltAngle_Pitch_Y := ((r_SlideCornerPosition_LF + r_SlideCornerPosition_RF) - (r_SlideCornerPosition_LR + r_SlideCornerPosition_RR)) / (2.0 * 2.400);\n")
    lines.append("r_EstimatedSlideTiltDeviation_X := r_SlideTiltAngle_Roll_X;\n")
    lines.append("r_EstimatedSlideTiltDeviation_Y := r_SlideTiltAngle_Pitch_Y;\n")
    lines.append("r_SlideTiltAngle_Magnitude := SQRT((r_SlideTiltAngle_Roll_X * r_SlideTiltAngle_Roll_X) + (r_SlideTiltAngle_Pitch_Y * r_SlideTiltAngle_Pitch_Y));\n")
    lines.append("r_EstimatedSlideParallelismAngle := r_SlideTiltAngle_Magnitude * 206.265; (* Convert [mm/m] to arcseconds *)\n\n")

    lines.append("(* Differentiated tilt rates for PD damping *)\n")
    lines.append("r_SlideTilt_Derivative_Roll := (r_SlideTiltAngle_Roll_X - r_SlideTilt_Prev_Roll) / r_TaskScanTime_DeltaT;\n")
    lines.append("r_SlideTilt_Derivative_Pitch := (r_SlideTiltAngle_Pitch_Y - r_SlideTilt_Prev_Pitch) / r_TaskScanTime_DeltaT;\n")
    lines.append("r_SlideTilt_Prev_Roll := r_SlideTiltAngle_Roll_X;\n")
    lines.append("r_SlideTilt_Prev_Pitch := r_SlideTiltAngle_Pitch_Y;\n\n")

    lines.append("(* 4-Corner Active Differential Hydraulic Leveling Trims [%] *)\n")
    lines.append("r_TiltComp_Trim_LF := (-r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) + (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) -\n")
    lines.append("                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) + (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);\n")
    lines.append("r_TiltComp_Trim_RF := (+r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) + (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) +\n")
    lines.append("                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) + (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);\n")
    lines.append("r_TiltComp_Trim_LR := (-r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) - (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) -\n")
    lines.append("                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) - (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);\n")
    lines.append("r_TiltComp_Trim_RR := (+r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Roll_X) - (r_TiltComp_Gain_Proportional * r_SlideTiltAngle_Pitch_Y) +\n")
    lines.append("                      (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Roll) - (r_TiltComp_Gain_Derivative * r_SlideTilt_Derivative_Pitch);\n\n")

    # Clamp tilt trims to +/- 18.0% authority
    for corner in ["LF", "RF", "LR", "RR"]:
        lines.append(f"IF r_TiltComp_Trim_{corner} > 18.0 THEN r_TiltComp_Trim_{corner} := 18.0; END_IF;\n")
        lines.append(f"IF r_TiltComp_Trim_{corner} < -18.0 THEN r_TiltComp_Trim_{corner} := -18.0; END_IF;\n")
    lines.append("\n")

    # 3.4 Multi-Axis Electronic Transfer Servo Feeder Camming & Collision Guard
    lines.append("(* --- 3.4 Multi-Axis Electronic Transfer Feeder E-CAM Interpolation & Interference Envelope --- *)\n")
    lines.append("(* Map master crank angle (0..360 deg) into 16 cam table segments *)\n")
    lines.append("di_InterpolationIndex := 1;\n")
    for n in range(1, 16):
        lines.append(f"IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[{n}]) AND (r_TMR_Triad4_VotedValue < r_ECAM_MasterAngleNodes[{n+1}]) THEN\n")
        lines.append(f"    di_InterpolationIndex := {n};\n")
        lines.append(f"END_IF;\n")
    lines.append("IF (r_TMR_Triad4_VotedValue >= r_ECAM_MasterAngleNodes[16]) THEN di_InterpolationIndex := 16; END_IF;\n\n")

    lines.append("(* Cam Spline Interpolation Weight *)\n")
    lines.append("IF (di_InterpolationIndex >= 1) AND (di_InterpolationIndex <= 15) THEN\n")
    lines.append("    r_TempScalar_C := r_ECAM_MasterAngleNodes[di_InterpolationIndex + 1] - r_ECAM_MasterAngleNodes[di_InterpolationIndex];\n")
    lines.append("    IF ABS(r_TempScalar_C) > 0.01 THEN\n")
    lines.append("        r_InterpolationFraction := (r_TMR_Triad4_VotedValue - r_ECAM_MasterAngleNodes[di_InterpolationIndex]) / r_TempScalar_C;\n")
    lines.append("    ELSE\n")
    lines.append("        r_InterpolationFraction := 0.0;\n")
    lines.append("    END_IF;\n")
    lines.append("    r_TransferTargetPosition_X := r_ECAM_Profile_X_Pitch[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_X_Pitch[di_InterpolationIndex + 1] - r_ECAM_Profile_X_Pitch[di_InterpolationIndex]));\n")
    lines.append("    r_TransferTargetPosition_Y := r_ECAM_Profile_Y_Clamp[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_Y_Clamp[di_InterpolationIndex + 1] - r_ECAM_Profile_Y_Clamp[di_InterpolationIndex]));\n")
    lines.append("    r_TransferTargetPosition_Z := r_ECAM_Profile_Z_Lift[di_InterpolationIndex] + (r_InterpolationFraction * (r_ECAM_Profile_Z_Lift[di_InterpolationIndex + 1] - r_ECAM_Profile_Z_Lift[di_InterpolationIndex]));\n")
    lines.append("ELSE\n")
    lines.append("    r_TransferTargetPosition_X := r_ECAM_Profile_X_Pitch[16];\n")
    lines.append("    r_TransferTargetPosition_Y := r_ECAM_Profile_Y_Clamp[16];\n")
    lines.append("    r_TransferTargetPosition_Z := r_ECAM_Profile_Z_Lift[16];\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Following error evaluation *)\n")
    lines.append("r_TransferTrackingError_X := r_TransferTargetPosition_X - r_TransferFeederActual_X_Pitch;\n")
    lines.append("r_TransferTrackingError_Y := r_TransferTargetPosition_Y - r_TransferFeederActual_Y_Clamp;\n")
    lines.append("r_TransferTrackingError_Z := r_TransferTargetPosition_Z - r_TransferFeederActual_Z_Lift;\n")
    lines.append("IF (ABS(r_TransferTrackingError_X) < 4.0) AND (ABS(r_TransferTrackingError_Y) < 3.0) AND (ABS(r_TransferTrackingError_Z) < 3.0) THEN\n")
    lines.append("    b_TransferFeederInSynchrony := TRUE;\n")
    lines.append("ELSE\n")
    lines.append("    b_TransferFeederInSynchrony := FALSE;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Dynamic Interference Curve & Physical Clearance Envelope Supervision *)\n")
    lines.append("r_EstimatedTransferClearanceMargin := r_SlideLinearEncoderPos_TMR_ChA - r_TransferInterferenceSlideHeightMin;\n")
    lines.append("IF (r_TMR_Triad4_VotedValue >= r_TransferInterferenceAngle_Entry) AND (r_TMR_Triad4_VotedValue <= r_TransferInterferenceAngle_Exit) THEN\n")
    lines.append("    (* Transfer tooling is physically traversing inside die daylight aperture *)\n")
    lines.append("    IF (r_EstimatedTransferClearanceMargin < 20.0) THEN\n")
    lines.append("        b_TransferInterferenceViolationRisk := TRUE; (* Imminent crunch risk! *)\n")
    lines.append("        b_TransferEmergencyAbortLatched := TRUE;\n")
    lines.append("        b_EmergencyAbortActive := TRUE;\n")
    lines.append("    ELSE\n")
    lines.append("        b_TransferInterferenceViolationRisk := FALSE;\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    b_TransferInterferenceViolationRisk := FALSE;\n")
    lines.append("END_IF;\n\n")

    # 3.5 Dynamic Tonnage Envelope Supervision & Fast Hydraulic Relief Cartridge
    lines.append("(* --- 3.5 Dynamic Tonnage Envelope & Ultra-Fast Hydraulic Relief (<15 ms) --- *)\n")
    lines.append("IF (r_EstimatedPressTotalTonnage > r_DynamicTonnageEnvelopeLimit) OR\n")
    lines.append("   (r_SlideCornerTonnage_LF > r_CornerTonnageLimit_Individual) OR\n")
    lines.append("   (r_SlideCornerTonnage_RF > r_CornerTonnageLimit_Individual) OR\n")
    lines.append("   (r_SlideCornerTonnage_LR > r_CornerTonnageLimit_Individual) OR\n")
    lines.append("   (r_SlideCornerTonnage_RR > r_CornerTonnageLimit_Individual) THEN\n")
    lines.append("    b_TonnageEnvelopeExceeded := TRUE;\n")
    lines.append("    b_FastDecompressionReliefOpen := TRUE; (* Trigger fast proportional cartridge pilot dump valve *)\n")
    lines.append("    b_FastReliefLatched := TRUE;\n")
    lines.append("    b_EmergencyAbortActive := TRUE;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Reverse Stripping Shock Tonnage Protection *)\n")
    lines.append("r_ReverseTonnageMeasured := -r_SlideVelocityMeasured * 4.50; (* Kinetic rebound force approximation *)\n")
    lines.append("IF (r_ReverseTonnageMeasured > r_ReverseTonnageMaxAllowed) THEN\n")
    lines.append("    b_FastDecompressionReliefOpen := TRUE;\n")
    lines.append("    b_EmergencyAbortActive := TRUE;\n")
    lines.append("END_IF;\n\n")

    lines.append("(* Fast Relief Cartridge Monitored Pulse Duration *)\n")
    lines.append("IF b_FastDecompressionReliefOpen THEN\n")
    lines.append("    r_FastReliefTriggerDurationTimer := r_FastReliefTriggerDurationTimer + r_TaskScanTime_DeltaT;\n")
    lines.append("    IF (r_FastReliefTriggerDurationTimer > r_FastReliefMaxDurationSetpoint) THEN\n")
    lines.append("        b_FastDecompressionReliefOpen := FALSE; (* Close relief cartridge to prevent complete manifold drain *)\n")
    lines.append("    END_IF;\n")
    lines.append("ELSE\n")
    lines.append("    r_FastReliefTriggerDurationTimer := 0.0;\n")
    lines.append("END_IF;\n\n")

    return "".join(lines)

if __name__ == "__main__":
    out = generate_cushion_tilt_transfer()
    with open("scratch/transfer_press_diecushion/part4_cushion_tilt_transfer.st", "w", encoding="utf-8") as f:
        f.write(out)
    print(f"part4_cushion_tilt_transfer.st generated: {len(out):,} chars, {len(out.splitlines()):,} lines")
