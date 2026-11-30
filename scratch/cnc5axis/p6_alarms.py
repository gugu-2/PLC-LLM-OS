"""
scratch/cnc5axis/p6_alarms.py
Generates Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis & Debounce.
Covers 32 distinct alarm trip points with individual TON/TOF qualification, trip counters, and alarm words.
"""

def generate_phase6():
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE      *)")
    lines.append("(* Standard: ANSI/ISA-18.2-2016 Management of Alarm Systems for the Process Industries       *)")
    lines.append("(* Exhaustive HH, H, L, LL trips with deadband hysteresis, qualification debounce & counters *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")
    
    alarms = [
        # (tag, description, val_expr, op, limit, deadband, on_delay, off_delay, word_idx, bit_idx, priority)
        ("SpindleFrontTempHH", "Front Spindle Bearing Critical Over-Temperature", "rRTD_Front_VotedVal", ">", 65.0, 2.0, "T#200MS", "T#1000MS", 1, 0, "CRITICAL"),
        ("SpindleFrontTempH", "Front Spindle Bearing High Temperature Warning", "rRTD_Front_VotedVal", ">", 55.0, 2.0, "T#500MS", "T#1000MS", 2, 0, "HIGH"),
        ("SpindleRearTempHH", "Rear Spindle Bearing Critical Over-Temperature", "rRTD_Rear_VotedVal", ">", 68.0, 2.0, "T#200MS", "T#1000MS", 1, 1, "CRITICAL"),
        ("SpindleRearTempH", "Rear Spindle Bearing High Temperature Warning", "rRTD_Rear_VotedVal", ">", 58.0, 2.0, "T#500MS", "T#1000MS", 2, 1, "HIGH"),
        ("SpindleStatorTempHH", "Motor Stator Core Over-Temperature Trip", "rRTD_Stator_VotedVal", ">", 110.0, 3.0, "T#300MS", "T#1500MS", 1, 2, "CRITICAL"),
        ("SpindleStatorTempH", "Motor Stator Core High Temperature Warning", "rRTD_Stator_VotedVal", ">", 95.0, 3.0, "T#500MS", "T#1500MS", 2, 2, "HIGH"),
        ("ToolChatterHH", "Severe Cutting Regenerative Chatter Severity", "rAccelZ_VotedVal", ">", 3.5, 0.3, "T#50MS", "T#500MS", 1, 3, "CRITICAL"),
        ("ToolChatterH", "Cutting Regenerative Chatter Warning", "rAccelZ_VotedVal", ">", 2.0, 0.2, "T#100MS", "T#500MS", 2, 3, "MEDIUM"),
        ("CuttingTorqueHH", "Cutting Torque Overload / Spindle Collision Trip", "rSpindleMechanicalTorque", ">", 180.0, 5.0, "T#10MS", "T#500MS", 1, 4, "CRITICAL"),
        ("CuttingTorqueH", "Cutting Torque High Load Warning", "rSpindleMechanicalTorque", ">", 140.0, 5.0, "T#50MS", "T#500MS", 2, 4, "HIGH"),
        ("CoolantPressLL", "Through-Spindle High-Pressure Coolant Deficit", "rCoolantPress_VotedVal", "<", 25.0, 3.0, "T#150MS", "T#500MS", 4, 0, "CRITICAL"),
        ("CoolantPressL", "Through-Spindle Coolant Low Pressure Warning", "rCoolantPress_VotedVal", "<", 45.0, 3.0, "T#300MS", "T#500MS", 3, 0, "HIGH"),
        ("ChillerTempHH", "Spindle Cooling Jacket High Supply Temperature", "rSpindleCoolantJacketInletTemp", ">", 28.0, 1.0, "T#2000MS", "T#3000MS", 1, 5, "HIGH"),
        ("ChillerTempLL", "Spindle Cooling Jacket Low Supply Temperature", "rSpindleCoolantJacketInletTemp", "<", 16.0, 1.0, "T#2000MS", "T#3000MS", 4, 1, "HIGH"),
        ("BallscrewGrowthHH", "Z-Axis Cooled Ballscrew Thermal Expansion Trip", "rBallScrewZ_ThermalGrowth", ">", 35.0, 2.0, "T#500MS", "T#1000MS", 1, 6, "HIGH"),
        ("BallscrewGrowthH", "Z-Axis Cooled Ballscrew Thermal Expansion Warning", "rBallScrewZ_ThermalGrowth", ">", 20.0, 2.0, "T#1000MS", "T#1000MS", 2, 5, "MEDIUM"),
        ("OpticalScaleDevHH", "Linear Optical Scale Cross-Channel Discrepancy", "ABS(rLinearScaleZ_ChA_Pos - rLinearScaleZ_ChB_Pos)", ">", 0.015, 0.002, "T#40MS", "T#200MS", 6, 0, "CRITICAL"),
        ("TrunnionClampPressLL", "A/C Trunnion Hydraulic Brake Pressure Drop", "rHydraulicTrunnionClampPress", "<", 90.0, 5.0, "T#100MS", "T#500MS", 4, 2, "CRITICAL"),
        ("FollowingErrorHH", "Rotary Table C-Axis Kinematic Following Error", "ABS(rRotaryScaleC_VotedVal - aAxisPositionCmd_XYZAC[5])", ">", 0.050, 0.005, "T#30MS", "T#200MS", 8, 0, "CRITICAL"),
        ("ToolWearVB_HH", "Carbide Endmill Flank Wear Critical Replacement Limit", "rCumulativeFlankWearVB", ">", 0.35, 0.02, "T#500MS", "T#2000MS", 1, 7, "HIGH"),
        ("ToolWearVB_H", "Carbide Endmill Flank Wear Preventive Inspection Warning", "rCumulativeFlankWearVB", ">", 0.25, 0.02, "T#1000MS", "T#2000MS", 2, 6, "MEDIUM"),
        ("ChillerFlowLL", "Spindle Chiller Glycol Circulation Flow Deficit", "rSpindleCoolantJacketFlowRate", "<", 8.0, 1.0, "T#1000MS", "T#2000MS", 4, 3, "HIGH"),
        ("SpindlePurgeAirPressLL", "Labyrinth Seal Positive Air Purge Pressure Low", "rPneumaticSpindleAirPurgePress", "<", 4.0, 0.5, "T#500MS", "T#1000MS", 4, 4, "HIGH"),
        ("ThermalOffsetSatHH", "Spindle Nose Dynamic Z-Compensation Clamped at Saturation", "ABS(rDynamicZOffsetCompensation)", ">", 45.0, 2.0, "T#200MS", "T#500MS", 7, 0, "MEDIUM"),
        ("ToolDrawbarPressLL", "HSK Tool Drawbar Clamping Pressure Loss Trip", "rToolClampPress_VotedVal", "<", 95.0, 5.0, "T#50MS", "T#300MS", 4, 5, "CRITICAL"),
        ("ChillerRefrigPressHH", "Chiller R134a Compressor Discharge Head Overpressure", "rChillerRefrigPress_VotedVal", ">", 24.0, 1.0, "T#500MS", "T#2000MS", 1, 8, "HIGH"),
        ("MainAirSupplyLL", "Plant Pneumatic Main Header Air Pressure Deficit", "rAirSupplyPress_VotedVal", "<", 5.5, 0.5, "T#500MS", "T#2000MS", 4, 6, "HIGH"),
        ("SpindleEddyRunoutHH", "Spindle Nose Radial Dynamic Runout Exceeded", "SQRT(rEddyNoseX_VotedVal * rEddyNoseX_VotedVal + rEddyNoseY_VotedVal * rEddyNoseY_VotedVal)", ">", 8.0, 1.0, "T#30MS", "T#500MS", 1, 9, "CRITICAL"),
        ("SafetyDoorMismatch", "Dual-Channel Safety Enclosure Interlock Discrepancy", "BOOL_TO_REAL(bDoorChannelDiscrepancyFault)", ">", 0.5, 0.1, "T#10MS", "T#100MS", 5, 0, "CRITICAL"),
        ("EmergencyStopLoopTrip", "Emergency Stop Pushbutton Actuated", "BOOL_TO_REAL(NOT bEmergencyStop_ChA OR NOT bEmergencyStop_ChB)", ">", 0.5, 0.1, "T#10MS", "T#100MS", 5, 1, "CRITICAL"),
        ("PolycarbImpactTrip", "Polycarbonate Armor Shield Acoustic Impact Shock", "rPolycarbonateShieldImpactSens", ">", 15.0, 2.0, "T#5MS", "T#1000MS", 5, 2, "CRITICAL"),
        ("SafeBrakeTestFail", "Vertical Z-Axis Holding Safe Brake Test Dynamic Slip", "BOOL_TO_REAL(NOT bSafeBrakeTestPassed)", ">", 0.5, 0.1, "T#20MS", "T#100MS", 5, 3, "CRITICAL")
    ]
    
    # Initialize alarm words
    for w in range(1, 9):
        lines.append(f"dwAlarmWord{w} := 16#00000000;")
    lines.append("")
    
    for tag, desc, val_expr, op, limit, deadband, on_delay, off_delay, word_idx, bit_idx, prio in alarms:
        lines.append(f"(* --- Alarm Evaluation: {tag} ({desc}) [Priority: {prio}] --- *)")
        lines.append(f"rTempFloatRegister1 := {val_expr};")
        
        # Deadband hysteresis calculation
        if op == ">":
            lines.append(f"IF bAlarmActive_{tag} THEN")
            lines.append(f"    rTempFloatRegister2 := {limit - deadband:.4f}; (* Hysteresis reset trip point *)")
            lines.append("ELSE")
            lines.append(f"    rTempFloatRegister2 := {limit:.4f}; (* Direct trip point *)")
            lines.append("END_IF;")
            lines.append(f"tAlarmDebounceOn_{tag}(IN := (rTempFloatRegister1 > rTempFloatRegister2), PT := {on_delay});")
            lines.append(f"tAlarmDebounceOff_{tag}(IN := (bAlarmActive_{tag} AND (rTempFloatRegister1 <= rTempFloatRegister2)), PT := {off_delay});")
        else: # op == "<"
            lines.append(f"IF bAlarmActive_{tag} THEN")
            lines.append(f"    rTempFloatRegister2 := {limit + deadband:.4f}; (* Hysteresis reset trip point *)")
            lines.append("ELSE")
            lines.append(f"    rTempFloatRegister2 := {limit:.4f}; (* Direct trip point *)")
            lines.append("END_IF;")
            lines.append(f"tAlarmDebounceOn_{tag}(IN := (rTempFloatRegister1 < rTempFloatRegister2), PT := {on_delay});")
            lines.append(f"tAlarmDebounceOff_{tag}(IN := (bAlarmActive_{tag} AND (rTempFloatRegister1 >= rTempFloatRegister2)), PT := {off_delay});")
            
        # Latch logic & counter
        lines.append(f"IF tAlarmDebounceOn_{tag}.Q AND NOT bAlarmActive_{tag} THEN")
        lines.append(f"    bAlarmActive_{tag} := TRUE;")
        lines.append(f"    nAlarmTripCounter_{tag} := nAlarmTripCounter_{tag} + 1;")
        lines.append("END_IF;")
        lines.append(f"IF tAlarmDebounceOff_{tag}.Q AND bAlarmAck_{tag} THEN")
        lines.append(f"    bAlarmActive_{tag} := FALSE;")
        lines.append(f"    bAlarmAck_{tag} := FALSE;")
        lines.append("END_IF;")
        
        # Bit packing into alarm words
        mask_hex = f"16#{1 << bit_idx:08X}"
        lines.append(f"IF bAlarmActive_{tag} THEN")
        lines.append(f"    dwAlarmWord{word_idx} := dwAlarmWord{word_idx} OR {mask_hex};")
        lines.append("END_IF;")
        lines.append("")
        
    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase6()
    print(f"Phase 6 generated: {len(code)} characters")
