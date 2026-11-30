(* =================================================================================================== *)
(* PHASE 8: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                *)
(* 16 Process Channels: Stand Forces, Thickness, Temperature, Looper Tensions, Descaler Pressure       *)
(* =================================================================================================== *)

nTotalActiveAlarmsCount := 0;
bAnyCriticalAlarmActive := FALSE;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #01: Stand F1 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm01_MonitoredValue := fF1_TotalRollForce_kN;
fAlarm01_TripLimit_HH   := 38000.0;
fAlarm01_TripLimit_H    := 32000.0;
fAlarm01_TripLimit_L    := 4000.0;
fAlarm01_TripLimit_LL   := 2000.0;
fAlarm01_HysteresisBand := 500.0;
nAlarm01_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm01_MonitoredValue >= fAlarm01_TripLimit_HH THEN
    fAlarm01_Timer_HH := fAlarm01_Timer_HH + fCycleTime_dt;
    IF fAlarm01_Timer_HH >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_HH  := TRUE;
        bAlarm01_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue < (fAlarm01_TripLimit_HH - fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_HH := 0.0;
    bAlarm01_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm01_MonitoredValue >= fAlarm01_TripLimit_H THEN
    fAlarm01_Timer_H := fAlarm01_Timer_H + fCycleTime_dt;
    IF fAlarm01_Timer_H >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_H := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue < (fAlarm01_TripLimit_H - fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_H := 0.0;
    bAlarm01_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm01_MonitoredValue <= fAlarm01_TripLimit_L THEN
    fAlarm01_Timer_L := fAlarm01_Timer_L + fCycleTime_dt;
    IF fAlarm01_Timer_L >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_L := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue > (fAlarm01_TripLimit_L + fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_L := 0.0;
    bAlarm01_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm01_MonitoredValue <= fAlarm01_TripLimit_LL THEN
    fAlarm01_Timer_LL := fAlarm01_Timer_LL + fCycleTime_dt;
    IF fAlarm01_Timer_LL >= fAlarm01_DebounceOnTime THEN
        bAlarm01_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm01_MonitoredValue > (fAlarm01_TripLimit_LL + fAlarm01_HysteresisBand) THEN
    fAlarm01_Timer_LL := 0.0;
    bAlarm01_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm01_Latched_HH := FALSE;
END_IF;
IF bAlarm01_Active_HH OR bAlarm01_Active_H OR bAlarm01_Active_L OR bAlarm01_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #02: Stand F2 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm02_MonitoredValue := fF2_TotalRollForce_kN;
fAlarm02_TripLimit_HH   := 38000.0;
fAlarm02_TripLimit_H    := 32000.0;
fAlarm02_TripLimit_L    := 4000.0;
fAlarm02_TripLimit_LL   := 2000.0;
fAlarm02_HysteresisBand := 500.0;
nAlarm02_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm02_MonitoredValue >= fAlarm02_TripLimit_HH THEN
    fAlarm02_Timer_HH := fAlarm02_Timer_HH + fCycleTime_dt;
    IF fAlarm02_Timer_HH >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_HH  := TRUE;
        bAlarm02_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue < (fAlarm02_TripLimit_HH - fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_HH := 0.0;
    bAlarm02_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm02_MonitoredValue >= fAlarm02_TripLimit_H THEN
    fAlarm02_Timer_H := fAlarm02_Timer_H + fCycleTime_dt;
    IF fAlarm02_Timer_H >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_H := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue < (fAlarm02_TripLimit_H - fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_H := 0.0;
    bAlarm02_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm02_MonitoredValue <= fAlarm02_TripLimit_L THEN
    fAlarm02_Timer_L := fAlarm02_Timer_L + fCycleTime_dt;
    IF fAlarm02_Timer_L >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_L := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue > (fAlarm02_TripLimit_L + fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_L := 0.0;
    bAlarm02_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm02_MonitoredValue <= fAlarm02_TripLimit_LL THEN
    fAlarm02_Timer_LL := fAlarm02_Timer_LL + fCycleTime_dt;
    IF fAlarm02_Timer_LL >= fAlarm02_DebounceOnTime THEN
        bAlarm02_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm02_MonitoredValue > (fAlarm02_TripLimit_LL + fAlarm02_HysteresisBand) THEN
    fAlarm02_Timer_LL := 0.0;
    bAlarm02_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm02_Latched_HH := FALSE;
END_IF;
IF bAlarm02_Active_HH OR bAlarm02_Active_H OR bAlarm02_Active_L OR bAlarm02_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #03: Stand F3 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm03_MonitoredValue := fF3_TotalRollForce_kN;
fAlarm03_TripLimit_HH   := 38000.0;
fAlarm03_TripLimit_H    := 32000.0;
fAlarm03_TripLimit_L    := 4000.0;
fAlarm03_TripLimit_LL   := 2000.0;
fAlarm03_HysteresisBand := 500.0;
nAlarm03_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm03_MonitoredValue >= fAlarm03_TripLimit_HH THEN
    fAlarm03_Timer_HH := fAlarm03_Timer_HH + fCycleTime_dt;
    IF fAlarm03_Timer_HH >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_HH  := TRUE;
        bAlarm03_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue < (fAlarm03_TripLimit_HH - fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_HH := 0.0;
    bAlarm03_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm03_MonitoredValue >= fAlarm03_TripLimit_H THEN
    fAlarm03_Timer_H := fAlarm03_Timer_H + fCycleTime_dt;
    IF fAlarm03_Timer_H >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_H := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue < (fAlarm03_TripLimit_H - fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_H := 0.0;
    bAlarm03_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm03_MonitoredValue <= fAlarm03_TripLimit_L THEN
    fAlarm03_Timer_L := fAlarm03_Timer_L + fCycleTime_dt;
    IF fAlarm03_Timer_L >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_L := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue > (fAlarm03_TripLimit_L + fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_L := 0.0;
    bAlarm03_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm03_MonitoredValue <= fAlarm03_TripLimit_LL THEN
    fAlarm03_Timer_LL := fAlarm03_Timer_LL + fCycleTime_dt;
    IF fAlarm03_Timer_LL >= fAlarm03_DebounceOnTime THEN
        bAlarm03_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm03_MonitoredValue > (fAlarm03_TripLimit_LL + fAlarm03_HysteresisBand) THEN
    fAlarm03_Timer_LL := 0.0;
    bAlarm03_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm03_Latched_HH := FALSE;
END_IF;
IF bAlarm03_Active_HH OR bAlarm03_Active_H OR bAlarm03_Active_L OR bAlarm03_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #04: Stand F4 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm04_MonitoredValue := fF4_TotalRollForce_kN;
fAlarm04_TripLimit_HH   := 38000.0;
fAlarm04_TripLimit_H    := 32000.0;
fAlarm04_TripLimit_L    := 4000.0;
fAlarm04_TripLimit_LL   := 2000.0;
fAlarm04_HysteresisBand := 500.0;
nAlarm04_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm04_MonitoredValue >= fAlarm04_TripLimit_HH THEN
    fAlarm04_Timer_HH := fAlarm04_Timer_HH + fCycleTime_dt;
    IF fAlarm04_Timer_HH >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_HH  := TRUE;
        bAlarm04_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue < (fAlarm04_TripLimit_HH - fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_HH := 0.0;
    bAlarm04_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm04_MonitoredValue >= fAlarm04_TripLimit_H THEN
    fAlarm04_Timer_H := fAlarm04_Timer_H + fCycleTime_dt;
    IF fAlarm04_Timer_H >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_H := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue < (fAlarm04_TripLimit_H - fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_H := 0.0;
    bAlarm04_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm04_MonitoredValue <= fAlarm04_TripLimit_L THEN
    fAlarm04_Timer_L := fAlarm04_Timer_L + fCycleTime_dt;
    IF fAlarm04_Timer_L >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_L := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue > (fAlarm04_TripLimit_L + fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_L := 0.0;
    bAlarm04_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm04_MonitoredValue <= fAlarm04_TripLimit_LL THEN
    fAlarm04_Timer_LL := fAlarm04_Timer_LL + fCycleTime_dt;
    IF fAlarm04_Timer_LL >= fAlarm04_DebounceOnTime THEN
        bAlarm04_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm04_MonitoredValue > (fAlarm04_TripLimit_LL + fAlarm04_HysteresisBand) THEN
    fAlarm04_Timer_LL := 0.0;
    bAlarm04_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm04_Latched_HH := FALSE;
END_IF;
IF bAlarm04_Active_HH OR bAlarm04_Active_H OR bAlarm04_Active_L OR bAlarm04_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #05: Stand F5 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm05_MonitoredValue := fF5_TotalRollForce_kN;
fAlarm05_TripLimit_HH   := 35000.0;
fAlarm05_TripLimit_H    := 30000.0;
fAlarm05_TripLimit_L    := 3500.0;
fAlarm05_TripLimit_LL   := 1800.0;
fAlarm05_HysteresisBand := 500.0;
nAlarm05_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm05_MonitoredValue >= fAlarm05_TripLimit_HH THEN
    fAlarm05_Timer_HH := fAlarm05_Timer_HH + fCycleTime_dt;
    IF fAlarm05_Timer_HH >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_HH  := TRUE;
        bAlarm05_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue < (fAlarm05_TripLimit_HH - fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_HH := 0.0;
    bAlarm05_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm05_MonitoredValue >= fAlarm05_TripLimit_H THEN
    fAlarm05_Timer_H := fAlarm05_Timer_H + fCycleTime_dt;
    IF fAlarm05_Timer_H >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_H := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue < (fAlarm05_TripLimit_H - fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_H := 0.0;
    bAlarm05_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm05_MonitoredValue <= fAlarm05_TripLimit_L THEN
    fAlarm05_Timer_L := fAlarm05_Timer_L + fCycleTime_dt;
    IF fAlarm05_Timer_L >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_L := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue > (fAlarm05_TripLimit_L + fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_L := 0.0;
    bAlarm05_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm05_MonitoredValue <= fAlarm05_TripLimit_LL THEN
    fAlarm05_Timer_LL := fAlarm05_Timer_LL + fCycleTime_dt;
    IF fAlarm05_Timer_LL >= fAlarm05_DebounceOnTime THEN
        bAlarm05_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm05_MonitoredValue > (fAlarm05_TripLimit_LL + fAlarm05_HysteresisBand) THEN
    fAlarm05_Timer_LL := 0.0;
    bAlarm05_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm05_Latched_HH := FALSE;
END_IF;
IF bAlarm05_Active_HH OR bAlarm05_Active_H OR bAlarm05_Active_L OR bAlarm05_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #06: Stand F6 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm06_MonitoredValue := fF6_TotalRollForce_kN;
fAlarm06_TripLimit_HH   := 32000.0;
fAlarm06_TripLimit_H    := 27000.0;
fAlarm06_TripLimit_L    := 3000.0;
fAlarm06_TripLimit_LL   := 1500.0;
fAlarm06_HysteresisBand := 500.0;
nAlarm06_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm06_MonitoredValue >= fAlarm06_TripLimit_HH THEN
    fAlarm06_Timer_HH := fAlarm06_Timer_HH + fCycleTime_dt;
    IF fAlarm06_Timer_HH >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_HH  := TRUE;
        bAlarm06_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue < (fAlarm06_TripLimit_HH - fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_HH := 0.0;
    bAlarm06_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm06_MonitoredValue >= fAlarm06_TripLimit_H THEN
    fAlarm06_Timer_H := fAlarm06_Timer_H + fCycleTime_dt;
    IF fAlarm06_Timer_H >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_H := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue < (fAlarm06_TripLimit_H - fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_H := 0.0;
    bAlarm06_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm06_MonitoredValue <= fAlarm06_TripLimit_L THEN
    fAlarm06_Timer_L := fAlarm06_Timer_L + fCycleTime_dt;
    IF fAlarm06_Timer_L >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_L := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue > (fAlarm06_TripLimit_L + fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_L := 0.0;
    bAlarm06_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm06_MonitoredValue <= fAlarm06_TripLimit_LL THEN
    fAlarm06_Timer_LL := fAlarm06_Timer_LL + fCycleTime_dt;
    IF fAlarm06_Timer_LL >= fAlarm06_DebounceOnTime THEN
        bAlarm06_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm06_MonitoredValue > (fAlarm06_TripLimit_LL + fAlarm06_HysteresisBand) THEN
    fAlarm06_Timer_LL := 0.0;
    bAlarm06_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm06_Latched_HH := FALSE;
END_IF;
IF bAlarm06_Active_HH OR bAlarm06_Active_H OR bAlarm06_Active_L OR bAlarm06_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #07: Stand F7 Total Roll Force [kN] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm07_MonitoredValue := fF7_TotalRollForce_kN;
fAlarm07_TripLimit_HH   := 28000.0;
fAlarm07_TripLimit_H    := 24000.0;
fAlarm07_TripLimit_L    := 2500.0;
fAlarm07_TripLimit_LL   := 1200.0;
fAlarm07_HysteresisBand := 500.0;
nAlarm07_PriorityLevel  := 4;

(* High-High Critical Trip Evaluation *)
IF fAlarm07_MonitoredValue >= fAlarm07_TripLimit_HH THEN
    fAlarm07_Timer_HH := fAlarm07_Timer_HH + fCycleTime_dt;
    IF fAlarm07_Timer_HH >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_HH  := TRUE;
        bAlarm07_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue < (fAlarm07_TripLimit_HH - fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_HH := 0.0;
    bAlarm07_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm07_MonitoredValue >= fAlarm07_TripLimit_H THEN
    fAlarm07_Timer_H := fAlarm07_Timer_H + fCycleTime_dt;
    IF fAlarm07_Timer_H >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_H := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue < (fAlarm07_TripLimit_H - fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_H := 0.0;
    bAlarm07_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm07_MonitoredValue <= fAlarm07_TripLimit_L THEN
    fAlarm07_Timer_L := fAlarm07_Timer_L + fCycleTime_dt;
    IF fAlarm07_Timer_L >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_L := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue > (fAlarm07_TripLimit_L + fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_L := 0.0;
    bAlarm07_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm07_MonitoredValue <= fAlarm07_TripLimit_LL THEN
    fAlarm07_Timer_LL := fAlarm07_Timer_LL + fCycleTime_dt;
    IF fAlarm07_Timer_LL >= fAlarm07_DebounceOnTime THEN
        bAlarm07_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm07_MonitoredValue > (fAlarm07_TripLimit_LL + fAlarm07_HysteresisBand) THEN
    fAlarm07_Timer_LL := 0.0;
    bAlarm07_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm07_Latched_HH := FALSE;
END_IF;
IF bAlarm07_Active_HH OR bAlarm07_Active_H OR bAlarm07_Active_L OR bAlarm07_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #08: Exit Strip Thickness Deviation [um] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm08_MonitoredValue := fExitStripThicknessError_um;
fAlarm08_TripLimit_HH   := 120.0;
fAlarm08_TripLimit_H    := 60.0;
fAlarm08_TripLimit_L    := -60.0;
fAlarm08_TripLimit_LL   := -120.0;
fAlarm08_HysteresisBand := 10.0;
nAlarm08_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm08_MonitoredValue >= fAlarm08_TripLimit_HH THEN
    fAlarm08_Timer_HH := fAlarm08_Timer_HH + fCycleTime_dt;
    IF fAlarm08_Timer_HH >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_HH  := TRUE;
        bAlarm08_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue < (fAlarm08_TripLimit_HH - fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_HH := 0.0;
    bAlarm08_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm08_MonitoredValue >= fAlarm08_TripLimit_H THEN
    fAlarm08_Timer_H := fAlarm08_Timer_H + fCycleTime_dt;
    IF fAlarm08_Timer_H >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_H := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue < (fAlarm08_TripLimit_H - fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_H := 0.0;
    bAlarm08_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm08_MonitoredValue <= fAlarm08_TripLimit_L THEN
    fAlarm08_Timer_L := fAlarm08_Timer_L + fCycleTime_dt;
    IF fAlarm08_Timer_L >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_L := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue > (fAlarm08_TripLimit_L + fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_L := 0.0;
    bAlarm08_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm08_MonitoredValue <= fAlarm08_TripLimit_LL THEN
    fAlarm08_Timer_LL := fAlarm08_Timer_LL + fCycleTime_dt;
    IF fAlarm08_Timer_LL >= fAlarm08_DebounceOnTime THEN
        bAlarm08_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm08_MonitoredValue > (fAlarm08_TripLimit_LL + fAlarm08_HysteresisBand) THEN
    fAlarm08_Timer_LL := 0.0;
    bAlarm08_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm08_Latched_HH := FALSE;
END_IF;
IF bAlarm08_Active_HH OR bAlarm08_Active_H OR bAlarm08_Active_L OR bAlarm08_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #09: F7 Exit Finishing Delivery Temp [deg C] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm09_MonitoredValue := fExitFinishingTempVoted_degC;
fAlarm09_TripLimit_HH   := 950.0;
fAlarm09_TripLimit_H    := 925.0;
fAlarm09_TripLimit_L    := 845.0;
fAlarm09_TripLimit_LL   := 815.0;
fAlarm09_HysteresisBand := 15.0;
nAlarm09_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm09_MonitoredValue >= fAlarm09_TripLimit_HH THEN
    fAlarm09_Timer_HH := fAlarm09_Timer_HH + fCycleTime_dt;
    IF fAlarm09_Timer_HH >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_HH  := TRUE;
        bAlarm09_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue < (fAlarm09_TripLimit_HH - fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_HH := 0.0;
    bAlarm09_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm09_MonitoredValue >= fAlarm09_TripLimit_H THEN
    fAlarm09_Timer_H := fAlarm09_Timer_H + fCycleTime_dt;
    IF fAlarm09_Timer_H >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_H := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue < (fAlarm09_TripLimit_H - fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_H := 0.0;
    bAlarm09_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm09_MonitoredValue <= fAlarm09_TripLimit_L THEN
    fAlarm09_Timer_L := fAlarm09_Timer_L + fCycleTime_dt;
    IF fAlarm09_Timer_L >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_L := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue > (fAlarm09_TripLimit_L + fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_L := 0.0;
    bAlarm09_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm09_MonitoredValue <= fAlarm09_TripLimit_LL THEN
    fAlarm09_Timer_LL := fAlarm09_Timer_LL + fCycleTime_dt;
    IF fAlarm09_Timer_LL >= fAlarm09_DebounceOnTime THEN
        bAlarm09_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm09_MonitoredValue > (fAlarm09_TripLimit_LL + fAlarm09_HysteresisBand) THEN
    fAlarm09_Timer_LL := 0.0;
    bAlarm09_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm09_Latched_HH := FALSE;
END_IF;
IF bAlarm09_Active_HH OR bAlarm09_Active_H OR bAlarm09_Active_L OR bAlarm09_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #10: Looper L1 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm10_MonitoredValue := fL1_EstimatedSpecificTension;
fAlarm10_TripLimit_HH   := 32.0;
fAlarm10_TripLimit_H    := 26.0;
fAlarm10_TripLimit_L    := 6.0;
fAlarm10_TripLimit_LL   := 2.5;
fAlarm10_HysteresisBand := 1.5;
nAlarm10_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm10_MonitoredValue >= fAlarm10_TripLimit_HH THEN
    fAlarm10_Timer_HH := fAlarm10_Timer_HH + fCycleTime_dt;
    IF fAlarm10_Timer_HH >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_HH  := TRUE;
        bAlarm10_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue < (fAlarm10_TripLimit_HH - fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_HH := 0.0;
    bAlarm10_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm10_MonitoredValue >= fAlarm10_TripLimit_H THEN
    fAlarm10_Timer_H := fAlarm10_Timer_H + fCycleTime_dt;
    IF fAlarm10_Timer_H >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_H := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue < (fAlarm10_TripLimit_H - fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_H := 0.0;
    bAlarm10_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm10_MonitoredValue <= fAlarm10_TripLimit_L THEN
    fAlarm10_Timer_L := fAlarm10_Timer_L + fCycleTime_dt;
    IF fAlarm10_Timer_L >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_L := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue > (fAlarm10_TripLimit_L + fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_L := 0.0;
    bAlarm10_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm10_MonitoredValue <= fAlarm10_TripLimit_LL THEN
    fAlarm10_Timer_LL := fAlarm10_Timer_LL + fCycleTime_dt;
    IF fAlarm10_Timer_LL >= fAlarm10_DebounceOnTime THEN
        bAlarm10_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm10_MonitoredValue > (fAlarm10_TripLimit_LL + fAlarm10_HysteresisBand) THEN
    fAlarm10_Timer_LL := 0.0;
    bAlarm10_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm10_Latched_HH := FALSE;
END_IF;
IF bAlarm10_Active_HH OR bAlarm10_Active_H OR bAlarm10_Active_L OR bAlarm10_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #11: Looper L2 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm11_MonitoredValue := fL2_EstimatedSpecificTension;
fAlarm11_TripLimit_HH   := 32.0;
fAlarm11_TripLimit_H    := 26.0;
fAlarm11_TripLimit_L    := 6.0;
fAlarm11_TripLimit_LL   := 2.5;
fAlarm11_HysteresisBand := 1.5;
nAlarm11_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm11_MonitoredValue >= fAlarm11_TripLimit_HH THEN
    fAlarm11_Timer_HH := fAlarm11_Timer_HH + fCycleTime_dt;
    IF fAlarm11_Timer_HH >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_HH  := TRUE;
        bAlarm11_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue < (fAlarm11_TripLimit_HH - fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_HH := 0.0;
    bAlarm11_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm11_MonitoredValue >= fAlarm11_TripLimit_H THEN
    fAlarm11_Timer_H := fAlarm11_Timer_H + fCycleTime_dt;
    IF fAlarm11_Timer_H >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_H := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue < (fAlarm11_TripLimit_H - fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_H := 0.0;
    bAlarm11_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm11_MonitoredValue <= fAlarm11_TripLimit_L THEN
    fAlarm11_Timer_L := fAlarm11_Timer_L + fCycleTime_dt;
    IF fAlarm11_Timer_L >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_L := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue > (fAlarm11_TripLimit_L + fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_L := 0.0;
    bAlarm11_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm11_MonitoredValue <= fAlarm11_TripLimit_LL THEN
    fAlarm11_Timer_LL := fAlarm11_Timer_LL + fCycleTime_dt;
    IF fAlarm11_Timer_LL >= fAlarm11_DebounceOnTime THEN
        bAlarm11_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm11_MonitoredValue > (fAlarm11_TripLimit_LL + fAlarm11_HysteresisBand) THEN
    fAlarm11_Timer_LL := 0.0;
    bAlarm11_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm11_Latched_HH := FALSE;
END_IF;
IF bAlarm11_Active_HH OR bAlarm11_Active_H OR bAlarm11_Active_L OR bAlarm11_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #12: Looper L3 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm12_MonitoredValue := fL3_EstimatedSpecificTension;
fAlarm12_TripLimit_HH   := 34.0;
fAlarm12_TripLimit_H    := 28.0;
fAlarm12_TripLimit_L    := 6.5;
fAlarm12_TripLimit_LL   := 2.5;
fAlarm12_HysteresisBand := 1.5;
nAlarm12_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm12_MonitoredValue >= fAlarm12_TripLimit_HH THEN
    fAlarm12_Timer_HH := fAlarm12_Timer_HH + fCycleTime_dt;
    IF fAlarm12_Timer_HH >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_HH  := TRUE;
        bAlarm12_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue < (fAlarm12_TripLimit_HH - fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_HH := 0.0;
    bAlarm12_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm12_MonitoredValue >= fAlarm12_TripLimit_H THEN
    fAlarm12_Timer_H := fAlarm12_Timer_H + fCycleTime_dt;
    IF fAlarm12_Timer_H >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_H := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue < (fAlarm12_TripLimit_H - fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_H := 0.0;
    bAlarm12_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm12_MonitoredValue <= fAlarm12_TripLimit_L THEN
    fAlarm12_Timer_L := fAlarm12_Timer_L + fCycleTime_dt;
    IF fAlarm12_Timer_L >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_L := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue > (fAlarm12_TripLimit_L + fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_L := 0.0;
    bAlarm12_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm12_MonitoredValue <= fAlarm12_TripLimit_LL THEN
    fAlarm12_Timer_LL := fAlarm12_Timer_LL + fCycleTime_dt;
    IF fAlarm12_Timer_LL >= fAlarm12_DebounceOnTime THEN
        bAlarm12_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm12_MonitoredValue > (fAlarm12_TripLimit_LL + fAlarm12_HysteresisBand) THEN
    fAlarm12_Timer_LL := 0.0;
    bAlarm12_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm12_Latched_HH := FALSE;
END_IF;
IF bAlarm12_Active_HH OR bAlarm12_Active_H OR bAlarm12_Active_L OR bAlarm12_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #13: Looper L4 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm13_MonitoredValue := fL4_EstimatedSpecificTension;
fAlarm13_TripLimit_HH   := 34.0;
fAlarm13_TripLimit_H    := 28.0;
fAlarm13_TripLimit_L    := 7.0;
fAlarm13_TripLimit_LL   := 3.0;
fAlarm13_HysteresisBand := 1.5;
nAlarm13_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm13_MonitoredValue >= fAlarm13_TripLimit_HH THEN
    fAlarm13_Timer_HH := fAlarm13_Timer_HH + fCycleTime_dt;
    IF fAlarm13_Timer_HH >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_HH  := TRUE;
        bAlarm13_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue < (fAlarm13_TripLimit_HH - fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_HH := 0.0;
    bAlarm13_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm13_MonitoredValue >= fAlarm13_TripLimit_H THEN
    fAlarm13_Timer_H := fAlarm13_Timer_H + fCycleTime_dt;
    IF fAlarm13_Timer_H >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_H := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue < (fAlarm13_TripLimit_H - fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_H := 0.0;
    bAlarm13_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm13_MonitoredValue <= fAlarm13_TripLimit_L THEN
    fAlarm13_Timer_L := fAlarm13_Timer_L + fCycleTime_dt;
    IF fAlarm13_Timer_L >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_L := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue > (fAlarm13_TripLimit_L + fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_L := 0.0;
    bAlarm13_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm13_MonitoredValue <= fAlarm13_TripLimit_LL THEN
    fAlarm13_Timer_LL := fAlarm13_Timer_LL + fCycleTime_dt;
    IF fAlarm13_Timer_LL >= fAlarm13_DebounceOnTime THEN
        bAlarm13_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm13_MonitoredValue > (fAlarm13_TripLimit_LL + fAlarm13_HysteresisBand) THEN
    fAlarm13_Timer_LL := 0.0;
    bAlarm13_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm13_Latched_HH := FALSE;
END_IF;
IF bAlarm13_Active_HH OR bAlarm13_Active_H OR bAlarm13_Active_L OR bAlarm13_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #14: Looper L5 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm14_MonitoredValue := fL5_EstimatedSpecificTension;
fAlarm14_TripLimit_HH   := 36.0;
fAlarm14_TripLimit_H    := 30.0;
fAlarm14_TripLimit_L    := 7.5;
fAlarm14_TripLimit_LL   := 3.5;
fAlarm14_HysteresisBand := 1.5;
nAlarm14_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm14_MonitoredValue >= fAlarm14_TripLimit_HH THEN
    fAlarm14_Timer_HH := fAlarm14_Timer_HH + fCycleTime_dt;
    IF fAlarm14_Timer_HH >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_HH  := TRUE;
        bAlarm14_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue < (fAlarm14_TripLimit_HH - fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_HH := 0.0;
    bAlarm14_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm14_MonitoredValue >= fAlarm14_TripLimit_H THEN
    fAlarm14_Timer_H := fAlarm14_Timer_H + fCycleTime_dt;
    IF fAlarm14_Timer_H >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_H := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue < (fAlarm14_TripLimit_H - fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_H := 0.0;
    bAlarm14_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm14_MonitoredValue <= fAlarm14_TripLimit_L THEN
    fAlarm14_Timer_L := fAlarm14_Timer_L + fCycleTime_dt;
    IF fAlarm14_Timer_L >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_L := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue > (fAlarm14_TripLimit_L + fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_L := 0.0;
    bAlarm14_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm14_MonitoredValue <= fAlarm14_TripLimit_LL THEN
    fAlarm14_Timer_LL := fAlarm14_Timer_LL + fCycleTime_dt;
    IF fAlarm14_Timer_LL >= fAlarm14_DebounceOnTime THEN
        bAlarm14_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm14_MonitoredValue > (fAlarm14_TripLimit_LL + fAlarm14_HysteresisBand) THEN
    fAlarm14_Timer_LL := 0.0;
    bAlarm14_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm14_Latched_HH := FALSE;
END_IF;
IF bAlarm14_Active_HH OR bAlarm14_Active_H OR bAlarm14_Active_L OR bAlarm14_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #15: Looper L6 Specific Strip Tension [MPa] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm15_MonitoredValue := fL6_EstimatedSpecificTension;
fAlarm15_TripLimit_HH   := 38.0;
fAlarm15_TripLimit_H    := 32.0;
fAlarm15_TripLimit_L    := 8.0;
fAlarm15_TripLimit_LL   := 4.0;
fAlarm15_HysteresisBand := 1.5;
nAlarm15_PriorityLevel  := 3;

(* High-High Critical Trip Evaluation *)
IF fAlarm15_MonitoredValue >= fAlarm15_TripLimit_HH THEN
    fAlarm15_Timer_HH := fAlarm15_Timer_HH + fCycleTime_dt;
    IF fAlarm15_Timer_HH >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_HH  := TRUE;
        bAlarm15_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue < (fAlarm15_TripLimit_HH - fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_HH := 0.0;
    bAlarm15_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm15_MonitoredValue >= fAlarm15_TripLimit_H THEN
    fAlarm15_Timer_H := fAlarm15_Timer_H + fCycleTime_dt;
    IF fAlarm15_Timer_H >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_H := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue < (fAlarm15_TripLimit_H - fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_H := 0.0;
    bAlarm15_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm15_MonitoredValue <= fAlarm15_TripLimit_L THEN
    fAlarm15_Timer_L := fAlarm15_Timer_L + fCycleTime_dt;
    IF fAlarm15_Timer_L >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_L := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue > (fAlarm15_TripLimit_L + fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_L := 0.0;
    bAlarm15_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm15_MonitoredValue <= fAlarm15_TripLimit_LL THEN
    fAlarm15_Timer_LL := fAlarm15_Timer_LL + fCycleTime_dt;
    IF fAlarm15_Timer_LL >= fAlarm15_DebounceOnTime THEN
        bAlarm15_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm15_MonitoredValue > (fAlarm15_TripLimit_LL + fAlarm15_HysteresisBand) THEN
    fAlarm15_Timer_LL := 0.0;
    bAlarm15_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm15_Latched_HH := FALSE;
END_IF;
IF bAlarm15_Active_HH OR bAlarm15_Active_H OR bAlarm15_Active_L OR bAlarm15_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* --------------------------------------------------------------------------------------------------- *)
(* CHANNEL #16: Primary High-Pressure Descaler [bar] *)
(* --------------------------------------------------------------------------------------------------- *)
fAlarm16_MonitoredValue := fDescalingHeaderPressure;
fAlarm16_TripLimit_HH   := 225.0;
fAlarm16_TripLimit_H    := 210.0;
fAlarm16_TripLimit_L    := 145.0;
fAlarm16_TripLimit_LL   := 120.0;
fAlarm16_HysteresisBand := 8.0;
nAlarm16_PriorityLevel  := 2;

(* High-High Critical Trip Evaluation *)
IF fAlarm16_MonitoredValue >= fAlarm16_TripLimit_HH THEN
    fAlarm16_Timer_HH := fAlarm16_Timer_HH + fCycleTime_dt;
    IF fAlarm16_Timer_HH >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_HH  := TRUE;
        bAlarm16_Latched_HH := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue < (fAlarm16_TripLimit_HH - fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_HH := 0.0;
    bAlarm16_Active_HH := FALSE;
END_IF;

(* High Warning Evaluation *)
IF fAlarm16_MonitoredValue >= fAlarm16_TripLimit_H THEN
    fAlarm16_Timer_H := fAlarm16_Timer_H + fCycleTime_dt;
    IF fAlarm16_Timer_H >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_H := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue < (fAlarm16_TripLimit_H - fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_H := 0.0;
    bAlarm16_Active_H := FALSE;
END_IF;

(* Low Warning Evaluation *)
IF fAlarm16_MonitoredValue <= fAlarm16_TripLimit_L THEN
    fAlarm16_Timer_L := fAlarm16_Timer_L + fCycleTime_dt;
    IF fAlarm16_Timer_L >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_L := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue > (fAlarm16_TripLimit_L + fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_L := 0.0;
    bAlarm16_Active_L := FALSE;
END_IF;

(* Low-Low Critical Trip Evaluation *)
IF fAlarm16_MonitoredValue <= fAlarm16_TripLimit_LL THEN
    fAlarm16_Timer_LL := fAlarm16_Timer_LL + fCycleTime_dt;
    IF fAlarm16_Timer_LL >= fAlarm16_DebounceOnTime THEN
        bAlarm16_Active_LL := TRUE;
        bAnyCriticalAlarmActive := TRUE;
    END_IF;
ELSIF fAlarm16_MonitoredValue > (fAlarm16_TripLimit_LL + fAlarm16_HysteresisBand) THEN
    fAlarm16_Timer_LL := 0.0;
    bAlarm16_Active_LL := FALSE;
END_IF;

IF bReset THEN
    bAlarm16_Latched_HH := FALSE;
END_IF;
IF bAlarm16_Active_HH OR bAlarm16_Active_H OR bAlarm16_Active_L OR bAlarm16_Active_LL THEN
    nTotalActiveAlarmsCount := nTotalActiveAlarmsCount + 1;
END_IF;

(* Assemble ISA-18.2 32-Bit Alarm Summary Words *)
dwISA182_AlarmSummary_Word1 := 16#00000000; (* Stands F1 to F4 Forces *)
IF bAlarm01_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000001; END_IF;
IF bAlarm01_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000002; END_IF;
IF bAlarm02_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000010; END_IF;
IF bAlarm02_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000020; END_IF;
IF bAlarm03_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000100; END_IF;
IF bAlarm03_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00000200; END_IF;
IF bAlarm04_Active_HH THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00001000; END_IF;
IF bAlarm04_Active_H  THEN dwISA182_AlarmSummary_Word1 := dwISA182_AlarmSummary_Word1 OR 16#00002000; END_IF;

dwISA182_AlarmSummary_Word2 := 16#00000000; (* Stands F5 to F7 & Thickness *)
IF bAlarm05_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000001; END_IF;
IF bAlarm06_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000010; END_IF;
IF bAlarm07_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00000100; END_IF;
IF bAlarm08_Active_HH THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00001000; END_IF;
IF bAlarm08_Active_LL THEN dwISA182_AlarmSummary_Word2 := dwISA182_AlarmSummary_Word2 OR 16#00002000; END_IF;

dwISA182_AlarmSummary_Word3 := 16#00000000; (* Temp, Loopers 1 to 3 *)
IF bAlarm09_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000001; END_IF;
IF bAlarm10_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000010; END_IF;
IF bAlarm11_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00000100; END_IF;
IF bAlarm12_Active_HH THEN dwISA182_AlarmSummary_Word3 := dwISA182_AlarmSummary_Word3 OR 16#00001000; END_IF;

dwISA182_AlarmSummary_Word4 := 16#00000000; (* Loopers 4 to 6 & Descaler *)
IF bAlarm13_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000001; END_IF;
IF bAlarm14_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000010; END_IF;
IF bAlarm15_Active_HH THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00000100; END_IF;
IF bAlarm16_Active_LL THEN dwISA182_AlarmSummary_Word4 := dwISA182_AlarmSummary_Word4 OR 16#00001000; END_IF;
