# scratch/part_phase1_tmr.py

def get_phase1():
    return """(* === PHASE 1: 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* SUBSYSTEM 1: CRANKSHAFT FRONT DAMPER PIEZOELECTRIC KNOCK / TORSIONAL VIBRATION (CHANNELS A, B, C)    *)
(* ---------------------------------------------------------------------------------------------------- *)
rVib_Diff_AB := ABS(rVibSensor_Damper_A - rVibSensor_Damper_B);
rVib_Diff_BC := ABS(rVibSensor_Damper_B - rVibSensor_Damper_C);
rVib_Diff_CA := ABS(rVibSensor_Damper_C - rVibSensor_Damper_A);

(* Channel Discrepancy Persistence Qualification Timers *)
tVib_Timer_Discrepancy_A(IN := ((rVib_Diff_AB > rVib_DiscrepancyLimit) AND (rVib_Diff_CA > rVib_DiscrepancyLimit)), PT := tVib_DiscrepancyPreset);
tVib_Timer_Discrepancy_B(IN := ((rVib_Diff_AB > rVib_DiscrepancyLimit) AND (rVib_Diff_BC > rVib_DiscrepancyLimit)), PT := tVib_DiscrepancyPreset);
tVib_Timer_Discrepancy_C(IN := ((rVib_Diff_BC > rVib_DiscrepancyLimit) AND (rVib_Diff_CA > rVib_DiscrepancyLimit)), PT := tVib_DiscrepancyPreset);

IF tVib_Timer_Discrepancy_A.Q THEN
    bVib_Fault_A := TRUE;
END_IF;
IF tVib_Timer_Discrepancy_B.Q THEN
    bVib_Fault_B := TRUE;
END_IF;
IF tVib_Timer_Discrepancy_C.Q THEN
    bVib_Fault_C := TRUE;
END_IF;

(* Automatic Latch Reset on Manual Operator Reset Command *)
IF bResetAlarms THEN
    bVib_Fault_A := FALSE;
    bVib_Fault_B := FALSE;
    bVib_Fault_C := FALSE;
    bVib_Degraded_1oo2 := FALSE;
    bVib_Degraded_1oo1 := FALSE;
    bVib_AllFaulted := FALSE;
END_IF;

(* 2oo3 Triple Modular Redundancy Hierarchical Voting Logic *)
IF NOT bVib_Fault_A AND NOT bVib_Fault_B AND NOT bVib_Fault_C THEN
    (* 2oo3 Full Redundancy: Mid-Value Median Selection *)
    bVib_Degraded_1oo2 := FALSE;
    bVib_Degraded_1oo1 := FALSE;
    bVib_AllFaulted := FALSE;
    IF (rVibSensor_Damper_A >= rVibSensor_Damper_B AND rVibSensor_Damper_A <= rVibSensor_Damper_C) OR (rVibSensor_Damper_A >= rVibSensor_Damper_C AND rVibSensor_Damper_A <= rVibSensor_Damper_B) THEN
        rVoted_DamperVibration := rVibSensor_Damper_A;
    ELSIF (rVibSensor_Damper_B >= rVibSensor_Damper_A AND rVibSensor_Damper_B <= rVibSensor_Damper_C) OR (rVibSensor_Damper_B >= rVibSensor_Damper_C AND rVibSensor_Damper_B <= rVibSensor_Damper_A) THEN
        rVoted_DamperVibration := rVibSensor_Damper_B;
    ELSE
        rVoted_DamperVibration := rVibSensor_Damper_C;
    END_IF;
ELSIF bVib_Fault_A AND NOT bVib_Fault_B AND NOT bVib_Fault_C THEN
    (* 1oo2 Degraded Mode: Channel A Faulted, Mean of Channels B and C *)
    bVib_Degraded_1oo2 := TRUE;
    bVib_Degraded_1oo1 := FALSE;
    bVib_AllFaulted := FALSE;
    rVoted_DamperVibration := (rVibSensor_Damper_B + rVibSensor_Damper_C) * 0.50;
ELSIF NOT bVib_Fault_A AND bVib_Fault_B AND NOT bVib_Fault_C THEN
    (* 1oo2 Degraded Mode: Channel B Faulted, Mean of Channels A and C *)
    bVib_Degraded_1oo2 := TRUE;
    bVib_Degraded_1oo1 := FALSE;
    bVib_AllFaulted := FALSE;
    rVoted_DamperVibration := (rVibSensor_Damper_A + rVibSensor_Damper_C) * 0.50;
ELSIF NOT bVib_Fault_A AND NOT bVib_Fault_B AND bVib_Fault_C THEN
    (* 1oo2 Degraded Mode: Channel C Faulted, Mean of Channels A and B *)
    bVib_Degraded_1oo2 := TRUE;
    bVib_Degraded_1oo1 := FALSE;
    bVib_AllFaulted := FALSE;
    rVoted_DamperVibration := (rVibSensor_Damper_A + rVibSensor_Damper_B) * 0.50;
ELSIF bVib_Fault_A AND bVib_Fault_B AND NOT bVib_Fault_C THEN
    (* 1oo1 Simplex Mode: Channels A & B Faulted, Advisory Simplex Channel C *)
    bVib_Degraded_1oo2 := FALSE;
    bVib_Degraded_1oo1 := TRUE;
    bVib_AllFaulted := FALSE;
    rVoted_DamperVibration := rVibSensor_Damper_C;
ELSIF bVib_Fault_B AND bVib_Fault_C AND NOT bVib_Fault_A THEN
    (* 1oo1 Simplex Mode: Channels B & C Faulted, Advisory Simplex Channel A *)
    bVib_Degraded_1oo2 := FALSE;
    bVib_Degraded_1oo1 := TRUE;
    bVib_AllFaulted := FALSE;
    rVoted_DamperVibration := rVibSensor_Damper_A;
ELSIF bVib_Fault_C AND bVib_Fault_A AND NOT bVib_Fault_B THEN
    (* 1oo1 Simplex Mode: Channels C & A Faulted, Advisory Simplex Channel B *)
    bVib_Degraded_1oo2 := FALSE;
    bVib_Degraded_1oo1 := TRUE;
    bVib_AllFaulted := FALSE;
    rVoted_DamperVibration := rVibSensor_Damper_B;
ELSE
    (* Triplicate Failure: All Channels Faulted, Safe Standby Clamp *)
    bVib_Degraded_1oo2 := FALSE;
    bVib_Degraded_1oo1 := FALSE;
    bVib_AllFaulted := TRUE;
    bAlarm_Latched_SensorTMRFailure := TRUE;
    rVoted_DamperVibration := 0.00;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SUBSYSTEM 2: ENGINE MAIN CYLINDER BLOCK OIL GALLERY PRESSURE (CHANNELS A, B, C)                      *)
(* ---------------------------------------------------------------------------------------------------- *)
rOil_Diff_AB := ABS(rOilPress_Gallery_A - rOilPress_Gallery_B);
rOil_Diff_BC := ABS(rOilPress_Gallery_B - rOilPress_Gallery_C);
rOil_Diff_CA := ABS(rOilPress_Gallery_C - rOilPress_Gallery_A);

(* Channel Discrepancy Persistence Qualification Timers *)
tOil_Timer_Discrepancy_A(IN := ((rOil_Diff_AB > rOil_DiscrepancyLimit) AND (rOil_Diff_CA > rOil_DiscrepancyLimit)), PT := tOil_DiscrepancyPreset);
tOil_Timer_Discrepancy_B(IN := ((rOil_Diff_AB > rOil_DiscrepancyLimit) AND (rOil_Diff_BC > rOil_DiscrepancyLimit)), PT := tOil_DiscrepancyPreset);
tOil_Timer_Discrepancy_C(IN := ((rOil_Diff_BC > rOil_DiscrepancyLimit) AND (rOil_Diff_CA > rOil_DiscrepancyLimit)), PT := tOil_DiscrepancyPreset);

IF tOil_Timer_Discrepancy_A.Q THEN
    bOil_Fault_A := TRUE;
END_IF;
IF tOil_Timer_Discrepancy_B.Q THEN
    bOil_Fault_B := TRUE;
END_IF;
IF tOil_Timer_Discrepancy_C.Q THEN
    bOil_Fault_C := TRUE;
END_IF;

(* Automatic Latch Reset on Manual Operator Reset Command *)
IF bResetAlarms THEN
    bOil_Fault_A := FALSE;
    bOil_Fault_B := FALSE;
    bOil_Fault_C := FALSE;
    bOil_Degraded_1oo2 := FALSE;
    bOil_Degraded_1oo1 := FALSE;
    bOil_AllFaulted := FALSE;
END_IF;

(* 2oo3 Triple Modular Redundancy Hierarchical Voting Logic *)
IF NOT bOil_Fault_A AND NOT bOil_Fault_B AND NOT bOil_Fault_C THEN
    (* 2oo3 Full Redundancy: Mid-Value Median Selection *)
    bOil_Degraded_1oo2 := FALSE;
    bOil_Degraded_1oo1 := FALSE;
    bOil_AllFaulted := FALSE;
    IF (rOilPress_Gallery_A >= rOilPress_Gallery_B AND rOilPress_Gallery_A <= rOilPress_Gallery_C) OR (rOilPress_Gallery_A >= rOilPress_Gallery_C AND rOilPress_Gallery_A <= rOilPress_Gallery_B) THEN
        rVoted_OilPressure := rOilPress_Gallery_A;
    ELSIF (rOilPress_Gallery_B >= rOilPress_Gallery_A AND rOilPress_Gallery_B <= rOilPress_Gallery_C) OR (rOilPress_Gallery_B >= rOilPress_Gallery_C AND rOilPress_Gallery_B <= rOilPress_Gallery_A) THEN
        rVoted_OilPressure := rOilPress_Gallery_B;
    ELSE
        rVoted_OilPressure := rOilPress_Gallery_C;
    END_IF;
ELSIF bOil_Fault_A AND NOT bOil_Fault_B AND NOT bOil_Fault_C THEN
    (* 1oo2 Degraded Mode: Channel A Faulted, Mean of Channels B and C *)
    bOil_Degraded_1oo2 := TRUE;
    bOil_Degraded_1oo1 := FALSE;
    bOil_AllFaulted := FALSE;
    rVoted_OilPressure := (rOilPress_Gallery_B + rOilPress_Gallery_C) * 0.50;
ELSIF NOT bOil_Fault_A AND bOil_Fault_B AND NOT bOil_Fault_C THEN
    (* 1oo2 Degraded Mode: Channel B Faulted, Mean of Channels A and C *)
    bOil_Degraded_1oo2 := TRUE;
    bOil_Degraded_1oo1 := FALSE;
    bOil_AllFaulted := FALSE;
    rVoted_OilPressure := (rOilPress_Gallery_A + rOilPress_Gallery_C) * 0.50;
ELSIF NOT bOil_Fault_A AND NOT bOil_Fault_B AND bOil_Fault_C THEN
    (* 1oo2 Degraded Mode: Channel C Faulted, Mean of Channels A and B *)
    bOil_Degraded_1oo2 := TRUE;
    bOil_Degraded_1oo1 := FALSE;
    bOil_AllFaulted := FALSE;
    rVoted_OilPressure := (rOilPress_Gallery_A + rOilPress_Gallery_B) * 0.50;
ELSIF bOil_Fault_A AND bOil_Fault_B AND NOT bOil_Fault_C THEN
    (* 1oo1 Simplex Mode: Channels A & B Faulted, Advisory Simplex Channel C *)
    bOil_Degraded_1oo2 := FALSE;
    bOil_Degraded_1oo1 := TRUE;
    bOil_AllFaulted := FALSE;
    rVoted_OilPressure := rOilPress_Gallery_C;
ELSIF bOil_Fault_B AND bOil_Fault_C AND NOT bOil_Fault_A THEN
    (* 1oo1 Simplex Mode: Channels B & C Faulted, Advisory Simplex Channel A *)
    bOil_Degraded_1oo2 := FALSE;
    bOil_Degraded_1oo1 := TRUE;
    bOil_AllFaulted := FALSE;
    rVoted_OilPressure := rOilPress_Gallery_A;
ELSIF bOil_Fault_C AND bOil_Fault_A AND NOT bOil_Fault_B THEN
    (* 1oo1 Simplex Mode: Channels C & A Faulted, Advisory Simplex Channel B *)
    bOil_Degraded_1oo2 := FALSE;
    bOil_Degraded_1oo1 := TRUE;
    bOil_AllFaulted := FALSE;
    rVoted_OilPressure := rOilPress_Gallery_B;
ELSE
    (* Triplicate Failure: All Channels Faulted, Safe Standby Clamp *)
    bOil_Degraded_1oo2 := FALSE;
    bOil_Degraded_1oo1 := FALSE;
    bOil_AllFaulted := TRUE;
    bAlarm_Latched_SensorTMRFailure := TRUE;
    rVoted_OilPressure := 0.00;
END_IF;
"""
