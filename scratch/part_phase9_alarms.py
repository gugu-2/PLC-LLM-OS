# scratch/part_phase9_alarms.py

def get_phase9():
    return """(* === PHASE 9: ISA-18.2 MULTI-TIER ALARMS & 32-BIT BIT-PACKED STATUS WORDS === *)
(* ---------------------------------------------------------------------------------------------------- *)
(* ZONE 1: ENGINE MAIN GALLERY OIL PRESSURE MULTI-TIER ALARMS WITH 0.50 bar DEADBAND HYSTERESIS        *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState >= STATE_OIL_PRIME) AND (iFSM_CurrentState <= STATE_SPEED_RAMPDOWN) THEN
    (* On-Delay Alarm Qualification Timers *)
    tAlarm_Oil_LL(IN := (rVoted_OilPressure < rOilPress_Limit_LL), PT := T#150ms);
    tAlarm_Oil_L(IN := (rVoted_OilPressure < rOilPress_Limit_L),   PT := T#300ms);
    tAlarm_Oil_H(IN := (rVoted_OilPressure > rOilPress_Limit_H),   PT := T#300ms);
    tAlarm_Oil_HH(IN := (rVoted_OilPressure > rOilPress_Limit_HH), PT := T#150ms);

    (* Latching and Deadband Clearing Logic *)
    IF tAlarm_Oil_LL.Q THEN
        bAlarm_Latched_Oil_LL := TRUE;
    END_IF;
    IF (rVoted_OilPressure >= (rOilPress_Limit_LL + rOilPress_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Oil_LL := FALSE;
    END_IF;

    IF tAlarm_Oil_L.Q THEN
        bAlarm_Latched_Oil_L := TRUE;
    END_IF;
    IF (rVoted_OilPressure >= (rOilPress_Limit_L + rOilPress_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Oil_L := FALSE;
    END_IF;

    IF tAlarm_Oil_H.Q THEN
        bAlarm_Latched_Oil_H := TRUE;
    END_IF;
    IF (rVoted_OilPressure <= (rOilPress_Limit_H - rOilPress_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Oil_H := FALSE;
    END_IF;

    IF tAlarm_Oil_HH.Q THEN
        bAlarm_Latched_Oil_HH := TRUE;
    END_IF;
    IF (rVoted_OilPressure <= (rOilPress_Limit_HH - rOilPress_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Oil_HH := FALSE;
    END_IF;
ELSE
    tAlarm_Oil_LL(IN := FALSE, PT := T#150ms);
    tAlarm_Oil_L(IN := FALSE,  PT := T#300ms);
    tAlarm_Oil_H(IN := FALSE,  PT := T#300ms);
    tAlarm_Oil_HH(IN := FALSE, PT := T#150ms);
    IF bResetAlarms THEN
        bAlarm_Latched_Oil_LL := FALSE;
        bAlarm_Latched_Oil_L  := FALSE;
        bAlarm_Latched_Oil_H  := FALSE;
        bAlarm_Latched_Oil_HH := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ZONE 2: DYNAMOMETER REACTION TORQUE MULTI-TIER ALARMS WITH 5.00 Nm DEADBAND HYSTERESIS               *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState >= STATE_CRANK_ROTATE_LOW) AND (iFSM_CurrentState <= STATE_CAM_PHASING_SWEEP) THEN
    tAlarm_Torque_LL(IN := (rDynoTorque_Feedback < rTorque_Limit_LL), PT := T#200ms);
    tAlarm_Torque_L(IN := (rDynoTorque_Feedback < rTorque_Limit_L),   PT := T#400ms);
    tAlarm_Torque_H(IN := (rDynoTorque_Feedback > rTorque_Limit_H),   PT := T#300ms);
    tAlarm_Torque_HH(IN := (rDynoTorque_Feedback > rTorque_Limit_HH), PT := T#100ms);

    IF tAlarm_Torque_LL.Q THEN
        bAlarm_Latched_Torque_LL := TRUE;
    END_IF;
    IF (rDynoTorque_Feedback >= (rTorque_Limit_LL + rTorque_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Torque_LL := FALSE;
    END_IF;

    IF tAlarm_Torque_L.Q THEN
        bAlarm_Latched_Torque_L := TRUE;
    END_IF;
    IF (rDynoTorque_Feedback >= (rTorque_Limit_L + rTorque_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Torque_L := FALSE;
    END_IF;

    IF tAlarm_Torque_H.Q THEN
        bAlarm_Latched_Torque_H := TRUE;
    END_IF;
    IF (rDynoTorque_Feedback <= (rTorque_Limit_H - rTorque_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Torque_H := FALSE;
    END_IF;

    IF tAlarm_Torque_HH.Q THEN
        bAlarm_Latched_Torque_HH         := TRUE;
        bAlarm_Latched_MechanicalSeizure := TRUE;
    END_IF;
    IF (rDynoTorque_Feedback <= (rTorque_Limit_HH - rTorque_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Torque_HH         := FALSE;
        bAlarm_Latched_MechanicalSeizure := FALSE;
    END_IF;
ELSE
    tAlarm_Torque_LL(IN := FALSE, PT := T#200ms);
    tAlarm_Torque_L(IN := FALSE,  PT := T#400ms);
    tAlarm_Torque_H(IN := FALSE,  PT := T#300ms);
    tAlarm_Torque_HH(IN := FALSE, PT := T#100ms);
    IF bResetAlarms THEN
        bAlarm_Latched_Torque_LL         := FALSE;
        bAlarm_Latched_Torque_L          := FALSE;
        bAlarm_Latched_Torque_H          := FALSE;
        bAlarm_Latched_Torque_HH         := FALSE;
        bAlarm_Latched_MechanicalSeizure := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ZONE 3: CRANKSHAFT FRONT DAMPER VIBRATION ALARMS WITH 0.25 g DEADBAND HYSTERESIS                     *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState = STATE_TORSIONAL_VIBRATION_FFT) THEN
    tAlarm_Vib_H(IN := (rVoted_DamperVibration > rVib_Limit_H),   PT := T#250ms);
    tAlarm_Vib_HH(IN := (rVoted_DamperVibration > rVib_Limit_HH), PT := T#100ms);

    IF tAlarm_Vib_H.Q THEN
        bAlarm_Latched_Vib_H := TRUE;
    END_IF;
    IF (rVoted_DamperVibration <= (rVib_Limit_H - rVib_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Vib_H := FALSE;
    END_IF;

    IF tAlarm_Vib_HH.Q THEN
        bAlarm_Latched_Vib_HH := TRUE;
    END_IF;
    IF (rVoted_DamperVibration <= (rVib_Limit_HH - rVib_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Vib_HH := FALSE;
    END_IF;
ELSE
    tAlarm_Vib_H(IN := FALSE,  PT := T#250ms);
    tAlarm_Vib_HH(IN := FALSE, PT := T#100ms);
    IF bResetAlarms THEN
        bAlarm_Latched_Vib_H  := FALSE;
        bAlarm_Latched_Vib_HH := FALSE;
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ZONE 4: CRANKCASE DRY AIR MASS FLOW LEAK ALARMS WITH 2.00 sccm DEADBAND HYSTERESIS                   *)
(* ---------------------------------------------------------------------------------------------------- *)
IF (iFSM_CurrentState = STATE_LEAK_DECAY_EVAL) AND bLeakBufferFilled THEN
    tAlarm_Leak_H(IN := (rEvaluated_CrankLeakRate > rLeak_Limit_H),   PT := T#200ms);
    tAlarm_Leak_HH(IN := (rEvaluated_CrankLeakRate > rLeak_Limit_HH), PT := T#200ms);

    IF tAlarm_Leak_H.Q THEN
        bAlarm_Latched_Leak_H := TRUE;
    END_IF;
    IF (rEvaluated_CrankLeakRate <= (rLeak_Limit_H - rLeak_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Leak_H := FALSE;
    END_IF;

    IF tAlarm_Leak_HH.Q THEN
        bAlarm_Latched_Leak_HH := TRUE;
    END_IF;
    IF (rEvaluated_CrankLeakRate <= (rLeak_Limit_HH - rLeak_Deadband)) AND bResetAlarms THEN
        bAlarm_Latched_Leak_HH := FALSE;
    END_IF;
ELSE
    tAlarm_Leak_H(IN := FALSE,  PT := T#200ms);
    tAlarm_Leak_HH(IN := FALSE, PT := T#200ms);
    IF bResetAlarms THEN
        bAlarm_Latched_Leak_H  := FALSE;
        bAlarm_Latched_Leak_HH := FALSE;
    END_IF;
END_IF;

(* Master Safety Interlocks and Consolidated Process Alarm Summary *)
IF bEmergencyStop THEN
    bAlarm_Latched_EmergencyStop := TRUE;
END_IF;
IF bResetAlarms AND NOT bEmergencyStop THEN
    bAlarm_Latched_EmergencyStop := FALSE;
END_IF;

bAlarmActive := bAlarm_Latched_Oil_LL OR bAlarm_Latched_Oil_HH OR bAlarm_Latched_Torque_HH
                OR bAlarm_Latched_Vib_HH OR bAlarm_Latched_Leak_HH OR bAlarm_Latched_EmergencyStop
                OR bAlarm_Latched_SensorTMRFailure OR bAlarm_Latched_MechanicalSeizure
                OR bAlarm_Latched_Oil_L OR bAlarm_Latched_Oil_H OR bAlarm_Latched_Torque_LL
                OR bAlarm_Latched_Torque_L OR bAlarm_Latched_Torque_H OR bAlarm_Latched_Vib_H
                OR bAlarm_Latched_Leak_H;
"""
