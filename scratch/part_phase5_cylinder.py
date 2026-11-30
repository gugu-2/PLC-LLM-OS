# scratch/part_phase5_cylinder.py

def get_phase5():
    return """(* === PHASE 5: DYNAMIC CYLINDER COMPRESSION & VALVE SEAT PRESSURE PULSE DIAGNOSTICS === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* HIGH-SPEED PEAK COMPRESSION PRESSURE CAPTURE ACROSS ALL 4 CYLINDERS                                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState = STATE_INTAKE_EXHAUST_PRESSURE_PULSE) THEN
    (* Track Individual Cylinder Dynamic Pressure Pulse Maxima *)
    IF rCylinder1_PressPulse > rCylPress_Peak1 THEN
        rCylPress_Peak1 := rCylinder1_PressPulse;
    END_IF;
    IF rCylinder2_PressPulse > rCylPress_Peak2 THEN
        rCylPress_Peak2 := rCylinder2_PressPulse;
    END_IF;
    IF rCylinder3_PressPulse > rCylPress_Peak3 THEN
        rCylPress_Peak3 := rCylinder3_PressPulse;
    END_IF;
    IF rCylinder4_PressPulse > rCylPress_Peak4 THEN
        rCylPress_Peak4 := rCylinder4_PressPulse;
    END_IF;

    (* Evaluate Extreme Cylinder Compression Range Envelope *)
    rCylPress_Max := MAX(MAX(rCylPress_Peak1, rCylPress_Peak2), MAX(rCylPress_Peak3, rCylPress_Peak4));
    rCylPress_Min := MIN(MIN(rCylPress_Peak1, rCylPress_Peak2), MIN(rCylPress_Peak3, rCylPress_Peak4));

    (* Calculate Inter-Cylinder Compression Uniformity Percentage: 100 * (Min / Max) *)
    IF rCylPress_Max > 0.50 THEN
        rEvaluated_CylUniformity := (rCylPress_Min / rCylPress_Max) * 100.00;
    ELSE
        rEvaluated_CylUniformity := 0.00;
    END_IF;

    (* Defect Classification: Minimum Pressure Threshold (8.50 bar) & Uniformity (85.0%) *)
    IF rCylPress_Peak1 < 8.50 THEN
        bCyl1_LeakFault := TRUE;
    ELSE
        bCyl1_LeakFault := FALSE;
    END_IF;

    IF rCylPress_Peak2 < 8.50 THEN
        bCyl2_LeakFault := TRUE;
    ELSE
        bCyl2_LeakFault := FALSE;
    END_IF;

    IF rCylPress_Peak3 < 8.50 THEN
        bCyl3_LeakFault := TRUE;
    ELSE
        bCyl3_LeakFault := FALSE;
    END_IF;

    IF rCylPress_Peak4 < 8.50 THEN
        bCyl4_LeakFault := TRUE;
    ELSE
        bCyl4_LeakFault := FALSE;
    END_IF;

    IF (rEvaluated_CylUniformity < 85.00) AND (rCylPress_Max >= 8.50) THEN
        bCompression_ImbalanceFault := TRUE;
    ELSE
        bCompression_ImbalanceFault := FALSE;
    END_IF;

    (* Quality Gate Cleared Status *)
    IF NOT bCyl1_LeakFault AND NOT bCyl2_LeakFault AND NOT bCyl3_LeakFault AND NOT bCyl4_LeakFault AND NOT bCompression_ImbalanceFault THEN
        bQualityGate_CompressionPulseOk := TRUE;
    ELSE
        bQualityGate_CompressionPulseOk := FALSE;
    END_IF;
END_IF;
"""
