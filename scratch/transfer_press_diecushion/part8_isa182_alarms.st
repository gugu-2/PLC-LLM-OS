(* ============================================================================================== *)
(* PHASE 7: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE         *)
(* 16 Comprehensive Industrial Process Alarms across Hydraulic, Mechanical & Cushion Domains    *)
(* ============================================================================================== *)

(* --- Alarm 01: Gross Stamping Tonnage [kN] --- *)
IF (r_EstimatedPressTotalTonnage >= r_Alarm01_Threshold_HH) THEN
    r_Alarm01_DebounceTimer_HH := r_Alarm01_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_HH >= 0.030) THEN
        b_Alarm01_Trip_HH := TRUE;
        b_Alarm01_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage < (r_Alarm01_Threshold_HH - r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_HH := 0.0;
    b_Alarm01_Trip_HH := FALSE;
END_IF;

IF (r_EstimatedPressTotalTonnage >= r_Alarm01_Threshold_H) AND (r_EstimatedPressTotalTonnage < r_Alarm01_Threshold_HH) THEN
    r_Alarm01_DebounceTimer_H := r_Alarm01_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_H >= 0.050) THEN
        b_Alarm01_Warn_H := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage < (r_Alarm01_Threshold_H - r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_H := 0.0;
    b_Alarm01_Warn_H := FALSE;
END_IF;

IF (r_EstimatedPressTotalTonnage <= r_Alarm01_Threshold_L) AND (r_EstimatedPressTotalTonnage > r_Alarm01_Threshold_LL) THEN
    r_Alarm01_DebounceTimer_L := r_Alarm01_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_L >= 0.050) THEN
        b_Alarm01_Warn_L := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage > (r_Alarm01_Threshold_L + r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_L := 0.0;
    b_Alarm01_Warn_L := FALSE;
END_IF;

IF (r_EstimatedPressTotalTonnage <= r_Alarm01_Threshold_LL) THEN
    r_Alarm01_DebounceTimer_LL := r_Alarm01_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm01_DebounceTimer_LL >= 0.030) THEN
        b_Alarm01_Trip_LL := TRUE;
        b_Alarm01_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedPressTotalTonnage > (r_Alarm01_Threshold_LL + r_Alarm01_HysteresisBand)) THEN
    r_Alarm01_DebounceTimer_LL := 0.0;
    b_Alarm01_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm01_Trip_HH) AND (NOT b_Alarm01_Trip_LL) THEN
    b_Alarm01_Latched := FALSE;
END_IF;

(* --- Alarm 02: Slide Corner Tonnage LF [kN] --- *)
IF (r_SlideCornerTonnage_LF >= r_Alarm02_Threshold_HH) THEN
    r_Alarm02_DebounceTimer_HH := r_Alarm02_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_HH >= 0.030) THEN
        b_Alarm02_Trip_HH := TRUE;
        b_Alarm02_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF < (r_Alarm02_Threshold_HH - r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_HH := 0.0;
    b_Alarm02_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LF >= r_Alarm02_Threshold_H) AND (r_SlideCornerTonnage_LF < r_Alarm02_Threshold_HH) THEN
    r_Alarm02_DebounceTimer_H := r_Alarm02_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_H >= 0.050) THEN
        b_Alarm02_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF < (r_Alarm02_Threshold_H - r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_H := 0.0;
    b_Alarm02_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LF <= r_Alarm02_Threshold_L) AND (r_SlideCornerTonnage_LF > r_Alarm02_Threshold_LL) THEN
    r_Alarm02_DebounceTimer_L := r_Alarm02_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_L >= 0.050) THEN
        b_Alarm02_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF > (r_Alarm02_Threshold_L + r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_L := 0.0;
    b_Alarm02_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LF <= r_Alarm02_Threshold_LL) THEN
    r_Alarm02_DebounceTimer_LL := r_Alarm02_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm02_DebounceTimer_LL >= 0.030) THEN
        b_Alarm02_Trip_LL := TRUE;
        b_Alarm02_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LF > (r_Alarm02_Threshold_LL + r_Alarm02_HysteresisBand)) THEN
    r_Alarm02_DebounceTimer_LL := 0.0;
    b_Alarm02_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm02_Trip_HH) AND (NOT b_Alarm02_Trip_LL) THEN
    b_Alarm02_Latched := FALSE;
END_IF;

(* --- Alarm 03: Slide Corner Tonnage RF [kN] --- *)
IF (r_SlideCornerTonnage_RF >= r_Alarm03_Threshold_HH) THEN
    r_Alarm03_DebounceTimer_HH := r_Alarm03_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_HH >= 0.030) THEN
        b_Alarm03_Trip_HH := TRUE;
        b_Alarm03_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF < (r_Alarm03_Threshold_HH - r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_HH := 0.0;
    b_Alarm03_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RF >= r_Alarm03_Threshold_H) AND (r_SlideCornerTonnage_RF < r_Alarm03_Threshold_HH) THEN
    r_Alarm03_DebounceTimer_H := r_Alarm03_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_H >= 0.050) THEN
        b_Alarm03_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF < (r_Alarm03_Threshold_H - r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_H := 0.0;
    b_Alarm03_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RF <= r_Alarm03_Threshold_L) AND (r_SlideCornerTonnage_RF > r_Alarm03_Threshold_LL) THEN
    r_Alarm03_DebounceTimer_L := r_Alarm03_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_L >= 0.050) THEN
        b_Alarm03_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF > (r_Alarm03_Threshold_L + r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_L := 0.0;
    b_Alarm03_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RF <= r_Alarm03_Threshold_LL) THEN
    r_Alarm03_DebounceTimer_LL := r_Alarm03_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm03_DebounceTimer_LL >= 0.030) THEN
        b_Alarm03_Trip_LL := TRUE;
        b_Alarm03_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RF > (r_Alarm03_Threshold_LL + r_Alarm03_HysteresisBand)) THEN
    r_Alarm03_DebounceTimer_LL := 0.0;
    b_Alarm03_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm03_Trip_HH) AND (NOT b_Alarm03_Trip_LL) THEN
    b_Alarm03_Latched := FALSE;
END_IF;

(* --- Alarm 04: Slide Corner Tonnage LR [kN] --- *)
IF (r_SlideCornerTonnage_LR >= r_Alarm04_Threshold_HH) THEN
    r_Alarm04_DebounceTimer_HH := r_Alarm04_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_HH >= 0.030) THEN
        b_Alarm04_Trip_HH := TRUE;
        b_Alarm04_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR < (r_Alarm04_Threshold_HH - r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_HH := 0.0;
    b_Alarm04_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LR >= r_Alarm04_Threshold_H) AND (r_SlideCornerTonnage_LR < r_Alarm04_Threshold_HH) THEN
    r_Alarm04_DebounceTimer_H := r_Alarm04_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_H >= 0.050) THEN
        b_Alarm04_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR < (r_Alarm04_Threshold_H - r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_H := 0.0;
    b_Alarm04_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LR <= r_Alarm04_Threshold_L) AND (r_SlideCornerTonnage_LR > r_Alarm04_Threshold_LL) THEN
    r_Alarm04_DebounceTimer_L := r_Alarm04_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_L >= 0.050) THEN
        b_Alarm04_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR > (r_Alarm04_Threshold_L + r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_L := 0.0;
    b_Alarm04_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_LR <= r_Alarm04_Threshold_LL) THEN
    r_Alarm04_DebounceTimer_LL := r_Alarm04_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm04_DebounceTimer_LL >= 0.030) THEN
        b_Alarm04_Trip_LL := TRUE;
        b_Alarm04_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_LR > (r_Alarm04_Threshold_LL + r_Alarm04_HysteresisBand)) THEN
    r_Alarm04_DebounceTimer_LL := 0.0;
    b_Alarm04_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm04_Trip_HH) AND (NOT b_Alarm04_Trip_LL) THEN
    b_Alarm04_Latched := FALSE;
END_IF;

(* --- Alarm 05: Slide Corner Tonnage RR [kN] --- *)
IF (r_SlideCornerTonnage_RR >= r_Alarm05_Threshold_HH) THEN
    r_Alarm05_DebounceTimer_HH := r_Alarm05_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_HH >= 0.030) THEN
        b_Alarm05_Trip_HH := TRUE;
        b_Alarm05_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR < (r_Alarm05_Threshold_HH - r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_HH := 0.0;
    b_Alarm05_Trip_HH := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RR >= r_Alarm05_Threshold_H) AND (r_SlideCornerTonnage_RR < r_Alarm05_Threshold_HH) THEN
    r_Alarm05_DebounceTimer_H := r_Alarm05_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_H >= 0.050) THEN
        b_Alarm05_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR < (r_Alarm05_Threshold_H - r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_H := 0.0;
    b_Alarm05_Warn_H := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RR <= r_Alarm05_Threshold_L) AND (r_SlideCornerTonnage_RR > r_Alarm05_Threshold_LL) THEN
    r_Alarm05_DebounceTimer_L := r_Alarm05_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_L >= 0.050) THEN
        b_Alarm05_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR > (r_Alarm05_Threshold_L + r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_L := 0.0;
    b_Alarm05_Warn_L := FALSE;
END_IF;

IF (r_SlideCornerTonnage_RR <= r_Alarm05_Threshold_LL) THEN
    r_Alarm05_DebounceTimer_LL := r_Alarm05_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm05_DebounceTimer_LL >= 0.030) THEN
        b_Alarm05_Trip_LL := TRUE;
        b_Alarm05_Latched := TRUE;
    END_IF;
ELSIF (r_SlideCornerTonnage_RR > (r_Alarm05_Threshold_LL + r_Alarm05_HysteresisBand)) THEN
    r_Alarm05_DebounceTimer_LL := 0.0;
    b_Alarm05_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm05_Trip_HH) AND (NOT b_Alarm05_Trip_LL) THEN
    b_Alarm05_Latched := FALSE;
END_IF;

(* --- Alarm 06: Reverse Shock Tonnage [kN] --- *)
IF (r_ReverseTonnageMeasured >= r_Alarm06_Threshold_HH) THEN
    r_Alarm06_DebounceTimer_HH := r_Alarm06_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_HH >= 0.030) THEN
        b_Alarm06_Trip_HH := TRUE;
        b_Alarm06_Latched := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured < (r_Alarm06_Threshold_HH - r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_HH := 0.0;
    b_Alarm06_Trip_HH := FALSE;
END_IF;

IF (r_ReverseTonnageMeasured >= r_Alarm06_Threshold_H) AND (r_ReverseTonnageMeasured < r_Alarm06_Threshold_HH) THEN
    r_Alarm06_DebounceTimer_H := r_Alarm06_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_H >= 0.050) THEN
        b_Alarm06_Warn_H := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured < (r_Alarm06_Threshold_H - r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_H := 0.0;
    b_Alarm06_Warn_H := FALSE;
END_IF;

IF (r_ReverseTonnageMeasured <= r_Alarm06_Threshold_L) AND (r_ReverseTonnageMeasured > r_Alarm06_Threshold_LL) THEN
    r_Alarm06_DebounceTimer_L := r_Alarm06_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_L >= 0.050) THEN
        b_Alarm06_Warn_L := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured > (r_Alarm06_Threshold_L + r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_L := 0.0;
    b_Alarm06_Warn_L := FALSE;
END_IF;

IF (r_ReverseTonnageMeasured <= r_Alarm06_Threshold_LL) THEN
    r_Alarm06_DebounceTimer_LL := r_Alarm06_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm06_DebounceTimer_LL >= 0.030) THEN
        b_Alarm06_Trip_LL := TRUE;
        b_Alarm06_Latched := TRUE;
    END_IF;
ELSIF (r_ReverseTonnageMeasured > (r_Alarm06_Threshold_LL + r_Alarm06_HysteresisBand)) THEN
    r_Alarm06_DebounceTimer_LL := 0.0;
    b_Alarm06_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm06_Trip_HH) AND (NOT b_Alarm06_Trip_LL) THEN
    b_Alarm06_Latched := FALSE;
END_IF;

(* --- Alarm 07: HPU Main Header Pressure [bar] --- *)
IF (r_HydraulicMainLinePressure >= r_Alarm07_Threshold_HH) THEN
    r_Alarm07_DebounceTimer_HH := r_Alarm07_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_HH >= 0.030) THEN
        b_Alarm07_Trip_HH := TRUE;
        b_Alarm07_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure < (r_Alarm07_Threshold_HH - r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_HH := 0.0;
    b_Alarm07_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicMainLinePressure >= r_Alarm07_Threshold_H) AND (r_HydraulicMainLinePressure < r_Alarm07_Threshold_HH) THEN
    r_Alarm07_DebounceTimer_H := r_Alarm07_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_H >= 0.050) THEN
        b_Alarm07_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure < (r_Alarm07_Threshold_H - r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_H := 0.0;
    b_Alarm07_Warn_H := FALSE;
END_IF;

IF (r_HydraulicMainLinePressure <= r_Alarm07_Threshold_L) AND (r_HydraulicMainLinePressure > r_Alarm07_Threshold_LL) THEN
    r_Alarm07_DebounceTimer_L := r_Alarm07_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_L >= 0.050) THEN
        b_Alarm07_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure > (r_Alarm07_Threshold_L + r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_L := 0.0;
    b_Alarm07_Warn_L := FALSE;
END_IF;

IF (r_HydraulicMainLinePressure <= r_Alarm07_Threshold_LL) THEN
    r_Alarm07_DebounceTimer_LL := r_Alarm07_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm07_DebounceTimer_LL >= 0.030) THEN
        b_Alarm07_Trip_LL := TRUE;
        b_Alarm07_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicMainLinePressure > (r_Alarm07_Threshold_LL + r_Alarm07_HysteresisBand)) THEN
    r_Alarm07_DebounceTimer_LL := 0.0;
    b_Alarm07_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm07_Trip_HH) AND (NOT b_Alarm07_Trip_LL) THEN
    b_Alarm07_Latched := FALSE;
END_IF;

(* --- Alarm 08: Return Line Backpressure [bar] --- *)
IF (r_HydraulicReturnLinePressure >= r_Alarm08_Threshold_HH) THEN
    r_Alarm08_DebounceTimer_HH := r_Alarm08_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_HH >= 0.030) THEN
        b_Alarm08_Trip_HH := TRUE;
        b_Alarm08_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure < (r_Alarm08_Threshold_HH - r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_HH := 0.0;
    b_Alarm08_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicReturnLinePressure >= r_Alarm08_Threshold_H) AND (r_HydraulicReturnLinePressure < r_Alarm08_Threshold_HH) THEN
    r_Alarm08_DebounceTimer_H := r_Alarm08_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_H >= 0.050) THEN
        b_Alarm08_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure < (r_Alarm08_Threshold_H - r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_H := 0.0;
    b_Alarm08_Warn_H := FALSE;
END_IF;

IF (r_HydraulicReturnLinePressure <= r_Alarm08_Threshold_L) AND (r_HydraulicReturnLinePressure > r_Alarm08_Threshold_LL) THEN
    r_Alarm08_DebounceTimer_L := r_Alarm08_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_L >= 0.050) THEN
        b_Alarm08_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure > (r_Alarm08_Threshold_L + r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_L := 0.0;
    b_Alarm08_Warn_L := FALSE;
END_IF;

IF (r_HydraulicReturnLinePressure <= r_Alarm08_Threshold_LL) THEN
    r_Alarm08_DebounceTimer_LL := r_Alarm08_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm08_DebounceTimer_LL >= 0.030) THEN
        b_Alarm08_Trip_LL := TRUE;
        b_Alarm08_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicReturnLinePressure > (r_Alarm08_Threshold_LL + r_Alarm08_HysteresisBand)) THEN
    r_Alarm08_DebounceTimer_LL := 0.0;
    b_Alarm08_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm08_Trip_HH) AND (NOT b_Alarm08_Trip_LL) THEN
    b_Alarm08_Latched := FALSE;
END_IF;

(* --- Alarm 09: Hydraulic Oil Temperature [deg C] --- *)
IF (r_HydraulicOilTemperature >= r_Alarm09_Threshold_HH) THEN
    r_Alarm09_DebounceTimer_HH := r_Alarm09_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_HH >= 0.030) THEN
        b_Alarm09_Trip_HH := TRUE;
        b_Alarm09_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature < (r_Alarm09_Threshold_HH - r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_HH := 0.0;
    b_Alarm09_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicOilTemperature >= r_Alarm09_Threshold_H) AND (r_HydraulicOilTemperature < r_Alarm09_Threshold_HH) THEN
    r_Alarm09_DebounceTimer_H := r_Alarm09_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_H >= 0.050) THEN
        b_Alarm09_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature < (r_Alarm09_Threshold_H - r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_H := 0.0;
    b_Alarm09_Warn_H := FALSE;
END_IF;

IF (r_HydraulicOilTemperature <= r_Alarm09_Threshold_L) AND (r_HydraulicOilTemperature > r_Alarm09_Threshold_LL) THEN
    r_Alarm09_DebounceTimer_L := r_Alarm09_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_L >= 0.050) THEN
        b_Alarm09_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature > (r_Alarm09_Threshold_L + r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_L := 0.0;
    b_Alarm09_Warn_L := FALSE;
END_IF;

IF (r_HydraulicOilTemperature <= r_Alarm09_Threshold_LL) THEN
    r_Alarm09_DebounceTimer_LL := r_Alarm09_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm09_DebounceTimer_LL >= 0.030) THEN
        b_Alarm09_Trip_LL := TRUE;
        b_Alarm09_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicOilTemperature > (r_Alarm09_Threshold_LL + r_Alarm09_HysteresisBand)) THEN
    r_Alarm09_DebounceTimer_LL := 0.0;
    b_Alarm09_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm09_Trip_HH) AND (NOT b_Alarm09_Trip_LL) THEN
    b_Alarm09_Latched := FALSE;
END_IF;

(* --- Alarm 10: Hydraulic Fluid Level [%] --- *)
IF (r_HydraulicFluidLevelPercent >= r_Alarm10_Threshold_HH) THEN
    r_Alarm10_DebounceTimer_HH := r_Alarm10_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_HH >= 0.030) THEN
        b_Alarm10_Trip_HH := TRUE;
        b_Alarm10_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent < (r_Alarm10_Threshold_HH - r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_HH := 0.0;
    b_Alarm10_Trip_HH := FALSE;
END_IF;

IF (r_HydraulicFluidLevelPercent >= r_Alarm10_Threshold_H) AND (r_HydraulicFluidLevelPercent < r_Alarm10_Threshold_HH) THEN
    r_Alarm10_DebounceTimer_H := r_Alarm10_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_H >= 0.050) THEN
        b_Alarm10_Warn_H := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent < (r_Alarm10_Threshold_H - r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_H := 0.0;
    b_Alarm10_Warn_H := FALSE;
END_IF;

IF (r_HydraulicFluidLevelPercent <= r_Alarm10_Threshold_L) AND (r_HydraulicFluidLevelPercent > r_Alarm10_Threshold_LL) THEN
    r_Alarm10_DebounceTimer_L := r_Alarm10_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_L >= 0.050) THEN
        b_Alarm10_Warn_L := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent > (r_Alarm10_Threshold_L + r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_L := 0.0;
    b_Alarm10_Warn_L := FALSE;
END_IF;

IF (r_HydraulicFluidLevelPercent <= r_Alarm10_Threshold_LL) THEN
    r_Alarm10_DebounceTimer_LL := r_Alarm10_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm10_DebounceTimer_LL >= 0.030) THEN
        b_Alarm10_Trip_LL := TRUE;
        b_Alarm10_Latched := TRUE;
    END_IF;
ELSIF (r_HydraulicFluidLevelPercent > (r_Alarm10_Threshold_LL + r_Alarm10_HysteresisBand)) THEN
    r_Alarm10_DebounceTimer_LL := 0.0;
    b_Alarm10_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm10_Trip_HH) AND (NOT b_Alarm10_Trip_LL) THEN
    b_Alarm10_Latched := FALSE;
END_IF;

(* --- Alarm 11: Nitrogen Accumulator Pressure [bar] --- *)
IF (r_NitrogenAccumulatorPrecharge >= r_Alarm11_Threshold_HH) THEN
    r_Alarm11_DebounceTimer_HH := r_Alarm11_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_HH >= 0.030) THEN
        b_Alarm11_Trip_HH := TRUE;
        b_Alarm11_Latched := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge < (r_Alarm11_Threshold_HH - r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_HH := 0.0;
    b_Alarm11_Trip_HH := FALSE;
END_IF;

IF (r_NitrogenAccumulatorPrecharge >= r_Alarm11_Threshold_H) AND (r_NitrogenAccumulatorPrecharge < r_Alarm11_Threshold_HH) THEN
    r_Alarm11_DebounceTimer_H := r_Alarm11_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_H >= 0.050) THEN
        b_Alarm11_Warn_H := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge < (r_Alarm11_Threshold_H - r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_H := 0.0;
    b_Alarm11_Warn_H := FALSE;
END_IF;

IF (r_NitrogenAccumulatorPrecharge <= r_Alarm11_Threshold_L) AND (r_NitrogenAccumulatorPrecharge > r_Alarm11_Threshold_LL) THEN
    r_Alarm11_DebounceTimer_L := r_Alarm11_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_L >= 0.050) THEN
        b_Alarm11_Warn_L := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge > (r_Alarm11_Threshold_L + r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_L := 0.0;
    b_Alarm11_Warn_L := FALSE;
END_IF;

IF (r_NitrogenAccumulatorPrecharge <= r_Alarm11_Threshold_LL) THEN
    r_Alarm11_DebounceTimer_LL := r_Alarm11_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm11_DebounceTimer_LL >= 0.030) THEN
        b_Alarm11_Trip_LL := TRUE;
        b_Alarm11_Latched := TRUE;
    END_IF;
ELSIF (r_NitrogenAccumulatorPrecharge > (r_Alarm11_Threshold_LL + r_Alarm11_HysteresisBand)) THEN
    r_Alarm11_DebounceTimer_LL := 0.0;
    b_Alarm11_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm11_Trip_HH) AND (NOT b_Alarm11_Trip_LL) THEN
    b_Alarm11_Latched := FALSE;
END_IF;

(* --- Alarm 12: Net Active Cushion Force [kN] --- *)
IF (r_EstimatedCushionTotalForce >= r_Alarm12_Threshold_HH) THEN
    r_Alarm12_DebounceTimer_HH := r_Alarm12_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_HH >= 0.030) THEN
        b_Alarm12_Trip_HH := TRUE;
        b_Alarm12_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce < (r_Alarm12_Threshold_HH - r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_HH := 0.0;
    b_Alarm12_Trip_HH := FALSE;
END_IF;

IF (r_EstimatedCushionTotalForce >= r_Alarm12_Threshold_H) AND (r_EstimatedCushionTotalForce < r_Alarm12_Threshold_HH) THEN
    r_Alarm12_DebounceTimer_H := r_Alarm12_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_H >= 0.050) THEN
        b_Alarm12_Warn_H := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce < (r_Alarm12_Threshold_H - r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_H := 0.0;
    b_Alarm12_Warn_H := FALSE;
END_IF;

IF (r_EstimatedCushionTotalForce <= r_Alarm12_Threshold_L) AND (r_EstimatedCushionTotalForce > r_Alarm12_Threshold_LL) THEN
    r_Alarm12_DebounceTimer_L := r_Alarm12_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_L >= 0.050) THEN
        b_Alarm12_Warn_L := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce > (r_Alarm12_Threshold_L + r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_L := 0.0;
    b_Alarm12_Warn_L := FALSE;
END_IF;

IF (r_EstimatedCushionTotalForce <= r_Alarm12_Threshold_LL) THEN
    r_Alarm12_DebounceTimer_LL := r_Alarm12_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm12_DebounceTimer_LL >= 0.030) THEN
        b_Alarm12_Trip_LL := TRUE;
        b_Alarm12_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedCushionTotalForce > (r_Alarm12_Threshold_LL + r_Alarm12_HysteresisBand)) THEN
    r_Alarm12_DebounceTimer_LL := 0.0;
    b_Alarm12_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm12_Trip_HH) AND (NOT b_Alarm12_Trip_LL) THEN
    b_Alarm12_Latched := FALSE;
END_IF;

(* --- Alarm 13: Cushion Manifold Pressure [bar] --- *)
IF (r_TMR_Triad2_VotedValue >= r_Alarm13_Threshold_HH) THEN
    r_Alarm13_DebounceTimer_HH := r_Alarm13_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_HH >= 0.030) THEN
        b_Alarm13_Trip_HH := TRUE;
        b_Alarm13_Latched := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue < (r_Alarm13_Threshold_HH - r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_HH := 0.0;
    b_Alarm13_Trip_HH := FALSE;
END_IF;

IF (r_TMR_Triad2_VotedValue >= r_Alarm13_Threshold_H) AND (r_TMR_Triad2_VotedValue < r_Alarm13_Threshold_HH) THEN
    r_Alarm13_DebounceTimer_H := r_Alarm13_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_H >= 0.050) THEN
        b_Alarm13_Warn_H := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue < (r_Alarm13_Threshold_H - r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_H := 0.0;
    b_Alarm13_Warn_H := FALSE;
END_IF;

IF (r_TMR_Triad2_VotedValue <= r_Alarm13_Threshold_L) AND (r_TMR_Triad2_VotedValue > r_Alarm13_Threshold_LL) THEN
    r_Alarm13_DebounceTimer_L := r_Alarm13_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_L >= 0.050) THEN
        b_Alarm13_Warn_L := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue > (r_Alarm13_Threshold_L + r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_L := 0.0;
    b_Alarm13_Warn_L := FALSE;
END_IF;

IF (r_TMR_Triad2_VotedValue <= r_Alarm13_Threshold_LL) THEN
    r_Alarm13_DebounceTimer_LL := r_Alarm13_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm13_DebounceTimer_LL >= 0.030) THEN
        b_Alarm13_Trip_LL := TRUE;
        b_Alarm13_Latched := TRUE;
    END_IF;
ELSIF (r_TMR_Triad2_VotedValue > (r_Alarm13_Threshold_LL + r_Alarm13_HysteresisBand)) THEN
    r_Alarm13_DebounceTimer_LL := 0.0;
    b_Alarm13_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm13_Trip_HH) AND (NOT b_Alarm13_Trip_LL) THEN
    b_Alarm13_Latched := FALSE;
END_IF;

(* --- Alarm 14: Slide Roll Tilt Angle [mm/m] --- *)
IF (r_SlideTiltAngle_Roll_X >= r_Alarm14_Threshold_HH) THEN
    r_Alarm14_DebounceTimer_HH := r_Alarm14_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_HH >= 0.030) THEN
        b_Alarm14_Trip_HH := TRUE;
        b_Alarm14_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X < (r_Alarm14_Threshold_HH - r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_HH := 0.0;
    b_Alarm14_Trip_HH := FALSE;
END_IF;

IF (r_SlideTiltAngle_Roll_X >= r_Alarm14_Threshold_H) AND (r_SlideTiltAngle_Roll_X < r_Alarm14_Threshold_HH) THEN
    r_Alarm14_DebounceTimer_H := r_Alarm14_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_H >= 0.050) THEN
        b_Alarm14_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X < (r_Alarm14_Threshold_H - r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_H := 0.0;
    b_Alarm14_Warn_H := FALSE;
END_IF;

IF (r_SlideTiltAngle_Roll_X <= r_Alarm14_Threshold_L) AND (r_SlideTiltAngle_Roll_X > r_Alarm14_Threshold_LL) THEN
    r_Alarm14_DebounceTimer_L := r_Alarm14_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_L >= 0.050) THEN
        b_Alarm14_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X > (r_Alarm14_Threshold_L + r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_L := 0.0;
    b_Alarm14_Warn_L := FALSE;
END_IF;

IF (r_SlideTiltAngle_Roll_X <= r_Alarm14_Threshold_LL) THEN
    r_Alarm14_DebounceTimer_LL := r_Alarm14_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm14_DebounceTimer_LL >= 0.030) THEN
        b_Alarm14_Trip_LL := TRUE;
        b_Alarm14_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Roll_X > (r_Alarm14_Threshold_LL + r_Alarm14_HysteresisBand)) THEN
    r_Alarm14_DebounceTimer_LL := 0.0;
    b_Alarm14_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm14_Trip_HH) AND (NOT b_Alarm14_Trip_LL) THEN
    b_Alarm14_Latched := FALSE;
END_IF;

(* --- Alarm 15: Slide Pitch Tilt Angle [mm/m] --- *)
IF (r_SlideTiltAngle_Pitch_Y >= r_Alarm15_Threshold_HH) THEN
    r_Alarm15_DebounceTimer_HH := r_Alarm15_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_HH >= 0.030) THEN
        b_Alarm15_Trip_HH := TRUE;
        b_Alarm15_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y < (r_Alarm15_Threshold_HH - r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_HH := 0.0;
    b_Alarm15_Trip_HH := FALSE;
END_IF;

IF (r_SlideTiltAngle_Pitch_Y >= r_Alarm15_Threshold_H) AND (r_SlideTiltAngle_Pitch_Y < r_Alarm15_Threshold_HH) THEN
    r_Alarm15_DebounceTimer_H := r_Alarm15_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_H >= 0.050) THEN
        b_Alarm15_Warn_H := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y < (r_Alarm15_Threshold_H - r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_H := 0.0;
    b_Alarm15_Warn_H := FALSE;
END_IF;

IF (r_SlideTiltAngle_Pitch_Y <= r_Alarm15_Threshold_L) AND (r_SlideTiltAngle_Pitch_Y > r_Alarm15_Threshold_LL) THEN
    r_Alarm15_DebounceTimer_L := r_Alarm15_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_L >= 0.050) THEN
        b_Alarm15_Warn_L := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y > (r_Alarm15_Threshold_L + r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_L := 0.0;
    b_Alarm15_Warn_L := FALSE;
END_IF;

IF (r_SlideTiltAngle_Pitch_Y <= r_Alarm15_Threshold_LL) THEN
    r_Alarm15_DebounceTimer_LL := r_Alarm15_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm15_DebounceTimer_LL >= 0.030) THEN
        b_Alarm15_Trip_LL := TRUE;
        b_Alarm15_Latched := TRUE;
    END_IF;
ELSIF (r_SlideTiltAngle_Pitch_Y > (r_Alarm15_Threshold_LL + r_Alarm15_HysteresisBand)) THEN
    r_Alarm15_DebounceTimer_LL := 0.0;
    b_Alarm15_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm15_Trip_HH) AND (NOT b_Alarm15_Trip_LL) THEN
    b_Alarm15_Latched := FALSE;
END_IF;

(* --- Alarm 16: Slide Parallelism Angle [arcsec] --- *)
IF (r_EstimatedSlideParallelismAngle >= r_Alarm16_Threshold_HH) THEN
    r_Alarm16_DebounceTimer_HH := r_Alarm16_DebounceTimer_HH + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_HH >= 0.030) THEN
        b_Alarm16_Trip_HH := TRUE;
        b_Alarm16_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle < (r_Alarm16_Threshold_HH - r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_HH := 0.0;
    b_Alarm16_Trip_HH := FALSE;
END_IF;

IF (r_EstimatedSlideParallelismAngle >= r_Alarm16_Threshold_H) AND (r_EstimatedSlideParallelismAngle < r_Alarm16_Threshold_HH) THEN
    r_Alarm16_DebounceTimer_H := r_Alarm16_DebounceTimer_H + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_H >= 0.050) THEN
        b_Alarm16_Warn_H := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle < (r_Alarm16_Threshold_H - r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_H := 0.0;
    b_Alarm16_Warn_H := FALSE;
END_IF;

IF (r_EstimatedSlideParallelismAngle <= r_Alarm16_Threshold_L) AND (r_EstimatedSlideParallelismAngle > r_Alarm16_Threshold_LL) THEN
    r_Alarm16_DebounceTimer_L := r_Alarm16_DebounceTimer_L + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_L >= 0.050) THEN
        b_Alarm16_Warn_L := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle > (r_Alarm16_Threshold_L + r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_L := 0.0;
    b_Alarm16_Warn_L := FALSE;
END_IF;

IF (r_EstimatedSlideParallelismAngle <= r_Alarm16_Threshold_LL) THEN
    r_Alarm16_DebounceTimer_LL := r_Alarm16_DebounceTimer_LL + r_TaskScanTime_DeltaT;
    IF (r_Alarm16_DebounceTimer_LL >= 0.030) THEN
        b_Alarm16_Trip_LL := TRUE;
        b_Alarm16_Latched := TRUE;
    END_IF;
ELSIF (r_EstimatedSlideParallelismAngle > (r_Alarm16_Threshold_LL + r_Alarm16_HysteresisBand)) THEN
    r_Alarm16_DebounceTimer_LL := 0.0;
    b_Alarm16_Trip_LL := FALSE;
END_IF;

IF b_ResetAlarmsCommand AND (NOT b_Alarm16_Trip_HH) AND (NOT b_Alarm16_Trip_LL) THEN
    b_Alarm16_Latched := FALSE;
END_IF;

(* --- Alarm Priority Escalation to Emergency Shutdown --- *)
IF (b_Alarm01_Trip_HH OR b_Alarm02_Trip_HH OR b_Alarm03_Trip_HH OR b_Alarm04_Trip_HH OR b_Alarm05_Trip_HH OR b_Alarm06_Trip_HH OR b_Alarm07_Trip_HH OR b_Alarm11_Trip_HH OR b_Alarm13_Trip_HH) THEN
    b_EmergencyAbortActive := TRUE;
END_IF;

(* --- Bit-Packed Alarm Words Construction --- *)
dw_ISA182_ActiveAlarmWord1 := 16#00000000;
IF b_Alarm01_Trip_HH OR b_Alarm01_Warn_H OR b_Alarm01_Warn_L OR b_Alarm01_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 0);
END_IF;
IF b_Alarm02_Trip_HH OR b_Alarm02_Warn_H OR b_Alarm02_Warn_L OR b_Alarm02_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 1);
END_IF;
IF b_Alarm03_Trip_HH OR b_Alarm03_Warn_H OR b_Alarm03_Warn_L OR b_Alarm03_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 2);
END_IF;
IF b_Alarm04_Trip_HH OR b_Alarm04_Warn_H OR b_Alarm04_Warn_L OR b_Alarm04_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 3);
END_IF;
IF b_Alarm05_Trip_HH OR b_Alarm05_Warn_H OR b_Alarm05_Warn_L OR b_Alarm05_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 4);
END_IF;
IF b_Alarm06_Trip_HH OR b_Alarm06_Warn_H OR b_Alarm06_Warn_L OR b_Alarm06_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 5);
END_IF;
IF b_Alarm07_Trip_HH OR b_Alarm07_Warn_H OR b_Alarm07_Warn_L OR b_Alarm07_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 6);
END_IF;
IF b_Alarm08_Trip_HH OR b_Alarm08_Warn_H OR b_Alarm08_Warn_L OR b_Alarm08_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 7);
END_IF;
IF b_Alarm09_Trip_HH OR b_Alarm09_Warn_H OR b_Alarm09_Warn_L OR b_Alarm09_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 8);
END_IF;
IF b_Alarm10_Trip_HH OR b_Alarm10_Warn_H OR b_Alarm10_Warn_L OR b_Alarm10_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 9);
END_IF;
IF b_Alarm11_Trip_HH OR b_Alarm11_Warn_H OR b_Alarm11_Warn_L OR b_Alarm11_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 10);
END_IF;
IF b_Alarm12_Trip_HH OR b_Alarm12_Warn_H OR b_Alarm12_Warn_L OR b_Alarm12_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 11);
END_IF;
IF b_Alarm13_Trip_HH OR b_Alarm13_Warn_H OR b_Alarm13_Warn_L OR b_Alarm13_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 12);
END_IF;
IF b_Alarm14_Trip_HH OR b_Alarm14_Warn_H OR b_Alarm14_Warn_L OR b_Alarm14_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 13);
END_IF;
IF b_Alarm15_Trip_HH OR b_Alarm15_Warn_H OR b_Alarm15_Warn_L OR b_Alarm15_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 14);
END_IF;
IF b_Alarm16_Trip_HH OR b_Alarm16_Warn_H OR b_Alarm16_Warn_L OR b_Alarm16_Trip_LL THEN
    dw_ISA182_ActiveAlarmWord1 := dw_ISA182_ActiveAlarmWord1 OR SHL(DWORD#1, 15);
END_IF;

dw_ISA182_ActiveAlarmWord2 := 16#00000000;
IF (b_TonnageEnvelopeExceeded) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000001; END_IF;
IF (b_FastReliefLatched) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000002; END_IF;
IF (b_TransferInterferenceViolationRisk) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000004; END_IF;
IF (b_TransferEmergencyAbortLatched) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000008; END_IF;
IF (b_EmergencyAbortActive) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000010; END_IF;
IF (b_RamDropDetectionFault) THEN dw_ISA182_ActiveAlarmWord2 := dw_ISA182_ActiveAlarmWord2 OR 16#00000020; END_IF;

