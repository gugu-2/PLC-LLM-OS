(* =================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MANAGEMENT WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(*          64 DEDICATED PROCESS ALARMS: HIGH-HIGH TRIPS, HIGH WARNINGS, LOW WARNINGS, LOW-LOW TRIPS   *)
(* =================================================================================================== *)

(* Operator Fault Reset & Alarm Acknowledge Handler *)
IF bResetFaultCmd THEN
    FOR iLoop := 1 TO 64 DO
        IF Alm_Acked[iLoop] AND (NOT Alm_Active[iLoop]) THEN
            Alm_Latched[iLoop] := FALSE;
            Alm_Escalated[iLoop] := FALSE;
            Alm_UnackTmr_s[iLoop] := 0.0;
        ELSE
            Alm_Acked[iLoop] := TRUE; (* Acknowledge Active Alarm *)
        END_IF;
    END_FOR;
    IF iFirstOut_AlarmID > 0 THEN
        IF NOT Alm_Active[iFirstOut_AlarmID] THEN
            iFirstOut_AlarmID := 0;
        END_IF;
    END_IF;
END_IF;

(* --- Alarm 01: Spindle Overspeed Trip HH [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm >= Alm_TripPoint[1]) THEN
    Alm_OnDelayTmr_s[1] := Alm_OnDelayTmr_s[1] + dt_s;
    Alm_OffDelayTmr_s[1] := 0.0;
    IF (Alm_OnDelayTmr_s[1] >= Alm_OnDelayPreset_s[1]) AND (NOT Alm_Shelved[1]) THEN
        Alm_Active[1] := TRUE;
        Alm_Latched[1] := TRUE;
        Alm_Acked[1] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 1; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm <= (Alm_TripPoint[1] - Alm_Hysteresis[1])) THEN
    Alm_OffDelayTmr_s[1] := Alm_OffDelayTmr_s[1] + dt_s;
    Alm_OnDelayTmr_s[1] := 0.0;
    IF (Alm_OffDelayTmr_s[1] >= Alm_OffDelayPreset_s[1]) THEN
        Alm_Active[1] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[1] := 0.0;
    Alm_OffDelayTmr_s[1] := 0.0;
END_IF;
IF Alm_Latched[1] AND (NOT Alm_Acked[1]) THEN
    Alm_UnackTmr_s[1] := Alm_UnackTmr_s[1] + dt_s;
    IF Alm_UnackTmr_s[1] >= 30.0 THEN
        Alm_Escalated[1] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[1] := 0.0;
END_IF;
IF Alm_Active[1] AND (Alm_Priority[1] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 02: Spindle High Warning H [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm >= Alm_TripPoint[2]) THEN
    Alm_OnDelayTmr_s[2] := Alm_OnDelayTmr_s[2] + dt_s;
    Alm_OffDelayTmr_s[2] := 0.0;
    IF (Alm_OnDelayTmr_s[2] >= Alm_OnDelayPreset_s[2]) AND (NOT Alm_Shelved[2]) THEN
        Alm_Active[2] := TRUE;
        Alm_Latched[2] := TRUE;
        Alm_Acked[2] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 2; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm <= (Alm_TripPoint[2] - Alm_Hysteresis[2])) THEN
    Alm_OffDelayTmr_s[2] := Alm_OffDelayTmr_s[2] + dt_s;
    Alm_OnDelayTmr_s[2] := 0.0;
    IF (Alm_OffDelayTmr_s[2] >= Alm_OffDelayPreset_s[2]) THEN
        Alm_Active[2] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[2] := 0.0;
    Alm_OffDelayTmr_s[2] := 0.0;
END_IF;
IF Alm_Latched[2] AND (NOT Alm_Acked[2]) THEN
    Alm_UnackTmr_s[2] := Alm_UnackTmr_s[2] + dt_s;
    IF Alm_UnackTmr_s[2] >= 30.0 THEN
        Alm_Escalated[2] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[2] := 0.0;
END_IF;
IF Alm_Active[2] AND (Alm_Priority[2] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 03: Spindle Low Warning L [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm <= Alm_TripPoint[3]) THEN
    Alm_OnDelayTmr_s[3] := Alm_OnDelayTmr_s[3] + dt_s;
    Alm_OffDelayTmr_s[3] := 0.0;
    IF (Alm_OnDelayTmr_s[3] >= Alm_OnDelayPreset_s[3]) AND (NOT Alm_Shelved[3]) THEN
        Alm_Active[3] := TRUE;
        Alm_Latched[3] := TRUE;
        Alm_Acked[3] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 3;
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm >= (Alm_TripPoint[3] + Alm_Hysteresis[3])) THEN
    Alm_OffDelayTmr_s[3] := Alm_OffDelayTmr_s[3] + dt_s;
    Alm_OnDelayTmr_s[3] := 0.0;
    IF (Alm_OffDelayTmr_s[3] >= Alm_OffDelayPreset_s[3]) THEN
        Alm_Active[3] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[3] := 0.0;
    Alm_OffDelayTmr_s[3] := 0.0;
END_IF;
IF Alm_Latched[3] AND (NOT Alm_Acked[3]) THEN
    Alm_UnackTmr_s[3] := Alm_UnackTmr_s[3] + dt_s;
    IF Alm_UnackTmr_s[3] >= 30.0 THEN
        Alm_Escalated[3] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[3] := 0.0;
END_IF;
IF Alm_Active[3] AND (Alm_Priority[3] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 04: Spindle Stall Underspeed Trip LL [rpm] --- *)
IF (rVoted_TurbineSpeed_rpm <= Alm_TripPoint[4]) THEN
    Alm_OnDelayTmr_s[4] := Alm_OnDelayTmr_s[4] + dt_s;
    Alm_OffDelayTmr_s[4] := 0.0;
    IF (Alm_OnDelayTmr_s[4] >= Alm_OnDelayPreset_s[4]) AND (NOT Alm_Shelved[4]) THEN
        Alm_Active[4] := TRUE;
        Alm_Latched[4] := TRUE;
        Alm_Acked[4] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 4;
        END_IF;
    END_IF;
ELSIF (rVoted_TurbineSpeed_rpm >= (Alm_TripPoint[4] + Alm_Hysteresis[4])) THEN
    Alm_OffDelayTmr_s[4] := Alm_OffDelayTmr_s[4] + dt_s;
    Alm_OnDelayTmr_s[4] := 0.0;
    IF (Alm_OffDelayTmr_s[4] >= Alm_OffDelayPreset_s[4]) THEN
        Alm_Active[4] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[4] := 0.0;
    Alm_OffDelayTmr_s[4] := 0.0;
END_IF;
IF Alm_Latched[4] AND (NOT Alm_Acked[4]) THEN
    Alm_UnackTmr_s[4] := Alm_UnackTmr_s[4] + dt_s;
    IF Alm_UnackTmr_s[4] >= 30.0 THEN
        Alm_Escalated[4] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[4] := 0.0;
END_IF;
IF Alm_Active[4] AND (Alm_Priority[4] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 05: Bearing Air Overpressure Trip HH [bar] --- *)
IF (rBearingAirSupplyPress_bar >= Alm_TripPoint[5]) THEN
    Alm_OnDelayTmr_s[5] := Alm_OnDelayTmr_s[5] + dt_s;
    Alm_OffDelayTmr_s[5] := 0.0;
    IF (Alm_OnDelayTmr_s[5] >= Alm_OnDelayPreset_s[5]) AND (NOT Alm_Shelved[5]) THEN
        Alm_Active[5] := TRUE;
        Alm_Latched[5] := TRUE;
        Alm_Acked[5] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 5; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar <= (Alm_TripPoint[5] - Alm_Hysteresis[5])) THEN
    Alm_OffDelayTmr_s[5] := Alm_OffDelayTmr_s[5] + dt_s;
    Alm_OnDelayTmr_s[5] := 0.0;
    IF (Alm_OffDelayTmr_s[5] >= Alm_OffDelayPreset_s[5]) THEN
        Alm_Active[5] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[5] := 0.0;
    Alm_OffDelayTmr_s[5] := 0.0;
END_IF;
IF Alm_Latched[5] AND (NOT Alm_Acked[5]) THEN
    Alm_UnackTmr_s[5] := Alm_UnackTmr_s[5] + dt_s;
    IF Alm_UnackTmr_s[5] >= 30.0 THEN
        Alm_Escalated[5] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[5] := 0.0;
END_IF;
IF Alm_Active[5] AND (Alm_Priority[5] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 06: Bearing Air High Warning H [bar] --- *)
IF (rBearingAirSupplyPress_bar >= Alm_TripPoint[6]) THEN
    Alm_OnDelayTmr_s[6] := Alm_OnDelayTmr_s[6] + dt_s;
    Alm_OffDelayTmr_s[6] := 0.0;
    IF (Alm_OnDelayTmr_s[6] >= Alm_OnDelayPreset_s[6]) AND (NOT Alm_Shelved[6]) THEN
        Alm_Active[6] := TRUE;
        Alm_Latched[6] := TRUE;
        Alm_Acked[6] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 6; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar <= (Alm_TripPoint[6] - Alm_Hysteresis[6])) THEN
    Alm_OffDelayTmr_s[6] := Alm_OffDelayTmr_s[6] + dt_s;
    Alm_OnDelayTmr_s[6] := 0.0;
    IF (Alm_OffDelayTmr_s[6] >= Alm_OffDelayPreset_s[6]) THEN
        Alm_Active[6] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[6] := 0.0;
    Alm_OffDelayTmr_s[6] := 0.0;
END_IF;
IF Alm_Latched[6] AND (NOT Alm_Acked[6]) THEN
    Alm_UnackTmr_s[6] := Alm_UnackTmr_s[6] + dt_s;
    IF Alm_UnackTmr_s[6] >= 30.0 THEN
        Alm_Escalated[6] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[6] := 0.0;
END_IF;
IF Alm_Active[6] AND (Alm_Priority[6] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 07: Bearing Air Low Warning L [bar] --- *)
IF (rBearingAirSupplyPress_bar <= Alm_TripPoint[7]) THEN
    Alm_OnDelayTmr_s[7] := Alm_OnDelayTmr_s[7] + dt_s;
    Alm_OffDelayTmr_s[7] := 0.0;
    IF (Alm_OnDelayTmr_s[7] >= Alm_OnDelayPreset_s[7]) AND (NOT Alm_Shelved[7]) THEN
        Alm_Active[7] := TRUE;
        Alm_Latched[7] := TRUE;
        Alm_Acked[7] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 7;
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar >= (Alm_TripPoint[7] + Alm_Hysteresis[7])) THEN
    Alm_OffDelayTmr_s[7] := Alm_OffDelayTmr_s[7] + dt_s;
    Alm_OnDelayTmr_s[7] := 0.0;
    IF (Alm_OffDelayTmr_s[7] >= Alm_OffDelayPreset_s[7]) THEN
        Alm_Active[7] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[7] := 0.0;
    Alm_OffDelayTmr_s[7] := 0.0;
END_IF;
IF Alm_Latched[7] AND (NOT Alm_Acked[7]) THEN
    Alm_UnackTmr_s[7] := Alm_UnackTmr_s[7] + dt_s;
    IF Alm_UnackTmr_s[7] >= 30.0 THEN
        Alm_Escalated[7] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[7] := 0.0;
END_IF;
IF Alm_Active[7] AND (Alm_Priority[7] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 08: Bearing Air Depressurization Trip LL [bar] --- *)
IF (rBearingAirSupplyPress_bar <= Alm_TripPoint[8]) THEN
    Alm_OnDelayTmr_s[8] := Alm_OnDelayTmr_s[8] + dt_s;
    Alm_OffDelayTmr_s[8] := 0.0;
    IF (Alm_OnDelayTmr_s[8] >= Alm_OnDelayPreset_s[8]) AND (NOT Alm_Shelved[8]) THEN
        Alm_Active[8] := TRUE;
        Alm_Latched[8] := TRUE;
        Alm_Acked[8] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 8;
        END_IF;
    END_IF;
ELSIF (rBearingAirSupplyPress_bar >= (Alm_TripPoint[8] + Alm_Hysteresis[8])) THEN
    Alm_OffDelayTmr_s[8] := Alm_OffDelayTmr_s[8] + dt_s;
    Alm_OnDelayTmr_s[8] := 0.0;
    IF (Alm_OffDelayTmr_s[8] >= Alm_OffDelayPreset_s[8]) THEN
        Alm_Active[8] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[8] := 0.0;
    Alm_OffDelayTmr_s[8] := 0.0;
END_IF;
IF Alm_Latched[8] AND (NOT Alm_Acked[8]) THEN
    Alm_UnackTmr_s[8] := Alm_UnackTmr_s[8] + dt_s;
    IF Alm_UnackTmr_s[8] >= 30.0 THEN
        Alm_Escalated[8] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[8] := 0.0;
END_IF;
IF Alm_Active[8] AND (Alm_Priority[8] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 09: Paint Flow Overdosing Trip HH [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min >= Alm_TripPoint[9]) THEN
    Alm_OnDelayTmr_s[9] := Alm_OnDelayTmr_s[9] + dt_s;
    Alm_OffDelayTmr_s[9] := 0.0;
    IF (Alm_OnDelayTmr_s[9] >= Alm_OnDelayPreset_s[9]) AND (NOT Alm_Shelved[9]) THEN
        Alm_Active[9] := TRUE;
        Alm_Latched[9] := TRUE;
        Alm_Acked[9] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 9; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min <= (Alm_TripPoint[9] - Alm_Hysteresis[9])) THEN
    Alm_OffDelayTmr_s[9] := Alm_OffDelayTmr_s[9] + dt_s;
    Alm_OnDelayTmr_s[9] := 0.0;
    IF (Alm_OffDelayTmr_s[9] >= Alm_OffDelayPreset_s[9]) THEN
        Alm_Active[9] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[9] := 0.0;
    Alm_OffDelayTmr_s[9] := 0.0;
END_IF;
IF Alm_Latched[9] AND (NOT Alm_Acked[9]) THEN
    Alm_UnackTmr_s[9] := Alm_UnackTmr_s[9] + dt_s;
    IF Alm_UnackTmr_s[9] >= 30.0 THEN
        Alm_Escalated[9] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[9] := 0.0;
END_IF;
IF Alm_Active[9] AND (Alm_Priority[9] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 10: Paint Flow High Warning H [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min >= Alm_TripPoint[10]) THEN
    Alm_OnDelayTmr_s[10] := Alm_OnDelayTmr_s[10] + dt_s;
    Alm_OffDelayTmr_s[10] := 0.0;
    IF (Alm_OnDelayTmr_s[10] >= Alm_OnDelayPreset_s[10]) AND (NOT Alm_Shelved[10]) THEN
        Alm_Active[10] := TRUE;
        Alm_Latched[10] := TRUE;
        Alm_Acked[10] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 10; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min <= (Alm_TripPoint[10] - Alm_Hysteresis[10])) THEN
    Alm_OffDelayTmr_s[10] := Alm_OffDelayTmr_s[10] + dt_s;
    Alm_OnDelayTmr_s[10] := 0.0;
    IF (Alm_OffDelayTmr_s[10] >= Alm_OffDelayPreset_s[10]) THEN
        Alm_Active[10] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[10] := 0.0;
    Alm_OffDelayTmr_s[10] := 0.0;
END_IF;
IF Alm_Latched[10] AND (NOT Alm_Acked[10]) THEN
    Alm_UnackTmr_s[10] := Alm_UnackTmr_s[10] + dt_s;
    IF Alm_UnackTmr_s[10] >= 30.0 THEN
        Alm_Escalated[10] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[10] := 0.0;
END_IF;
IF Alm_Active[10] AND (Alm_Priority[10] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 11: Paint Flow Low Warning L [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min <= Alm_TripPoint[11]) THEN
    Alm_OnDelayTmr_s[11] := Alm_OnDelayTmr_s[11] + dt_s;
    Alm_OffDelayTmr_s[11] := 0.0;
    IF (Alm_OnDelayTmr_s[11] >= Alm_OnDelayPreset_s[11]) AND (NOT Alm_Shelved[11]) THEN
        Alm_Active[11] := TRUE;
        Alm_Latched[11] := TRUE;
        Alm_Acked[11] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 11;
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min >= (Alm_TripPoint[11] + Alm_Hysteresis[11])) THEN
    Alm_OffDelayTmr_s[11] := Alm_OffDelayTmr_s[11] + dt_s;
    Alm_OnDelayTmr_s[11] := 0.0;
    IF (Alm_OffDelayTmr_s[11] >= Alm_OffDelayPreset_s[11]) THEN
        Alm_Active[11] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[11] := 0.0;
    Alm_OffDelayTmr_s[11] := 0.0;
END_IF;
IF Alm_Latched[11] AND (NOT Alm_Acked[11]) THEN
    Alm_UnackTmr_s[11] := Alm_UnackTmr_s[11] + dt_s;
    IF Alm_UnackTmr_s[11] >= 30.0 THEN
        Alm_Escalated[11] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[11] := 0.0;
END_IF;
IF Alm_Active[11] AND (Alm_Priority[11] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 12: Paint Flow Underdosing Blockage Trip LL [cc/min] --- *)
IF (rVoted_PaintFlow_cc_min <= Alm_TripPoint[12]) THEN
    Alm_OnDelayTmr_s[12] := Alm_OnDelayTmr_s[12] + dt_s;
    Alm_OffDelayTmr_s[12] := 0.0;
    IF (Alm_OnDelayTmr_s[12] >= Alm_OnDelayPreset_s[12]) AND (NOT Alm_Shelved[12]) THEN
        Alm_Active[12] := TRUE;
        Alm_Latched[12] := TRUE;
        Alm_Acked[12] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 12;
        END_IF;
    END_IF;
ELSIF (rVoted_PaintFlow_cc_min >= (Alm_TripPoint[12] + Alm_Hysteresis[12])) THEN
    Alm_OffDelayTmr_s[12] := Alm_OffDelayTmr_s[12] + dt_s;
    Alm_OnDelayTmr_s[12] := 0.0;
    IF (Alm_OffDelayTmr_s[12] >= Alm_OffDelayPreset_s[12]) THEN
        Alm_Active[12] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[12] := 0.0;
    Alm_OffDelayTmr_s[12] := 0.0;
END_IF;
IF Alm_Latched[12] AND (NOT Alm_Acked[12]) THEN
    Alm_UnackTmr_s[12] := Alm_UnackTmr_s[12] + dt_s;
    IF Alm_UnackTmr_s[12] >= 30.0 THEN
        Alm_Escalated[12] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[12] := 0.0;
END_IF;
IF Alm_Active[12] AND (Alm_Priority[12] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 13: Fluid Tip Overpressure Trip HH [bar] --- *)
IF (rFluidDeliveryPress_bar >= Alm_TripPoint[13]) THEN
    Alm_OnDelayTmr_s[13] := Alm_OnDelayTmr_s[13] + dt_s;
    Alm_OffDelayTmr_s[13] := 0.0;
    IF (Alm_OnDelayTmr_s[13] >= Alm_OnDelayPreset_s[13]) AND (NOT Alm_Shelved[13]) THEN
        Alm_Active[13] := TRUE;
        Alm_Latched[13] := TRUE;
        Alm_Acked[13] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 13; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar <= (Alm_TripPoint[13] - Alm_Hysteresis[13])) THEN
    Alm_OffDelayTmr_s[13] := Alm_OffDelayTmr_s[13] + dt_s;
    Alm_OnDelayTmr_s[13] := 0.0;
    IF (Alm_OffDelayTmr_s[13] >= Alm_OffDelayPreset_s[13]) THEN
        Alm_Active[13] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[13] := 0.0;
    Alm_OffDelayTmr_s[13] := 0.0;
END_IF;
IF Alm_Latched[13] AND (NOT Alm_Acked[13]) THEN
    Alm_UnackTmr_s[13] := Alm_UnackTmr_s[13] + dt_s;
    IF Alm_UnackTmr_s[13] >= 30.0 THEN
        Alm_Escalated[13] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[13] := 0.0;
END_IF;
IF Alm_Active[13] AND (Alm_Priority[13] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 14: Fluid Tip Pressure High Warning H [bar] --- *)
IF (rFluidDeliveryPress_bar >= Alm_TripPoint[14]) THEN
    Alm_OnDelayTmr_s[14] := Alm_OnDelayTmr_s[14] + dt_s;
    Alm_OffDelayTmr_s[14] := 0.0;
    IF (Alm_OnDelayTmr_s[14] >= Alm_OnDelayPreset_s[14]) AND (NOT Alm_Shelved[14]) THEN
        Alm_Active[14] := TRUE;
        Alm_Latched[14] := TRUE;
        Alm_Acked[14] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 14; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar <= (Alm_TripPoint[14] - Alm_Hysteresis[14])) THEN
    Alm_OffDelayTmr_s[14] := Alm_OffDelayTmr_s[14] + dt_s;
    Alm_OnDelayTmr_s[14] := 0.0;
    IF (Alm_OffDelayTmr_s[14] >= Alm_OffDelayPreset_s[14]) THEN
        Alm_Active[14] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[14] := 0.0;
    Alm_OffDelayTmr_s[14] := 0.0;
END_IF;
IF Alm_Latched[14] AND (NOT Alm_Acked[14]) THEN
    Alm_UnackTmr_s[14] := Alm_UnackTmr_s[14] + dt_s;
    IF Alm_UnackTmr_s[14] >= 30.0 THEN
        Alm_Escalated[14] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[14] := 0.0;
END_IF;
IF Alm_Active[14] AND (Alm_Priority[14] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 15: Fluid Tip Pressure Low Warning L [bar] --- *)
IF (rFluidDeliveryPress_bar <= Alm_TripPoint[15]) THEN
    Alm_OnDelayTmr_s[15] := Alm_OnDelayTmr_s[15] + dt_s;
    Alm_OffDelayTmr_s[15] := 0.0;
    IF (Alm_OnDelayTmr_s[15] >= Alm_OnDelayPreset_s[15]) AND (NOT Alm_Shelved[15]) THEN
        Alm_Active[15] := TRUE;
        Alm_Latched[15] := TRUE;
        Alm_Acked[15] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 15;
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar >= (Alm_TripPoint[15] + Alm_Hysteresis[15])) THEN
    Alm_OffDelayTmr_s[15] := Alm_OffDelayTmr_s[15] + dt_s;
    Alm_OnDelayTmr_s[15] := 0.0;
    IF (Alm_OffDelayTmr_s[15] >= Alm_OffDelayPreset_s[15]) THEN
        Alm_Active[15] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[15] := 0.0;
    Alm_OffDelayTmr_s[15] := 0.0;
END_IF;
IF Alm_Latched[15] AND (NOT Alm_Acked[15]) THEN
    Alm_UnackTmr_s[15] := Alm_UnackTmr_s[15] + dt_s;
    IF Alm_UnackTmr_s[15] >= 30.0 THEN
        Alm_Escalated[15] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[15] := 0.0;
END_IF;
IF Alm_Active[15] AND (Alm_Priority[15] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 16: Fluid Tip Cavitation Loss Trip LL [bar] --- *)
IF (rFluidDeliveryPress_bar <= Alm_TripPoint[16]) THEN
    Alm_OnDelayTmr_s[16] := Alm_OnDelayTmr_s[16] + dt_s;
    Alm_OffDelayTmr_s[16] := 0.0;
    IF (Alm_OnDelayTmr_s[16] >= Alm_OnDelayPreset_s[16]) AND (NOT Alm_Shelved[16]) THEN
        Alm_Active[16] := TRUE;
        Alm_Latched[16] := TRUE;
        Alm_Acked[16] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 16;
        END_IF;
    END_IF;
ELSIF (rFluidDeliveryPress_bar >= (Alm_TripPoint[16] + Alm_Hysteresis[16])) THEN
    Alm_OffDelayTmr_s[16] := Alm_OffDelayTmr_s[16] + dt_s;
    Alm_OnDelayTmr_s[16] := 0.0;
    IF (Alm_OffDelayTmr_s[16] >= Alm_OffDelayPreset_s[16]) THEN
        Alm_Active[16] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[16] := 0.0;
    Alm_OffDelayTmr_s[16] := 0.0;
END_IF;
IF Alm_Latched[16] AND (NOT Alm_Acked[16]) THEN
    Alm_UnackTmr_s[16] := Alm_UnackTmr_s[16] + dt_s;
    IF Alm_UnackTmr_s[16] >= 30.0 THEN
        Alm_Escalated[16] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[16] := 0.0;
END_IF;
IF Alm_Active[16] AND (Alm_Priority[16] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 17: SA1 Inner Shroud Overpressure Trip HH [bar] --- *)
IF (rVoted_InnerShapingAir_bar >= Alm_TripPoint[17]) THEN
    Alm_OnDelayTmr_s[17] := Alm_OnDelayTmr_s[17] + dt_s;
    Alm_OffDelayTmr_s[17] := 0.0;
    IF (Alm_OnDelayTmr_s[17] >= Alm_OnDelayPreset_s[17]) AND (NOT Alm_Shelved[17]) THEN
        Alm_Active[17] := TRUE;
        Alm_Latched[17] := TRUE;
        Alm_Acked[17] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 17; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar <= (Alm_TripPoint[17] - Alm_Hysteresis[17])) THEN
    Alm_OffDelayTmr_s[17] := Alm_OffDelayTmr_s[17] + dt_s;
    Alm_OnDelayTmr_s[17] := 0.0;
    IF (Alm_OffDelayTmr_s[17] >= Alm_OffDelayPreset_s[17]) THEN
        Alm_Active[17] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[17] := 0.0;
    Alm_OffDelayTmr_s[17] := 0.0;
END_IF;
IF Alm_Latched[17] AND (NOT Alm_Acked[17]) THEN
    Alm_UnackTmr_s[17] := Alm_UnackTmr_s[17] + dt_s;
    IF Alm_UnackTmr_s[17] >= 30.0 THEN
        Alm_Escalated[17] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[17] := 0.0;
END_IF;
IF Alm_Active[17] AND (Alm_Priority[17] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 18: SA1 Inner Shroud High Warning H [bar] --- *)
IF (rVoted_InnerShapingAir_bar >= Alm_TripPoint[18]) THEN
    Alm_OnDelayTmr_s[18] := Alm_OnDelayTmr_s[18] + dt_s;
    Alm_OffDelayTmr_s[18] := 0.0;
    IF (Alm_OnDelayTmr_s[18] >= Alm_OnDelayPreset_s[18]) AND (NOT Alm_Shelved[18]) THEN
        Alm_Active[18] := TRUE;
        Alm_Latched[18] := TRUE;
        Alm_Acked[18] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 18; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar <= (Alm_TripPoint[18] - Alm_Hysteresis[18])) THEN
    Alm_OffDelayTmr_s[18] := Alm_OffDelayTmr_s[18] + dt_s;
    Alm_OnDelayTmr_s[18] := 0.0;
    IF (Alm_OffDelayTmr_s[18] >= Alm_OffDelayPreset_s[18]) THEN
        Alm_Active[18] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[18] := 0.0;
    Alm_OffDelayTmr_s[18] := 0.0;
END_IF;
IF Alm_Latched[18] AND (NOT Alm_Acked[18]) THEN
    Alm_UnackTmr_s[18] := Alm_UnackTmr_s[18] + dt_s;
    IF Alm_UnackTmr_s[18] >= 30.0 THEN
        Alm_Escalated[18] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[18] := 0.0;
END_IF;
IF Alm_Active[18] AND (Alm_Priority[18] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 19: SA1 Inner Shroud Low Warning L [bar] --- *)
IF (rVoted_InnerShapingAir_bar <= Alm_TripPoint[19]) THEN
    Alm_OnDelayTmr_s[19] := Alm_OnDelayTmr_s[19] + dt_s;
    Alm_OffDelayTmr_s[19] := 0.0;
    IF (Alm_OnDelayTmr_s[19] >= Alm_OnDelayPreset_s[19]) AND (NOT Alm_Shelved[19]) THEN
        Alm_Active[19] := TRUE;
        Alm_Latched[19] := TRUE;
        Alm_Acked[19] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 19;
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar >= (Alm_TripPoint[19] + Alm_Hysteresis[19])) THEN
    Alm_OffDelayTmr_s[19] := Alm_OffDelayTmr_s[19] + dt_s;
    Alm_OnDelayTmr_s[19] := 0.0;
    IF (Alm_OffDelayTmr_s[19] >= Alm_OffDelayPreset_s[19]) THEN
        Alm_Active[19] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[19] := 0.0;
    Alm_OffDelayTmr_s[19] := 0.0;
END_IF;
IF Alm_Latched[19] AND (NOT Alm_Acked[19]) THEN
    Alm_UnackTmr_s[19] := Alm_UnackTmr_s[19] + dt_s;
    IF Alm_UnackTmr_s[19] >= 30.0 THEN
        Alm_Escalated[19] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[19] := 0.0;
END_IF;
IF Alm_Active[19] AND (Alm_Priority[19] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 20: SA1 Inner Shroud Air Loss Trip LL [bar] --- *)
IF (rVoted_InnerShapingAir_bar <= Alm_TripPoint[20]) THEN
    Alm_OnDelayTmr_s[20] := Alm_OnDelayTmr_s[20] + dt_s;
    Alm_OffDelayTmr_s[20] := 0.0;
    IF (Alm_OnDelayTmr_s[20] >= Alm_OnDelayPreset_s[20]) AND (NOT Alm_Shelved[20]) THEN
        Alm_Active[20] := TRUE;
        Alm_Latched[20] := TRUE;
        Alm_Acked[20] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 20;
        END_IF;
    END_IF;
ELSIF (rVoted_InnerShapingAir_bar >= (Alm_TripPoint[20] + Alm_Hysteresis[20])) THEN
    Alm_OffDelayTmr_s[20] := Alm_OffDelayTmr_s[20] + dt_s;
    Alm_OnDelayTmr_s[20] := 0.0;
    IF (Alm_OffDelayTmr_s[20] >= Alm_OffDelayPreset_s[20]) THEN
        Alm_Active[20] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[20] := 0.0;
    Alm_OffDelayTmr_s[20] := 0.0;
END_IF;
IF Alm_Latched[20] AND (NOT Alm_Acked[20]) THEN
    Alm_UnackTmr_s[20] := Alm_UnackTmr_s[20] + dt_s;
    IF Alm_UnackTmr_s[20] >= 30.0 THEN
        Alm_Escalated[20] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[20] := 0.0;
END_IF;
IF Alm_Active[20] AND (Alm_Priority[20] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 21: SA2 Outer Shroud Overpressure Trip HH [bar] --- *)
IF (rOuterShapingAirPress_bar >= Alm_TripPoint[21]) THEN
    Alm_OnDelayTmr_s[21] := Alm_OnDelayTmr_s[21] + dt_s;
    Alm_OffDelayTmr_s[21] := 0.0;
    IF (Alm_OnDelayTmr_s[21] >= Alm_OnDelayPreset_s[21]) AND (NOT Alm_Shelved[21]) THEN
        Alm_Active[21] := TRUE;
        Alm_Latched[21] := TRUE;
        Alm_Acked[21] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 21; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar <= (Alm_TripPoint[21] - Alm_Hysteresis[21])) THEN
    Alm_OffDelayTmr_s[21] := Alm_OffDelayTmr_s[21] + dt_s;
    Alm_OnDelayTmr_s[21] := 0.0;
    IF (Alm_OffDelayTmr_s[21] >= Alm_OffDelayPreset_s[21]) THEN
        Alm_Active[21] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[21] := 0.0;
    Alm_OffDelayTmr_s[21] := 0.0;
END_IF;
IF Alm_Latched[21] AND (NOT Alm_Acked[21]) THEN
    Alm_UnackTmr_s[21] := Alm_UnackTmr_s[21] + dt_s;
    IF Alm_UnackTmr_s[21] >= 30.0 THEN
        Alm_Escalated[21] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[21] := 0.0;
END_IF;
IF Alm_Active[21] AND (Alm_Priority[21] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 22: SA2 Outer Shroud High Warning H [bar] --- *)
IF (rOuterShapingAirPress_bar >= Alm_TripPoint[22]) THEN
    Alm_OnDelayTmr_s[22] := Alm_OnDelayTmr_s[22] + dt_s;
    Alm_OffDelayTmr_s[22] := 0.0;
    IF (Alm_OnDelayTmr_s[22] >= Alm_OnDelayPreset_s[22]) AND (NOT Alm_Shelved[22]) THEN
        Alm_Active[22] := TRUE;
        Alm_Latched[22] := TRUE;
        Alm_Acked[22] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 22; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar <= (Alm_TripPoint[22] - Alm_Hysteresis[22])) THEN
    Alm_OffDelayTmr_s[22] := Alm_OffDelayTmr_s[22] + dt_s;
    Alm_OnDelayTmr_s[22] := 0.0;
    IF (Alm_OffDelayTmr_s[22] >= Alm_OffDelayPreset_s[22]) THEN
        Alm_Active[22] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[22] := 0.0;
    Alm_OffDelayTmr_s[22] := 0.0;
END_IF;
IF Alm_Latched[22] AND (NOT Alm_Acked[22]) THEN
    Alm_UnackTmr_s[22] := Alm_UnackTmr_s[22] + dt_s;
    IF Alm_UnackTmr_s[22] >= 30.0 THEN
        Alm_Escalated[22] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[22] := 0.0;
END_IF;
IF Alm_Active[22] AND (Alm_Priority[22] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 23: SA2 Outer Shroud Low Warning L [bar] --- *)
IF (rOuterShapingAirPress_bar <= Alm_TripPoint[23]) THEN
    Alm_OnDelayTmr_s[23] := Alm_OnDelayTmr_s[23] + dt_s;
    Alm_OffDelayTmr_s[23] := 0.0;
    IF (Alm_OnDelayTmr_s[23] >= Alm_OnDelayPreset_s[23]) AND (NOT Alm_Shelved[23]) THEN
        Alm_Active[23] := TRUE;
        Alm_Latched[23] := TRUE;
        Alm_Acked[23] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 23;
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar >= (Alm_TripPoint[23] + Alm_Hysteresis[23])) THEN
    Alm_OffDelayTmr_s[23] := Alm_OffDelayTmr_s[23] + dt_s;
    Alm_OnDelayTmr_s[23] := 0.0;
    IF (Alm_OffDelayTmr_s[23] >= Alm_OffDelayPreset_s[23]) THEN
        Alm_Active[23] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[23] := 0.0;
    Alm_OffDelayTmr_s[23] := 0.0;
END_IF;
IF Alm_Latched[23] AND (NOT Alm_Acked[23]) THEN
    Alm_UnackTmr_s[23] := Alm_UnackTmr_s[23] + dt_s;
    IF Alm_UnackTmr_s[23] >= 30.0 THEN
        Alm_Escalated[23] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[23] := 0.0;
END_IF;
IF Alm_Active[23] AND (Alm_Priority[23] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 24: SA2 Outer Shroud Vortex Loss Trip LL [bar] --- *)
IF (rOuterShapingAirPress_bar <= Alm_TripPoint[24]) THEN
    Alm_OnDelayTmr_s[24] := Alm_OnDelayTmr_s[24] + dt_s;
    Alm_OffDelayTmr_s[24] := 0.0;
    IF (Alm_OnDelayTmr_s[24] >= Alm_OnDelayPreset_s[24]) AND (NOT Alm_Shelved[24]) THEN
        Alm_Active[24] := TRUE;
        Alm_Latched[24] := TRUE;
        Alm_Acked[24] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 24;
        END_IF;
    END_IF;
ELSIF (rOuterShapingAirPress_bar >= (Alm_TripPoint[24] + Alm_Hysteresis[24])) THEN
    Alm_OffDelayTmr_s[24] := Alm_OffDelayTmr_s[24] + dt_s;
    Alm_OnDelayTmr_s[24] := 0.0;
    IF (Alm_OffDelayTmr_s[24] >= Alm_OffDelayPreset_s[24]) THEN
        Alm_Active[24] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[24] := 0.0;
    Alm_OffDelayTmr_s[24] := 0.0;
END_IF;
IF Alm_Latched[24] AND (NOT Alm_Acked[24]) THEN
    Alm_UnackTmr_s[24] := Alm_UnackTmr_s[24] + dt_s;
    IF Alm_UnackTmr_s[24] >= 30.0 THEN
        Alm_Escalated[24] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[24] := 0.0;
END_IF;
IF Alm_Active[24] AND (Alm_Priority[24] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 25: Cascade High Voltage Overvoltage Trip HH [-kV] --- *)
IF (rHighVoltageFeedback_kV >= Alm_TripPoint[25]) THEN
    Alm_OnDelayTmr_s[25] := Alm_OnDelayTmr_s[25] + dt_s;
    Alm_OffDelayTmr_s[25] := 0.0;
    IF (Alm_OnDelayTmr_s[25] >= Alm_OnDelayPreset_s[25]) AND (NOT Alm_Shelved[25]) THEN
        Alm_Active[25] := TRUE;
        Alm_Latched[25] := TRUE;
        Alm_Acked[25] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 25; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV <= (Alm_TripPoint[25] - Alm_Hysteresis[25])) THEN
    Alm_OffDelayTmr_s[25] := Alm_OffDelayTmr_s[25] + dt_s;
    Alm_OnDelayTmr_s[25] := 0.0;
    IF (Alm_OffDelayTmr_s[25] >= Alm_OffDelayPreset_s[25]) THEN
        Alm_Active[25] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[25] := 0.0;
    Alm_OffDelayTmr_s[25] := 0.0;
END_IF;
IF Alm_Latched[25] AND (NOT Alm_Acked[25]) THEN
    Alm_UnackTmr_s[25] := Alm_UnackTmr_s[25] + dt_s;
    IF Alm_UnackTmr_s[25] >= 30.0 THEN
        Alm_Escalated[25] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[25] := 0.0;
END_IF;
IF Alm_Active[25] AND (Alm_Priority[25] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 26: Cascade High Voltage High Warning H [-kV] --- *)
IF (rHighVoltageFeedback_kV >= Alm_TripPoint[26]) THEN
    Alm_OnDelayTmr_s[26] := Alm_OnDelayTmr_s[26] + dt_s;
    Alm_OffDelayTmr_s[26] := 0.0;
    IF (Alm_OnDelayTmr_s[26] >= Alm_OnDelayPreset_s[26]) AND (NOT Alm_Shelved[26]) THEN
        Alm_Active[26] := TRUE;
        Alm_Latched[26] := TRUE;
        Alm_Acked[26] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 26; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV <= (Alm_TripPoint[26] - Alm_Hysteresis[26])) THEN
    Alm_OffDelayTmr_s[26] := Alm_OffDelayTmr_s[26] + dt_s;
    Alm_OnDelayTmr_s[26] := 0.0;
    IF (Alm_OffDelayTmr_s[26] >= Alm_OffDelayPreset_s[26]) THEN
        Alm_Active[26] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[26] := 0.0;
    Alm_OffDelayTmr_s[26] := 0.0;
END_IF;
IF Alm_Latched[26] AND (NOT Alm_Acked[26]) THEN
    Alm_UnackTmr_s[26] := Alm_UnackTmr_s[26] + dt_s;
    IF Alm_UnackTmr_s[26] >= 30.0 THEN
        Alm_Escalated[26] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[26] := 0.0;
END_IF;
IF Alm_Active[26] AND (Alm_Priority[26] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 27: Cascade High Voltage Low Warning L [-kV] --- *)
IF (rHighVoltageFeedback_kV <= Alm_TripPoint[27]) THEN
    Alm_OnDelayTmr_s[27] := Alm_OnDelayTmr_s[27] + dt_s;
    Alm_OffDelayTmr_s[27] := 0.0;
    IF (Alm_OnDelayTmr_s[27] >= Alm_OnDelayPreset_s[27]) AND (NOT Alm_Shelved[27]) THEN
        Alm_Active[27] := TRUE;
        Alm_Latched[27] := TRUE;
        Alm_Acked[27] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 27;
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV >= (Alm_TripPoint[27] + Alm_Hysteresis[27])) THEN
    Alm_OffDelayTmr_s[27] := Alm_OffDelayTmr_s[27] + dt_s;
    Alm_OnDelayTmr_s[27] := 0.0;
    IF (Alm_OffDelayTmr_s[27] >= Alm_OffDelayPreset_s[27]) THEN
        Alm_Active[27] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[27] := 0.0;
    Alm_OffDelayTmr_s[27] := 0.0;
END_IF;
IF Alm_Latched[27] AND (NOT Alm_Acked[27]) THEN
    Alm_UnackTmr_s[27] := Alm_UnackTmr_s[27] + dt_s;
    IF Alm_UnackTmr_s[27] >= 30.0 THEN
        Alm_Escalated[27] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[27] := 0.0;
END_IF;
IF Alm_Active[27] AND (Alm_Priority[27] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 28: Cascade High Voltage Undervoltage Trip LL [-kV] --- *)
IF (rHighVoltageFeedback_kV <= Alm_TripPoint[28]) THEN
    Alm_OnDelayTmr_s[28] := Alm_OnDelayTmr_s[28] + dt_s;
    Alm_OffDelayTmr_s[28] := 0.0;
    IF (Alm_OnDelayTmr_s[28] >= Alm_OnDelayPreset_s[28]) AND (NOT Alm_Shelved[28]) THEN
        Alm_Active[28] := TRUE;
        Alm_Latched[28] := TRUE;
        Alm_Acked[28] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 28;
        END_IF;
    END_IF;
ELSIF (rHighVoltageFeedback_kV >= (Alm_TripPoint[28] + Alm_Hysteresis[28])) THEN
    Alm_OffDelayTmr_s[28] := Alm_OffDelayTmr_s[28] + dt_s;
    Alm_OnDelayTmr_s[28] := 0.0;
    IF (Alm_OffDelayTmr_s[28] >= Alm_OffDelayPreset_s[28]) THEN
        Alm_Active[28] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[28] := 0.0;
    Alm_OffDelayTmr_s[28] := 0.0;
END_IF;
IF Alm_Latched[28] AND (NOT Alm_Acked[28]) THEN
    Alm_UnackTmr_s[28] := Alm_UnackTmr_s[28] + dt_s;
    IF Alm_UnackTmr_s[28] >= 30.0 THEN
        Alm_Escalated[28] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[28] := 0.0;
END_IF;
IF Alm_Active[28] AND (Alm_Priority[28] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 29: Electrostatic Leakage Overcurrent Trip HH [uA] --- *)
IF (rElectrostaticCurrent_uA >= Alm_TripPoint[29]) THEN
    Alm_OnDelayTmr_s[29] := Alm_OnDelayTmr_s[29] + dt_s;
    Alm_OffDelayTmr_s[29] := 0.0;
    IF (Alm_OnDelayTmr_s[29] >= Alm_OnDelayPreset_s[29]) AND (NOT Alm_Shelved[29]) THEN
        Alm_Active[29] := TRUE;
        Alm_Latched[29] := TRUE;
        Alm_Acked[29] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 29; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA <= (Alm_TripPoint[29] - Alm_Hysteresis[29])) THEN
    Alm_OffDelayTmr_s[29] := Alm_OffDelayTmr_s[29] + dt_s;
    Alm_OnDelayTmr_s[29] := 0.0;
    IF (Alm_OffDelayTmr_s[29] >= Alm_OffDelayPreset_s[29]) THEN
        Alm_Active[29] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[29] := 0.0;
    Alm_OffDelayTmr_s[29] := 0.0;
END_IF;
IF Alm_Latched[29] AND (NOT Alm_Acked[29]) THEN
    Alm_UnackTmr_s[29] := Alm_UnackTmr_s[29] + dt_s;
    IF Alm_UnackTmr_s[29] >= 30.0 THEN
        Alm_Escalated[29] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[29] := 0.0;
END_IF;
IF Alm_Active[29] AND (Alm_Priority[29] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 30: Electrostatic Current High Warning H [uA] --- *)
IF (rElectrostaticCurrent_uA >= Alm_TripPoint[30]) THEN
    Alm_OnDelayTmr_s[30] := Alm_OnDelayTmr_s[30] + dt_s;
    Alm_OffDelayTmr_s[30] := 0.0;
    IF (Alm_OnDelayTmr_s[30] >= Alm_OnDelayPreset_s[30]) AND (NOT Alm_Shelved[30]) THEN
        Alm_Active[30] := TRUE;
        Alm_Latched[30] := TRUE;
        Alm_Acked[30] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 30; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA <= (Alm_TripPoint[30] - Alm_Hysteresis[30])) THEN
    Alm_OffDelayTmr_s[30] := Alm_OffDelayTmr_s[30] + dt_s;
    Alm_OnDelayTmr_s[30] := 0.0;
    IF (Alm_OffDelayTmr_s[30] >= Alm_OffDelayPreset_s[30]) THEN
        Alm_Active[30] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[30] := 0.0;
    Alm_OffDelayTmr_s[30] := 0.0;
END_IF;
IF Alm_Latched[30] AND (NOT Alm_Acked[30]) THEN
    Alm_UnackTmr_s[30] := Alm_UnackTmr_s[30] + dt_s;
    IF Alm_UnackTmr_s[30] >= 30.0 THEN
        Alm_Escalated[30] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[30] := 0.0;
END_IF;
IF Alm_Active[30] AND (Alm_Priority[30] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 31: Electrostatic Current Low Warning L [uA] --- *)
IF (rElectrostaticCurrent_uA <= Alm_TripPoint[31]) THEN
    Alm_OnDelayTmr_s[31] := Alm_OnDelayTmr_s[31] + dt_s;
    Alm_OffDelayTmr_s[31] := 0.0;
    IF (Alm_OnDelayTmr_s[31] >= Alm_OnDelayPreset_s[31]) AND (NOT Alm_Shelved[31]) THEN
        Alm_Active[31] := TRUE;
        Alm_Latched[31] := TRUE;
        Alm_Acked[31] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 31;
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA >= (Alm_TripPoint[31] + Alm_Hysteresis[31])) THEN
    Alm_OffDelayTmr_s[31] := Alm_OffDelayTmr_s[31] + dt_s;
    Alm_OnDelayTmr_s[31] := 0.0;
    IF (Alm_OffDelayTmr_s[31] >= Alm_OffDelayPreset_s[31]) THEN
        Alm_Active[31] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[31] := 0.0;
    Alm_OffDelayTmr_s[31] := 0.0;
END_IF;
IF Alm_Latched[31] AND (NOT Alm_Acked[31]) THEN
    Alm_UnackTmr_s[31] := Alm_UnackTmr_s[31] + dt_s;
    IF Alm_UnackTmr_s[31] >= 30.0 THEN
        Alm_Escalated[31] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[31] := 0.0;
END_IF;
IF Alm_Active[31] AND (Alm_Priority[31] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 32: Electrostatic Open-Circuit Loss Trip LL [uA] --- *)
IF (rElectrostaticCurrent_uA <= Alm_TripPoint[32]) THEN
    Alm_OnDelayTmr_s[32] := Alm_OnDelayTmr_s[32] + dt_s;
    Alm_OffDelayTmr_s[32] := 0.0;
    IF (Alm_OnDelayTmr_s[32] >= Alm_OnDelayPreset_s[32]) AND (NOT Alm_Shelved[32]) THEN
        Alm_Active[32] := TRUE;
        Alm_Latched[32] := TRUE;
        Alm_Acked[32] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 32;
        END_IF;
    END_IF;
ELSIF (rElectrostaticCurrent_uA >= (Alm_TripPoint[32] + Alm_Hysteresis[32])) THEN
    Alm_OffDelayTmr_s[32] := Alm_OffDelayTmr_s[32] + dt_s;
    Alm_OnDelayTmr_s[32] := 0.0;
    IF (Alm_OffDelayTmr_s[32] >= Alm_OffDelayPreset_s[32]) THEN
        Alm_Active[32] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[32] := 0.0;
    Alm_OffDelayTmr_s[32] := 0.0;
END_IF;
IF Alm_Latched[32] AND (NOT Alm_Acked[32]) THEN
    Alm_UnackTmr_s[32] := Alm_UnackTmr_s[32] + dt_s;
    IF Alm_UnackTmr_s[32] >= 30.0 THEN
        Alm_Escalated[32] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[32] := 0.0;
END_IF;
IF Alm_Active[32] AND (Alm_Priority[32] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 33: Skid Earth Ground Open Fault Trip HH [Ohm] --- *)
IF (rSkidGroundResistance_Ohm >= Alm_TripPoint[33]) THEN
    Alm_OnDelayTmr_s[33] := Alm_OnDelayTmr_s[33] + dt_s;
    Alm_OffDelayTmr_s[33] := 0.0;
    IF (Alm_OnDelayTmr_s[33] >= Alm_OnDelayPreset_s[33]) AND (NOT Alm_Shelved[33]) THEN
        Alm_Active[33] := TRUE;
        Alm_Latched[33] := TRUE;
        Alm_Acked[33] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 33; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm <= (Alm_TripPoint[33] - Alm_Hysteresis[33])) THEN
    Alm_OffDelayTmr_s[33] := Alm_OffDelayTmr_s[33] + dt_s;
    Alm_OnDelayTmr_s[33] := 0.0;
    IF (Alm_OffDelayTmr_s[33] >= Alm_OffDelayPreset_s[33]) THEN
        Alm_Active[33] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[33] := 0.0;
    Alm_OffDelayTmr_s[33] := 0.0;
END_IF;
IF Alm_Latched[33] AND (NOT Alm_Acked[33]) THEN
    Alm_UnackTmr_s[33] := Alm_UnackTmr_s[33] + dt_s;
    IF Alm_UnackTmr_s[33] >= 30.0 THEN
        Alm_Escalated[33] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[33] := 0.0;
END_IF;
IF Alm_Active[33] AND (Alm_Priority[33] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 34: Skid Earth Ground Resistance High Warning H [Ohm] --- *)
IF (rSkidGroundResistance_Ohm >= Alm_TripPoint[34]) THEN
    Alm_OnDelayTmr_s[34] := Alm_OnDelayTmr_s[34] + dt_s;
    Alm_OffDelayTmr_s[34] := 0.0;
    IF (Alm_OnDelayTmr_s[34] >= Alm_OnDelayPreset_s[34]) AND (NOT Alm_Shelved[34]) THEN
        Alm_Active[34] := TRUE;
        Alm_Latched[34] := TRUE;
        Alm_Acked[34] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 34; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm <= (Alm_TripPoint[34] - Alm_Hysteresis[34])) THEN
    Alm_OffDelayTmr_s[34] := Alm_OffDelayTmr_s[34] + dt_s;
    Alm_OnDelayTmr_s[34] := 0.0;
    IF (Alm_OffDelayTmr_s[34] >= Alm_OffDelayPreset_s[34]) THEN
        Alm_Active[34] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[34] := 0.0;
    Alm_OffDelayTmr_s[34] := 0.0;
END_IF;
IF Alm_Latched[34] AND (NOT Alm_Acked[34]) THEN
    Alm_UnackTmr_s[34] := Alm_UnackTmr_s[34] + dt_s;
    IF Alm_UnackTmr_s[34] >= 30.0 THEN
        Alm_Escalated[34] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[34] := 0.0;
END_IF;
IF Alm_Active[34] AND (Alm_Priority[34] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 35: Skid Earth Ground Resistance Low Diagnostic L [Ohm] --- *)
IF (rSkidGroundResistance_Ohm <= Alm_TripPoint[35]) THEN
    Alm_OnDelayTmr_s[35] := Alm_OnDelayTmr_s[35] + dt_s;
    Alm_OffDelayTmr_s[35] := 0.0;
    IF (Alm_OnDelayTmr_s[35] >= Alm_OnDelayPreset_s[35]) AND (NOT Alm_Shelved[35]) THEN
        Alm_Active[35] := TRUE;
        Alm_Latched[35] := TRUE;
        Alm_Acked[35] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 35;
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm >= (Alm_TripPoint[35] + Alm_Hysteresis[35])) THEN
    Alm_OffDelayTmr_s[35] := Alm_OffDelayTmr_s[35] + dt_s;
    Alm_OnDelayTmr_s[35] := 0.0;
    IF (Alm_OffDelayTmr_s[35] >= Alm_OffDelayPreset_s[35]) THEN
        Alm_Active[35] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[35] := 0.0;
    Alm_OffDelayTmr_s[35] := 0.0;
END_IF;
IF Alm_Latched[35] AND (NOT Alm_Acked[35]) THEN
    Alm_UnackTmr_s[35] := Alm_UnackTmr_s[35] + dt_s;
    IF Alm_UnackTmr_s[35] >= 30.0 THEN
        Alm_Escalated[35] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[35] := 0.0;
END_IF;
IF Alm_Active[35] AND (Alm_Priority[35] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 36: Skid Earth Ground Shorted Sensor Fault LL [Ohm] --- *)
IF (rSkidGroundResistance_Ohm <= Alm_TripPoint[36]) THEN
    Alm_OnDelayTmr_s[36] := Alm_OnDelayTmr_s[36] + dt_s;
    Alm_OffDelayTmr_s[36] := 0.0;
    IF (Alm_OnDelayTmr_s[36] >= Alm_OnDelayPreset_s[36]) AND (NOT Alm_Shelved[36]) THEN
        Alm_Active[36] := TRUE;
        Alm_Latched[36] := TRUE;
        Alm_Acked[36] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 36;
        END_IF;
    END_IF;
ELSIF (rSkidGroundResistance_Ohm >= (Alm_TripPoint[36] + Alm_Hysteresis[36])) THEN
    Alm_OffDelayTmr_s[36] := Alm_OffDelayTmr_s[36] + dt_s;
    Alm_OnDelayTmr_s[36] := 0.0;
    IF (Alm_OffDelayTmr_s[36] >= Alm_OffDelayPreset_s[36]) THEN
        Alm_Active[36] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[36] := 0.0;
    Alm_OffDelayTmr_s[36] := 0.0;
END_IF;
IF Alm_Latched[36] AND (NOT Alm_Acked[36]) THEN
    Alm_UnackTmr_s[36] := Alm_UnackTmr_s[36] + dt_s;
    IF Alm_UnackTmr_s[36] >= 30.0 THEN
        Alm_Escalated[36] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[36] := 0.0;
END_IF;
IF Alm_Active[36] AND (Alm_Priority[36] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 37: Plenum Downdraft High Velocity Warning HH [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s >= Alm_TripPoint[37]) THEN
    Alm_OnDelayTmr_s[37] := Alm_OnDelayTmr_s[37] + dt_s;
    Alm_OffDelayTmr_s[37] := 0.0;
    IF (Alm_OnDelayTmr_s[37] >= Alm_OnDelayPreset_s[37]) AND (NOT Alm_Shelved[37]) THEN
        Alm_Active[37] := TRUE;
        Alm_Latched[37] := TRUE;
        Alm_Acked[37] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 37; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s <= (Alm_TripPoint[37] - Alm_Hysteresis[37])) THEN
    Alm_OffDelayTmr_s[37] := Alm_OffDelayTmr_s[37] + dt_s;
    Alm_OnDelayTmr_s[37] := 0.0;
    IF (Alm_OffDelayTmr_s[37] >= Alm_OffDelayPreset_s[37]) THEN
        Alm_Active[37] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[37] := 0.0;
    Alm_OffDelayTmr_s[37] := 0.0;
END_IF;
IF Alm_Latched[37] AND (NOT Alm_Acked[37]) THEN
    Alm_UnackTmr_s[37] := Alm_UnackTmr_s[37] + dt_s;
    IF Alm_UnackTmr_s[37] >= 30.0 THEN
        Alm_Escalated[37] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[37] := 0.0;
END_IF;
IF Alm_Active[37] AND (Alm_Priority[37] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 38: Plenum Downdraft Velocity High H [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s >= Alm_TripPoint[38]) THEN
    Alm_OnDelayTmr_s[38] := Alm_OnDelayTmr_s[38] + dt_s;
    Alm_OffDelayTmr_s[38] := 0.0;
    IF (Alm_OnDelayTmr_s[38] >= Alm_OnDelayPreset_s[38]) AND (NOT Alm_Shelved[38]) THEN
        Alm_Active[38] := TRUE;
        Alm_Latched[38] := TRUE;
        Alm_Acked[38] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 38; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s <= (Alm_TripPoint[38] - Alm_Hysteresis[38])) THEN
    Alm_OffDelayTmr_s[38] := Alm_OffDelayTmr_s[38] + dt_s;
    Alm_OnDelayTmr_s[38] := 0.0;
    IF (Alm_OffDelayTmr_s[38] >= Alm_OffDelayPreset_s[38]) THEN
        Alm_Active[38] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[38] := 0.0;
    Alm_OffDelayTmr_s[38] := 0.0;
END_IF;
IF Alm_Latched[38] AND (NOT Alm_Acked[38]) THEN
    Alm_UnackTmr_s[38] := Alm_UnackTmr_s[38] + dt_s;
    IF Alm_UnackTmr_s[38] >= 30.0 THEN
        Alm_Escalated[38] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[38] := 0.0;
END_IF;
IF Alm_Active[38] AND (Alm_Priority[38] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 39: Plenum Downdraft Velocity Low Warning L [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s <= Alm_TripPoint[39]) THEN
    Alm_OnDelayTmr_s[39] := Alm_OnDelayTmr_s[39] + dt_s;
    Alm_OffDelayTmr_s[39] := 0.0;
    IF (Alm_OnDelayTmr_s[39] >= Alm_OnDelayPreset_s[39]) AND (NOT Alm_Shelved[39]) THEN
        Alm_Active[39] := TRUE;
        Alm_Latched[39] := TRUE;
        Alm_Acked[39] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 39;
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s >= (Alm_TripPoint[39] + Alm_Hysteresis[39])) THEN
    Alm_OffDelayTmr_s[39] := Alm_OffDelayTmr_s[39] + dt_s;
    Alm_OnDelayTmr_s[39] := 0.0;
    IF (Alm_OffDelayTmr_s[39] >= Alm_OffDelayPreset_s[39]) THEN
        Alm_Active[39] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[39] := 0.0;
    Alm_OffDelayTmr_s[39] := 0.0;
END_IF;
IF Alm_Latched[39] AND (NOT Alm_Acked[39]) THEN
    Alm_UnackTmr_s[39] := Alm_UnackTmr_s[39] + dt_s;
    IF Alm_UnackTmr_s[39] >= 30.0 THEN
        Alm_Escalated[39] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[39] := 0.0;
END_IF;
IF Alm_Active[39] AND (Alm_Priority[39] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 40: Plenum Downdraft Airflow Stoppage Trip LL [m/s] --- *)
IF (rVoted_BoothDowndraft_m_s <= Alm_TripPoint[40]) THEN
    Alm_OnDelayTmr_s[40] := Alm_OnDelayTmr_s[40] + dt_s;
    Alm_OffDelayTmr_s[40] := 0.0;
    IF (Alm_OnDelayTmr_s[40] >= Alm_OnDelayPreset_s[40]) AND (NOT Alm_Shelved[40]) THEN
        Alm_Active[40] := TRUE;
        Alm_Latched[40] := TRUE;
        Alm_Acked[40] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 40;
        END_IF;
    END_IF;
ELSIF (rVoted_BoothDowndraft_m_s >= (Alm_TripPoint[40] + Alm_Hysteresis[40])) THEN
    Alm_OffDelayTmr_s[40] := Alm_OffDelayTmr_s[40] + dt_s;
    Alm_OnDelayTmr_s[40] := 0.0;
    IF (Alm_OffDelayTmr_s[40] >= Alm_OffDelayPreset_s[40]) THEN
        Alm_Active[40] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[40] := 0.0;
    Alm_OffDelayTmr_s[40] := 0.0;
END_IF;
IF Alm_Latched[40] AND (NOT Alm_Acked[40]) THEN
    Alm_UnackTmr_s[40] := Alm_UnackTmr_s[40] + dt_s;
    IF Alm_UnackTmr_s[40] >= 30.0 THEN
        Alm_Escalated[40] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[40] := 0.0;
END_IF;
IF Alm_Active[40] AND (Alm_Priority[40] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 41: Booth Enclosure Thermal Runaway Trip HH [deg C] --- *)
IF (rBoothDryBulbTemp_degC >= Alm_TripPoint[41]) THEN
    Alm_OnDelayTmr_s[41] := Alm_OnDelayTmr_s[41] + dt_s;
    Alm_OffDelayTmr_s[41] := 0.0;
    IF (Alm_OnDelayTmr_s[41] >= Alm_OnDelayPreset_s[41]) AND (NOT Alm_Shelved[41]) THEN
        Alm_Active[41] := TRUE;
        Alm_Latched[41] := TRUE;
        Alm_Acked[41] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 41; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC <= (Alm_TripPoint[41] - Alm_Hysteresis[41])) THEN
    Alm_OffDelayTmr_s[41] := Alm_OffDelayTmr_s[41] + dt_s;
    Alm_OnDelayTmr_s[41] := 0.0;
    IF (Alm_OffDelayTmr_s[41] >= Alm_OffDelayPreset_s[41]) THEN
        Alm_Active[41] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[41] := 0.0;
    Alm_OffDelayTmr_s[41] := 0.0;
END_IF;
IF Alm_Latched[41] AND (NOT Alm_Acked[41]) THEN
    Alm_UnackTmr_s[41] := Alm_UnackTmr_s[41] + dt_s;
    IF Alm_UnackTmr_s[41] >= 30.0 THEN
        Alm_Escalated[41] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[41] := 0.0;
END_IF;
IF Alm_Active[41] AND (Alm_Priority[41] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 42: Booth Temperature High Warning H [deg C] --- *)
IF (rBoothDryBulbTemp_degC >= Alm_TripPoint[42]) THEN
    Alm_OnDelayTmr_s[42] := Alm_OnDelayTmr_s[42] + dt_s;
    Alm_OffDelayTmr_s[42] := 0.0;
    IF (Alm_OnDelayTmr_s[42] >= Alm_OnDelayPreset_s[42]) AND (NOT Alm_Shelved[42]) THEN
        Alm_Active[42] := TRUE;
        Alm_Latched[42] := TRUE;
        Alm_Acked[42] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 42; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC <= (Alm_TripPoint[42] - Alm_Hysteresis[42])) THEN
    Alm_OffDelayTmr_s[42] := Alm_OffDelayTmr_s[42] + dt_s;
    Alm_OnDelayTmr_s[42] := 0.0;
    IF (Alm_OffDelayTmr_s[42] >= Alm_OffDelayPreset_s[42]) THEN
        Alm_Active[42] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[42] := 0.0;
    Alm_OffDelayTmr_s[42] := 0.0;
END_IF;
IF Alm_Latched[42] AND (NOT Alm_Acked[42]) THEN
    Alm_UnackTmr_s[42] := Alm_UnackTmr_s[42] + dt_s;
    IF Alm_UnackTmr_s[42] >= 30.0 THEN
        Alm_Escalated[42] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[42] := 0.0;
END_IF;
IF Alm_Active[42] AND (Alm_Priority[42] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 43: Booth Temperature Low Warning L [deg C] --- *)
IF (rBoothDryBulbTemp_degC <= Alm_TripPoint[43]) THEN
    Alm_OnDelayTmr_s[43] := Alm_OnDelayTmr_s[43] + dt_s;
    Alm_OffDelayTmr_s[43] := 0.0;
    IF (Alm_OnDelayTmr_s[43] >= Alm_OnDelayPreset_s[43]) AND (NOT Alm_Shelved[43]) THEN
        Alm_Active[43] := TRUE;
        Alm_Latched[43] := TRUE;
        Alm_Acked[43] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 43;
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC >= (Alm_TripPoint[43] + Alm_Hysteresis[43])) THEN
    Alm_OffDelayTmr_s[43] := Alm_OffDelayTmr_s[43] + dt_s;
    Alm_OnDelayTmr_s[43] := 0.0;
    IF (Alm_OffDelayTmr_s[43] >= Alm_OffDelayPreset_s[43]) THEN
        Alm_Active[43] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[43] := 0.0;
    Alm_OffDelayTmr_s[43] := 0.0;
END_IF;
IF Alm_Latched[43] AND (NOT Alm_Acked[43]) THEN
    Alm_UnackTmr_s[43] := Alm_UnackTmr_s[43] + dt_s;
    IF Alm_UnackTmr_s[43] >= 30.0 THEN
        Alm_Escalated[43] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[43] := 0.0;
END_IF;
IF Alm_Active[43] AND (Alm_Priority[43] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 44: Booth Chilling Freeze Protection Trip LL [deg C] --- *)
IF (rBoothDryBulbTemp_degC <= Alm_TripPoint[44]) THEN
    Alm_OnDelayTmr_s[44] := Alm_OnDelayTmr_s[44] + dt_s;
    Alm_OffDelayTmr_s[44] := 0.0;
    IF (Alm_OnDelayTmr_s[44] >= Alm_OnDelayPreset_s[44]) AND (NOT Alm_Shelved[44]) THEN
        Alm_Active[44] := TRUE;
        Alm_Latched[44] := TRUE;
        Alm_Acked[44] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 44;
        END_IF;
    END_IF;
ELSIF (rBoothDryBulbTemp_degC >= (Alm_TripPoint[44] + Alm_Hysteresis[44])) THEN
    Alm_OffDelayTmr_s[44] := Alm_OffDelayTmr_s[44] + dt_s;
    Alm_OnDelayTmr_s[44] := 0.0;
    IF (Alm_OffDelayTmr_s[44] >= Alm_OffDelayPreset_s[44]) THEN
        Alm_Active[44] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[44] := 0.0;
    Alm_OffDelayTmr_s[44] := 0.0;
END_IF;
IF Alm_Latched[44] AND (NOT Alm_Acked[44]) THEN
    Alm_UnackTmr_s[44] := Alm_UnackTmr_s[44] + dt_s;
    IF Alm_UnackTmr_s[44] >= 30.0 THEN
        Alm_Escalated[44] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[44] := 0.0;
END_IF;
IF Alm_Active[44] AND (Alm_Priority[44] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 45: Booth High Humidity Paint Sagging Warning HH [%RH] --- *)
IF (rBoothRelativeHumidity_Pct >= Alm_TripPoint[45]) THEN
    Alm_OnDelayTmr_s[45] := Alm_OnDelayTmr_s[45] + dt_s;
    Alm_OffDelayTmr_s[45] := 0.0;
    IF (Alm_OnDelayTmr_s[45] >= Alm_OnDelayPreset_s[45]) AND (NOT Alm_Shelved[45]) THEN
        Alm_Active[45] := TRUE;
        Alm_Latched[45] := TRUE;
        Alm_Acked[45] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 45; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct <= (Alm_TripPoint[45] - Alm_Hysteresis[45])) THEN
    Alm_OffDelayTmr_s[45] := Alm_OffDelayTmr_s[45] + dt_s;
    Alm_OnDelayTmr_s[45] := 0.0;
    IF (Alm_OffDelayTmr_s[45] >= Alm_OffDelayPreset_s[45]) THEN
        Alm_Active[45] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[45] := 0.0;
    Alm_OffDelayTmr_s[45] := 0.0;
END_IF;
IF Alm_Latched[45] AND (NOT Alm_Acked[45]) THEN
    Alm_UnackTmr_s[45] := Alm_UnackTmr_s[45] + dt_s;
    IF Alm_UnackTmr_s[45] >= 30.0 THEN
        Alm_Escalated[45] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[45] := 0.0;
END_IF;
IF Alm_Active[45] AND (Alm_Priority[45] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 46: Booth Relative Humidity High Warning H [%RH] --- *)
IF (rBoothRelativeHumidity_Pct >= Alm_TripPoint[46]) THEN
    Alm_OnDelayTmr_s[46] := Alm_OnDelayTmr_s[46] + dt_s;
    Alm_OffDelayTmr_s[46] := 0.0;
    IF (Alm_OnDelayTmr_s[46] >= Alm_OnDelayPreset_s[46]) AND (NOT Alm_Shelved[46]) THEN
        Alm_Active[46] := TRUE;
        Alm_Latched[46] := TRUE;
        Alm_Acked[46] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 46; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct <= (Alm_TripPoint[46] - Alm_Hysteresis[46])) THEN
    Alm_OffDelayTmr_s[46] := Alm_OffDelayTmr_s[46] + dt_s;
    Alm_OnDelayTmr_s[46] := 0.0;
    IF (Alm_OffDelayTmr_s[46] >= Alm_OffDelayPreset_s[46]) THEN
        Alm_Active[46] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[46] := 0.0;
    Alm_OffDelayTmr_s[46] := 0.0;
END_IF;
IF Alm_Latched[46] AND (NOT Alm_Acked[46]) THEN
    Alm_UnackTmr_s[46] := Alm_UnackTmr_s[46] + dt_s;
    IF Alm_UnackTmr_s[46] >= 30.0 THEN
        Alm_Escalated[46] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[46] := 0.0;
END_IF;
IF Alm_Active[46] AND (Alm_Priority[46] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 47: Booth Relative Humidity Low Warning L [%RH] --- *)
IF (rBoothRelativeHumidity_Pct <= Alm_TripPoint[47]) THEN
    Alm_OnDelayTmr_s[47] := Alm_OnDelayTmr_s[47] + dt_s;
    Alm_OffDelayTmr_s[47] := 0.0;
    IF (Alm_OnDelayTmr_s[47] >= Alm_OnDelayPreset_s[47]) AND (NOT Alm_Shelved[47]) THEN
        Alm_Active[47] := TRUE;
        Alm_Latched[47] := TRUE;
        Alm_Acked[47] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 47;
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct >= (Alm_TripPoint[47] + Alm_Hysteresis[47])) THEN
    Alm_OffDelayTmr_s[47] := Alm_OffDelayTmr_s[47] + dt_s;
    Alm_OnDelayTmr_s[47] := 0.0;
    IF (Alm_OffDelayTmr_s[47] >= Alm_OffDelayPreset_s[47]) THEN
        Alm_Active[47] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[47] := 0.0;
    Alm_OffDelayTmr_s[47] := 0.0;
END_IF;
IF Alm_Latched[47] AND (NOT Alm_Acked[47]) THEN
    Alm_UnackTmr_s[47] := Alm_UnackTmr_s[47] + dt_s;
    IF Alm_UnackTmr_s[47] >= 30.0 THEN
        Alm_Escalated[47] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[47] := 0.0;
END_IF;
IF Alm_Active[47] AND (Alm_Priority[47] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 48: Booth Low Humidity Solvent Flash Trip LL [%RH] --- *)
IF (rBoothRelativeHumidity_Pct <= Alm_TripPoint[48]) THEN
    Alm_OnDelayTmr_s[48] := Alm_OnDelayTmr_s[48] + dt_s;
    Alm_OffDelayTmr_s[48] := 0.0;
    IF (Alm_OnDelayTmr_s[48] >= Alm_OnDelayPreset_s[48]) AND (NOT Alm_Shelved[48]) THEN
        Alm_Active[48] := TRUE;
        Alm_Latched[48] := TRUE;
        Alm_Acked[48] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 48;
        END_IF;
    END_IF;
ELSIF (rBoothRelativeHumidity_Pct >= (Alm_TripPoint[48] + Alm_Hysteresis[48])) THEN
    Alm_OffDelayTmr_s[48] := Alm_OffDelayTmr_s[48] + dt_s;
    Alm_OnDelayTmr_s[48] := 0.0;
    IF (Alm_OffDelayTmr_s[48] >= Alm_OffDelayPreset_s[48]) THEN
        Alm_Active[48] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[48] := 0.0;
    Alm_OffDelayTmr_s[48] := 0.0;
END_IF;
IF Alm_Latched[48] AND (NOT Alm_Acked[48]) THEN
    Alm_UnackTmr_s[48] := Alm_UnackTmr_s[48] + dt_s;
    IF Alm_UnackTmr_s[48] >= 30.0 THEN
        Alm_Escalated[48] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[48] := 0.0;
END_IF;
IF Alm_Active[48] AND (Alm_Priority[48] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 49: Solvent Purge Line Overpressure Trip HH [bar] --- *)
IF (rSolventPurgeSupplyPress_bar >= Alm_TripPoint[49]) THEN
    Alm_OnDelayTmr_s[49] := Alm_OnDelayTmr_s[49] + dt_s;
    Alm_OffDelayTmr_s[49] := 0.0;
    IF (Alm_OnDelayTmr_s[49] >= Alm_OnDelayPreset_s[49]) AND (NOT Alm_Shelved[49]) THEN
        Alm_Active[49] := TRUE;
        Alm_Latched[49] := TRUE;
        Alm_Acked[49] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 49; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar <= (Alm_TripPoint[49] - Alm_Hysteresis[49])) THEN
    Alm_OffDelayTmr_s[49] := Alm_OffDelayTmr_s[49] + dt_s;
    Alm_OnDelayTmr_s[49] := 0.0;
    IF (Alm_OffDelayTmr_s[49] >= Alm_OffDelayPreset_s[49]) THEN
        Alm_Active[49] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[49] := 0.0;
    Alm_OffDelayTmr_s[49] := 0.0;
END_IF;
IF Alm_Latched[49] AND (NOT Alm_Acked[49]) THEN
    Alm_UnackTmr_s[49] := Alm_UnackTmr_s[49] + dt_s;
    IF Alm_UnackTmr_s[49] >= 30.0 THEN
        Alm_Escalated[49] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[49] := 0.0;
END_IF;
IF Alm_Active[49] AND (Alm_Priority[49] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 50: Solvent Purge Pressure High Warning H [bar] --- *)
IF (rSolventPurgeSupplyPress_bar >= Alm_TripPoint[50]) THEN
    Alm_OnDelayTmr_s[50] := Alm_OnDelayTmr_s[50] + dt_s;
    Alm_OffDelayTmr_s[50] := 0.0;
    IF (Alm_OnDelayTmr_s[50] >= Alm_OnDelayPreset_s[50]) AND (NOT Alm_Shelved[50]) THEN
        Alm_Active[50] := TRUE;
        Alm_Latched[50] := TRUE;
        Alm_Acked[50] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 50; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar <= (Alm_TripPoint[50] - Alm_Hysteresis[50])) THEN
    Alm_OffDelayTmr_s[50] := Alm_OffDelayTmr_s[50] + dt_s;
    Alm_OnDelayTmr_s[50] := 0.0;
    IF (Alm_OffDelayTmr_s[50] >= Alm_OffDelayPreset_s[50]) THEN
        Alm_Active[50] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[50] := 0.0;
    Alm_OffDelayTmr_s[50] := 0.0;
END_IF;
IF Alm_Latched[50] AND (NOT Alm_Acked[50]) THEN
    Alm_UnackTmr_s[50] := Alm_UnackTmr_s[50] + dt_s;
    IF Alm_UnackTmr_s[50] >= 30.0 THEN
        Alm_Escalated[50] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[50] := 0.0;
END_IF;
IF Alm_Active[50] AND (Alm_Priority[50] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 51: Solvent Purge Pressure Low Warning L [bar] --- *)
IF (rSolventPurgeSupplyPress_bar <= Alm_TripPoint[51]) THEN
    Alm_OnDelayTmr_s[51] := Alm_OnDelayTmr_s[51] + dt_s;
    Alm_OffDelayTmr_s[51] := 0.0;
    IF (Alm_OnDelayTmr_s[51] >= Alm_OnDelayPreset_s[51]) AND (NOT Alm_Shelved[51]) THEN
        Alm_Active[51] := TRUE;
        Alm_Latched[51] := TRUE;
        Alm_Acked[51] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 51;
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar >= (Alm_TripPoint[51] + Alm_Hysteresis[51])) THEN
    Alm_OffDelayTmr_s[51] := Alm_OffDelayTmr_s[51] + dt_s;
    Alm_OnDelayTmr_s[51] := 0.0;
    IF (Alm_OffDelayTmr_s[51] >= Alm_OffDelayPreset_s[51]) THEN
        Alm_Active[51] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[51] := 0.0;
    Alm_OffDelayTmr_s[51] := 0.0;
END_IF;
IF Alm_Latched[51] AND (NOT Alm_Acked[51]) THEN
    Alm_UnackTmr_s[51] := Alm_UnackTmr_s[51] + dt_s;
    IF Alm_UnackTmr_s[51] >= 30.0 THEN
        Alm_Escalated[51] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[51] := 0.0;
END_IF;
IF Alm_Active[51] AND (Alm_Priority[51] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 52: Solvent Purge Flow Loss Trip LL [bar] --- *)
IF (rSolventPurgeSupplyPress_bar <= Alm_TripPoint[52]) THEN
    Alm_OnDelayTmr_s[52] := Alm_OnDelayTmr_s[52] + dt_s;
    Alm_OffDelayTmr_s[52] := 0.0;
    IF (Alm_OnDelayTmr_s[52] >= Alm_OnDelayPreset_s[52]) AND (NOT Alm_Shelved[52]) THEN
        Alm_Active[52] := TRUE;
        Alm_Latched[52] := TRUE;
        Alm_Acked[52] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 52;
        END_IF;
    END_IF;
ELSIF (rSolventPurgeSupplyPress_bar >= (Alm_TripPoint[52] + Alm_Hysteresis[52])) THEN
    Alm_OffDelayTmr_s[52] := Alm_OffDelayTmr_s[52] + dt_s;
    Alm_OnDelayTmr_s[52] := 0.0;
    IF (Alm_OffDelayTmr_s[52] >= Alm_OffDelayPreset_s[52]) THEN
        Alm_Active[52] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[52] := 0.0;
    Alm_OffDelayTmr_s[52] := 0.0;
END_IF;
IF Alm_Latched[52] AND (NOT Alm_Acked[52]) THEN
    Alm_UnackTmr_s[52] := Alm_UnackTmr_s[52] + dt_s;
    IF Alm_UnackTmr_s[52] >= 30.0 THEN
        Alm_Escalated[52] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[52] := 0.0;
END_IF;
IF Alm_Active[52] AND (Alm_Priority[52] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 53: Spindle Unbalance Destruction Trip HH [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s >= Alm_TripPoint[53]) THEN
    Alm_OnDelayTmr_s[53] := Alm_OnDelayTmr_s[53] + dt_s;
    Alm_OffDelayTmr_s[53] := 0.0;
    IF (Alm_OnDelayTmr_s[53] >= Alm_OnDelayPreset_s[53]) AND (NOT Alm_Shelved[53]) THEN
        Alm_Active[53] := TRUE;
        Alm_Latched[53] := TRUE;
        Alm_Acked[53] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 53; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s <= (Alm_TripPoint[53] - Alm_Hysteresis[53])) THEN
    Alm_OffDelayTmr_s[53] := Alm_OffDelayTmr_s[53] + dt_s;
    Alm_OnDelayTmr_s[53] := 0.0;
    IF (Alm_OffDelayTmr_s[53] >= Alm_OffDelayPreset_s[53]) THEN
        Alm_Active[53] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[53] := 0.0;
    Alm_OffDelayTmr_s[53] := 0.0;
END_IF;
IF Alm_Latched[53] AND (NOT Alm_Acked[53]) THEN
    Alm_UnackTmr_s[53] := Alm_UnackTmr_s[53] + dt_s;
    IF Alm_UnackTmr_s[53] >= 30.0 THEN
        Alm_Escalated[53] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[53] := 0.0;
END_IF;
IF Alm_Active[53] AND (Alm_Priority[53] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 54: Spindle Vibration High Severity Warning H [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s >= Alm_TripPoint[54]) THEN
    Alm_OnDelayTmr_s[54] := Alm_OnDelayTmr_s[54] + dt_s;
    Alm_OffDelayTmr_s[54] := 0.0;
    IF (Alm_OnDelayTmr_s[54] >= Alm_OnDelayPreset_s[54]) AND (NOT Alm_Shelved[54]) THEN
        Alm_Active[54] := TRUE;
        Alm_Latched[54] := TRUE;
        Alm_Acked[54] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 54; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s <= (Alm_TripPoint[54] - Alm_Hysteresis[54])) THEN
    Alm_OffDelayTmr_s[54] := Alm_OffDelayTmr_s[54] + dt_s;
    Alm_OnDelayTmr_s[54] := 0.0;
    IF (Alm_OffDelayTmr_s[54] >= Alm_OffDelayPreset_s[54]) THEN
        Alm_Active[54] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[54] := 0.0;
    Alm_OffDelayTmr_s[54] := 0.0;
END_IF;
IF Alm_Latched[54] AND (NOT Alm_Acked[54]) THEN
    Alm_UnackTmr_s[54] := Alm_UnackTmr_s[54] + dt_s;
    IF Alm_UnackTmr_s[54] >= 30.0 THEN
        Alm_Escalated[54] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[54] := 0.0;
END_IF;
IF Alm_Active[54] AND (Alm_Priority[54] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 55: Spindle Low Baseline Vibration Diagnostic L [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s <= Alm_TripPoint[55]) THEN
    Alm_OnDelayTmr_s[55] := Alm_OnDelayTmr_s[55] + dt_s;
    Alm_OffDelayTmr_s[55] := 0.0;
    IF (Alm_OnDelayTmr_s[55] >= Alm_OnDelayPreset_s[55]) AND (NOT Alm_Shelved[55]) THEN
        Alm_Active[55] := TRUE;
        Alm_Latched[55] := TRUE;
        Alm_Acked[55] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 55;
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s >= (Alm_TripPoint[55] + Alm_Hysteresis[55])) THEN
    Alm_OffDelayTmr_s[55] := Alm_OffDelayTmr_s[55] + dt_s;
    Alm_OnDelayTmr_s[55] := 0.0;
    IF (Alm_OffDelayTmr_s[55] >= Alm_OffDelayPreset_s[55]) THEN
        Alm_Active[55] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[55] := 0.0;
    Alm_OffDelayTmr_s[55] := 0.0;
END_IF;
IF Alm_Latched[55] AND (NOT Alm_Acked[55]) THEN
    Alm_UnackTmr_s[55] := Alm_UnackTmr_s[55] + dt_s;
    IF Alm_UnackTmr_s[55] >= 30.0 THEN
        Alm_Escalated[55] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[55] := 0.0;
END_IF;
IF Alm_Active[55] AND (Alm_Priority[55] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 56: Spindle Sensor Detachment Fault LL [mm/s] --- *)
IF (rSpindleVibrationRms_mm_s <= Alm_TripPoint[56]) THEN
    Alm_OnDelayTmr_s[56] := Alm_OnDelayTmr_s[56] + dt_s;
    Alm_OffDelayTmr_s[56] := 0.0;
    IF (Alm_OnDelayTmr_s[56] >= Alm_OnDelayPreset_s[56]) AND (NOT Alm_Shelved[56]) THEN
        Alm_Active[56] := TRUE;
        Alm_Latched[56] := TRUE;
        Alm_Acked[56] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 56;
        END_IF;
    END_IF;
ELSIF (rSpindleVibrationRms_mm_s >= (Alm_TripPoint[56] + Alm_Hysteresis[56])) THEN
    Alm_OffDelayTmr_s[56] := Alm_OffDelayTmr_s[56] + dt_s;
    Alm_OnDelayTmr_s[56] := 0.0;
    IF (Alm_OffDelayTmr_s[56] >= Alm_OffDelayPreset_s[56]) THEN
        Alm_Active[56] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[56] := 0.0;
    Alm_OffDelayTmr_s[56] := 0.0;
END_IF;
IF Alm_Latched[56] AND (NOT Alm_Acked[56]) THEN
    Alm_UnackTmr_s[56] := Alm_UnackTmr_s[56] + dt_s;
    IF Alm_UnackTmr_s[56] >= 30.0 THEN
        Alm_Escalated[56] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[56] := 0.0;
END_IF;
IF Alm_Active[56] AND (Alm_Priority[56] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 57: Panel Collision Imminent Emergency Trip HH [mm] --- *)
IF (rTargetPanelDistance_mm >= Alm_TripPoint[57]) THEN
    Alm_OnDelayTmr_s[57] := Alm_OnDelayTmr_s[57] + dt_s;
    Alm_OffDelayTmr_s[57] := 0.0;
    IF (Alm_OnDelayTmr_s[57] >= Alm_OnDelayPreset_s[57]) AND (NOT Alm_Shelved[57]) THEN
        Alm_Active[57] := TRUE;
        Alm_Latched[57] := TRUE;
        Alm_Acked[57] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 57; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm <= (Alm_TripPoint[57] - Alm_Hysteresis[57])) THEN
    Alm_OffDelayTmr_s[57] := Alm_OffDelayTmr_s[57] + dt_s;
    Alm_OnDelayTmr_s[57] := 0.0;
    IF (Alm_OffDelayTmr_s[57] >= Alm_OffDelayPreset_s[57]) THEN
        Alm_Active[57] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[57] := 0.0;
    Alm_OffDelayTmr_s[57] := 0.0;
END_IF;
IF Alm_Latched[57] AND (NOT Alm_Acked[57]) THEN
    Alm_UnackTmr_s[57] := Alm_UnackTmr_s[57] + dt_s;
    IF Alm_UnackTmr_s[57] >= 30.0 THEN
        Alm_Escalated[57] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[57] := 0.0;
END_IF;
IF Alm_Active[57] AND (Alm_Priority[57] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 58: Panel Distance Greater than Optimal H [mm] --- *)
IF (rTargetPanelDistance_mm >= Alm_TripPoint[58]) THEN
    Alm_OnDelayTmr_s[58] := Alm_OnDelayTmr_s[58] + dt_s;
    Alm_OffDelayTmr_s[58] := 0.0;
    IF (Alm_OnDelayTmr_s[58] >= Alm_OnDelayPreset_s[58]) AND (NOT Alm_Shelved[58]) THEN
        Alm_Active[58] := TRUE;
        Alm_Latched[58] := TRUE;
        Alm_Acked[58] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 58; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm <= (Alm_TripPoint[58] - Alm_Hysteresis[58])) THEN
    Alm_OffDelayTmr_s[58] := Alm_OffDelayTmr_s[58] + dt_s;
    Alm_OnDelayTmr_s[58] := 0.0;
    IF (Alm_OffDelayTmr_s[58] >= Alm_OffDelayPreset_s[58]) THEN
        Alm_Active[58] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[58] := 0.0;
    Alm_OffDelayTmr_s[58] := 0.0;
END_IF;
IF Alm_Latched[58] AND (NOT Alm_Acked[58]) THEN
    Alm_UnackTmr_s[58] := Alm_UnackTmr_s[58] + dt_s;
    IF Alm_UnackTmr_s[58] >= 30.0 THEN
        Alm_Escalated[58] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[58] := 0.0;
END_IF;
IF Alm_Active[58] AND (Alm_Priority[58] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 59: Panel Proximity Warning Zone L [mm] --- *)
IF (rTargetPanelDistance_mm <= Alm_TripPoint[59]) THEN
    Alm_OnDelayTmr_s[59] := Alm_OnDelayTmr_s[59] + dt_s;
    Alm_OffDelayTmr_s[59] := 0.0;
    IF (Alm_OnDelayTmr_s[59] >= Alm_OnDelayPreset_s[59]) AND (NOT Alm_Shelved[59]) THEN
        Alm_Active[59] := TRUE;
        Alm_Latched[59] := TRUE;
        Alm_Acked[59] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 59;
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm >= (Alm_TripPoint[59] + Alm_Hysteresis[59])) THEN
    Alm_OffDelayTmr_s[59] := Alm_OffDelayTmr_s[59] + dt_s;
    Alm_OnDelayTmr_s[59] := 0.0;
    IF (Alm_OffDelayTmr_s[59] >= Alm_OffDelayPreset_s[59]) THEN
        Alm_Active[59] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[59] := 0.0;
    Alm_OffDelayTmr_s[59] := 0.0;
END_IF;
IF Alm_Latched[59] AND (NOT Alm_Acked[59]) THEN
    Alm_UnackTmr_s[59] := Alm_UnackTmr_s[59] + dt_s;
    IF Alm_UnackTmr_s[59] >= 30.0 THEN
        Alm_Escalated[59] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[59] := 0.0;
END_IF;
IF Alm_Active[59] AND (Alm_Priority[59] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 60: Panel Crash Avoidance E-Stop Trip LL [mm] --- *)
IF (rTargetPanelDistance_mm <= Alm_TripPoint[60]) THEN
    Alm_OnDelayTmr_s[60] := Alm_OnDelayTmr_s[60] + dt_s;
    Alm_OffDelayTmr_s[60] := 0.0;
    IF (Alm_OnDelayTmr_s[60] >= Alm_OnDelayPreset_s[60]) AND (NOT Alm_Shelved[60]) THEN
        Alm_Active[60] := TRUE;
        Alm_Latched[60] := TRUE;
        Alm_Acked[60] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 60;
        END_IF;
    END_IF;
ELSIF (rTargetPanelDistance_mm >= (Alm_TripPoint[60] + Alm_Hysteresis[60])) THEN
    Alm_OffDelayTmr_s[60] := Alm_OffDelayTmr_s[60] + dt_s;
    Alm_OnDelayTmr_s[60] := 0.0;
    IF (Alm_OffDelayTmr_s[60] >= Alm_OffDelayPreset_s[60]) THEN
        Alm_Active[60] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[60] := 0.0;
    Alm_OffDelayTmr_s[60] := 0.0;
END_IF;
IF Alm_Latched[60] AND (NOT Alm_Acked[60]) THEN
    Alm_UnackTmr_s[60] := Alm_UnackTmr_s[60] + dt_s;
    IF Alm_UnackTmr_s[60] >= 30.0 THEN
        Alm_Escalated[60] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[60] := 0.0;
END_IF;
IF Alm_Active[60] AND (Alm_Priority[60] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 61: Solvent Vapor Explosive Mixture Trip HH [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL >= Alm_TripPoint[61]) THEN
    Alm_OnDelayTmr_s[61] := Alm_OnDelayTmr_s[61] + dt_s;
    Alm_OffDelayTmr_s[61] := 0.0;
    IF (Alm_OnDelayTmr_s[61] >= Alm_OnDelayPreset_s[61]) AND (NOT Alm_Shelved[61]) THEN
        Alm_Active[61] := TRUE;
        Alm_Latched[61] := TRUE;
        Alm_Acked[61] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 61; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL <= (Alm_TripPoint[61] - Alm_Hysteresis[61])) THEN
    Alm_OffDelayTmr_s[61] := Alm_OffDelayTmr_s[61] + dt_s;
    Alm_OnDelayTmr_s[61] := 0.0;
    IF (Alm_OffDelayTmr_s[61] >= Alm_OffDelayPreset_s[61]) THEN
        Alm_Active[61] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[61] := 0.0;
    Alm_OffDelayTmr_s[61] := 0.0;
END_IF;
IF Alm_Latched[61] AND (NOT Alm_Acked[61]) THEN
    Alm_UnackTmr_s[61] := Alm_UnackTmr_s[61] + dt_s;
    IF Alm_UnackTmr_s[61] >= 30.0 THEN
        Alm_Escalated[61] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[61] := 0.0;
END_IF;
IF Alm_Active[61] AND (Alm_Priority[61] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 62: Solvent Vapor High Warning H [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL >= Alm_TripPoint[62]) THEN
    Alm_OnDelayTmr_s[62] := Alm_OnDelayTmr_s[62] + dt_s;
    Alm_OffDelayTmr_s[62] := 0.0;
    IF (Alm_OnDelayTmr_s[62] >= Alm_OnDelayPreset_s[62]) AND (NOT Alm_Shelved[62]) THEN
        Alm_Active[62] := TRUE;
        Alm_Latched[62] := TRUE;
        Alm_Acked[62] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 62; (* Latch Root Cause First-Out *)
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL <= (Alm_TripPoint[62] - Alm_Hysteresis[62])) THEN
    Alm_OffDelayTmr_s[62] := Alm_OffDelayTmr_s[62] + dt_s;
    Alm_OnDelayTmr_s[62] := 0.0;
    IF (Alm_OffDelayTmr_s[62] >= Alm_OffDelayPreset_s[62]) THEN
        Alm_Active[62] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[62] := 0.0;
    Alm_OffDelayTmr_s[62] := 0.0;
END_IF;
IF Alm_Latched[62] AND (NOT Alm_Acked[62]) THEN
    Alm_UnackTmr_s[62] := Alm_UnackTmr_s[62] + dt_s;
    IF Alm_UnackTmr_s[62] >= 30.0 THEN
        Alm_Escalated[62] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[62] := 0.0;
END_IF;
IF Alm_Active[62] AND (Alm_Priority[62] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 63: Solvent Vapor Drift Above Baseline L [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL <= Alm_TripPoint[63]) THEN
    Alm_OnDelayTmr_s[63] := Alm_OnDelayTmr_s[63] + dt_s;
    Alm_OffDelayTmr_s[63] := 0.0;
    IF (Alm_OnDelayTmr_s[63] >= Alm_OnDelayPreset_s[63]) AND (NOT Alm_Shelved[63]) THEN
        Alm_Active[63] := TRUE;
        Alm_Latched[63] := TRUE;
        Alm_Acked[63] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 63;
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL >= (Alm_TripPoint[63] + Alm_Hysteresis[63])) THEN
    Alm_OffDelayTmr_s[63] := Alm_OffDelayTmr_s[63] + dt_s;
    Alm_OnDelayTmr_s[63] := 0.0;
    IF (Alm_OffDelayTmr_s[63] >= Alm_OffDelayPreset_s[63]) THEN
        Alm_Active[63] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[63] := 0.0;
    Alm_OffDelayTmr_s[63] := 0.0;
END_IF;
IF Alm_Latched[63] AND (NOT Alm_Acked[63]) THEN
    Alm_UnackTmr_s[63] := Alm_UnackTmr_s[63] + dt_s;
    IF Alm_UnackTmr_s[63] >= 30.0 THEN
        Alm_Escalated[63] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[63] := 0.0;
END_IF;
IF Alm_Active[63] AND (Alm_Priority[63] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;

(* --- Alarm 64: LEL Gas Sniffer Sensor Zero Fail LL [%LEL] --- *)
IF (rLelVaporConcentration_PctLEL <= Alm_TripPoint[64]) THEN
    Alm_OnDelayTmr_s[64] := Alm_OnDelayTmr_s[64] + dt_s;
    Alm_OffDelayTmr_s[64] := 0.0;
    IF (Alm_OnDelayTmr_s[64] >= Alm_OnDelayPreset_s[64]) AND (NOT Alm_Shelved[64]) THEN
        Alm_Active[64] := TRUE;
        Alm_Latched[64] := TRUE;
        Alm_Acked[64] := FALSE;
        IF iFirstOut_AlarmID = 0 THEN
            iFirstOut_AlarmID := 64;
        END_IF;
    END_IF;
ELSIF (rLelVaporConcentration_PctLEL >= (Alm_TripPoint[64] + Alm_Hysteresis[64])) THEN
    Alm_OffDelayTmr_s[64] := Alm_OffDelayTmr_s[64] + dt_s;
    Alm_OnDelayTmr_s[64] := 0.0;
    IF (Alm_OffDelayTmr_s[64] >= Alm_OffDelayPreset_s[64]) THEN
        Alm_Active[64] := FALSE;
    END_IF;
ELSE
    Alm_OnDelayTmr_s[64] := 0.0;
    Alm_OffDelayTmr_s[64] := 0.0;
END_IF;
IF Alm_Latched[64] AND (NOT Alm_Acked[64]) THEN
    Alm_UnackTmr_s[64] := Alm_UnackTmr_s[64] + dt_s;
    IF Alm_UnackTmr_s[64] >= 30.0 THEN
        Alm_Escalated[64] := TRUE; (* Escalate Alarm Priority *)
    END_IF;
ELSE
    Alm_UnackTmr_s[64] := 0.0;
END_IF;
IF Alm_Active[64] AND (Alm_Priority[64] >= 4) THEN
    bSafetyTripInterlockOpen := TRUE; (* Critical Plant Safety Trip *)
END_IF;
