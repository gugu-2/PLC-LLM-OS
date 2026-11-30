# -*- coding: utf-8 -*-
"""
lyo_phase5_6.py — Phase 5 (End-Point Metrology & Pressure Rise Test),
Phase 6 (ISA-18.2 Multi-Tier Alarms & Bit-Packed Words) and Footer
for FB_Pharma_Lyophilization_SublimationChamberVacuum
"""

def get_phase5_6():
    return """
(* ================================================================================================================== *)
(* PHASE 5: SUBLIMATION END-POINT METROLOGY & AUTOMATED PRESSURE RISE TEST (PRT/MTM)                                   *)
(* ================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 5A: DYNAMIC PIRANI VS. CAPACITANCE MANOMETER RATIO METROLOGY                                             *)
(* During active sublimation: Water vapor environment gives R_pir_cap ~ 1.60                                          *)
(* At sublimation completion: Pure N2 micro-bleed gas gives R_pir_cap -> 1.00..1.05                                   *)
(* ------------------------------------------------------------------------------------------------------------------ *)

IF rFiltered_Baratron_ubar > 0.05 THEN
    rRatio_Pirani_to_Baratron := rFiltered_Pirani_ubar / rFiltered_Baratron_ubar;
ELSE
    rRatio_Pirani_to_Baratron := 1.0;
END_IF;

(* Filter Ratio Derivative d/dt(R_pir_cap) *)
rRatio_Derivative_dt := (rRatio_Pirani_to_Baratron - rRatio_Previous_Sample) / MAX(0.001, rScanTime_s);
rRatio_Previous_Sample := rRatio_Pirani_to_Baratron;

(* Track Convergence Dwell Timers *)
IF (rRatio_Pirani_to_Baratron <= 1.05) AND ((nPackML_State = 8) OR (nPackML_State = 9)) THEN
    rTimer_Ratio_Below_Threshold := rTimer_Ratio_Below_Threshold + rScanTime_s;
ELSE
    rTimer_Ratio_Below_Threshold := MAX(0.0, rTimer_Ratio_Below_Threshold - (rScanTime_s * 0.2));
END_IF;

IF (ABS(rFiltered_ProdTemp_degC - rFiltered_ShelfTemp_degC) <= 1.50) AND ((nPackML_State = 8) OR (nPackML_State = 9)) THEN
    rTimer_ProdTemp_Approach_Shelf := rTimer_ProdTemp_Approach_Shelf + rScanTime_s;
ELSE
    rTimer_ProdTemp_Approach_Shelf := MAX(0.0, rTimer_ProdTemp_Approach_Shelf - (rScanTime_s * 0.2));
END_IF;

(* Latch Sublimation Completion Flag when Criteria Persist > 1800 s (30 min) *)
IF (rTimer_Ratio_Below_Threshold >= 1800.0) AND (rTimer_ProdTemp_Approach_Shelf >= 1800.0) THEN
    bPirani_Convergence_Latched := TRUE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 5B: AUTOMATED PRESSURE RISE TEST (PRT) / MANOMETRIC TEMPERATURE MEASUREMENT (MTM)                        *)
(* Measures initial slope of chamber vacuum recovery upon brief isolation to determine ice front temperature T_ice    *)
(* ------------------------------------------------------------------------------------------------------------------ *)

IF bPressure_Rise_Test_Enable AND (nPackML_State = 8) THEN
    CASE nPRT_State OF
        0: (* PRT Standby / Interval Timing *)
            bPRT_Active := FALSE;
            rTimer_PRT_Isolation := 0.0;
            (* Trigger PRT every 3600 seconds (1 hour) of primary drying *)
            IF (rState_Timer_s > 3600.0) AND (rState_Timer_s < 3602.0) THEN
                nPRT_State := 1;
                bPRT_Active := TRUE;
            END_IF;

        1: (* Close Chamber Isolation Butterfly Valve *)
            bCommand_Chamber_IsolationValve := FALSE;
            rTimer_PRT_Isolation := rTimer_PRT_Isolation + rScanTime_s;
            IF rTimer_PRT_Isolation >= 1.0 THEN (* 1 second seat delay *)
                rPressure_PRT_Start_ubar := rFiltered_Baratron_ubar;
                nPRT_State := 2;
                rTimer_PRT_Isolation := 0.0;
            END_IF;

        2: (* Measure 30-Second Vacuum Rise *)
            bCommand_Chamber_IsolationValve := FALSE;
            rTimer_PRT_Isolation := rTimer_PRT_Isolation + rScanTime_s;
            IF rTimer_PRT_Isolation >= 30.0 THEN
                rPressure_PRT_End_ubar := rFiltered_Baratron_ubar;
                rRiseRate_PRT_ubar_s := (rPressure_PRT_End_ubar - rPressure_PRT_Start_ubar) / 30.0;

                (* Invert Clausius-Clapeyron to derive ice interface temperature T_ice,PRT *)
                IF rPressure_PRT_End_ubar > 10.0 THEN
                    rCalculated_PRT_Ice_Temp_degC := (272.62 * LN(rPressure_PRT_End_ubar / 6111.5)) / (22.464 - LN(rPressure_PRT_End_ubar / 6111.5));
                END_IF;

                nPRT_State := 3;
                rTimer_PRT_Isolation := 0.0;
            END_IF;

        3: (* Re-open Isolation Butterfly Valve and Resume MPC Normal Control *)
            bCommand_Chamber_IsolationValve := TRUE;
            bPRT_Active := FALSE;
            nPRT_State := 0;
    END_CASE;
ELSE
    bPRT_Active := FALSE;
    nPRT_State := 0;
END_IF;

(* ================================================================================================================== *)
(* PHASE 6: ISA-18.2 MULTI-TIER ALARMS WITH DEADBAND HYSTERESIS & 32-BIT BIT-PACKED WORDS                               *)
(* ================================================================================================================== *)

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 1: CHAMBER VACUUM PRESSURE ISA-18.2 MULTI-TIER ALARMS (Deadband = 5.0 ubar)                                  *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* High-High Trip (250.0 ubar) *)
IF (nPackML_State = 8) OR (nPackML_State = 9) THEN
    IF rFiltered_Baratron_ubar >= 250.0 THEN
        bAlarm_Pressure_HH_Trip := TRUE;
    ELSIF rFiltered_Baratron_ubar <= (250.0 - 5.0) THEN
        bAlarm_Pressure_HH_Trip := FALSE;
    END_IF;

    (* High Warning (180.0 ubar) *)
    IF rFiltered_Baratron_ubar >= 180.0 THEN
        bAlarm_Pressure_H_Warn := TRUE;
    ELSIF rFiltered_Baratron_ubar <= (180.0 - 5.0) THEN
        bAlarm_Pressure_H_Warn := FALSE;
    END_IF;

    (* Low Warning (40.0 ubar) *)
    IF rFiltered_Baratron_ubar <= 40.0 THEN
        bAlarm_Pressure_L_Warn := TRUE;
    ELSIF rFiltered_Baratron_ubar >= (40.0 + 5.0) THEN
        bAlarm_Pressure_L_Warn := FALSE;
    END_IF;

    (* Low-Low Trip (15.0 ubar) *)
    IF rFiltered_Baratron_ubar <= 15.0 THEN
        bAlarm_Pressure_LL_Trip := TRUE;
    ELSIF rFiltered_Baratron_ubar >= (15.0 + 5.0) THEN
        bAlarm_Pressure_LL_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_Pressure_HH_Trip := FALSE;
    bAlarm_Pressure_H_Warn  := FALSE;
    bAlarm_Pressure_L_Warn  := FALSE;
    bAlarm_Pressure_LL_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 2: PRODUCT CAKE COLLAPSE CRITICAL RISK ISA-18.2 ALARMS (Deadband = 0.50 deg C)                              *)
(* Critical Collapse Threshold = -28.0 C; Operational Safety Margin = 2.5 C (-30.5 C limit)                           *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF (nPackML_State = 8) OR (nPackML_State = 9) THEN
    (* Critical Collapse High-High Trip (-28.0 deg C) — Causes Immediate Cake Melting & Batch Rejection *)
    IF rFiltered_ProdTemp_degC >= -28.0 THEN
        bAlarm_Collapse_HH_Trip := TRUE;
        bCritical_Collapse_Risk_Active := TRUE;
    ELSIF rFiltered_ProdTemp_degC <= (-28.0 - 0.50) THEN
        bAlarm_Collapse_HH_Trip := FALSE;
        bCritical_Collapse_Risk_Active := FALSE;
    END_IF;

    (* Collapse Margin High Warning (-30.5 deg C) *)
    IF rFiltered_ProdTemp_degC >= -30.5 THEN
        bAlarm_Collapse_H_Warn := TRUE;
    ELSIF rFiltered_ProdTemp_degC <= (-30.5 - 0.50) THEN
        bAlarm_Collapse_H_Warn := FALSE;
    END_IF;

    (* Low Warning (-48.0 deg C) *)
    IF rFiltered_ProdTemp_degC <= -48.0 THEN
        bAlarm_Collapse_L_Warn := TRUE;
    ELSIF rFiltered_ProdTemp_degC >= (-48.0 + 0.50) THEN
        bAlarm_Collapse_L_Warn := FALSE;
    END_IF;

    (* Low-Low Trip (-55.0 deg C) *)
    IF rFiltered_ProdTemp_degC <= -55.0 THEN
        bAlarm_Collapse_LL_Trip := TRUE;
    ELSIF rFiltered_ProdTemp_degC >= (-55.0 + 0.50) THEN
        bAlarm_Collapse_LL_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_Collapse_HH_Trip := FALSE;
    bAlarm_Collapse_H_Warn  := FALSE;
    bAlarm_Collapse_L_Warn  := FALSE;
    bAlarm_Collapse_LL_Trip := FALSE;
    bCritical_Collapse_Risk_Active := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 3: SHELF SILICONE THERMAL OIL INLET TEMPERATURE ISA-18.2 ALARMS (Deadband = 1.0 deg C)                       *)
(* ------------------------------------------------------------------------------------------------------------------ *)
(* High-High Trip (+55.0 deg C) *)
IF rFiltered_ShelfTemp_degC >= 55.0 THEN
    bAlarm_ShelfTemp_HH_Trip := TRUE;
ELSIF rFiltered_ShelfTemp_degC <= (55.0 - 1.0) THEN
    bAlarm_ShelfTemp_HH_Trip := FALSE;
END_IF;

(* High Warning (+40.0 deg C) *)
IF rFiltered_ShelfTemp_degC >= 40.0 THEN
    bAlarm_ShelfTemp_H_Warn := TRUE;
ELSIF rFiltered_ShelfTemp_degC <= (40.0 - 1.0) THEN
    bAlarm_ShelfTemp_H_Warn := FALSE;
END_IF;

(* Low Warning (-50.0 deg C) *)
IF rFiltered_ShelfTemp_degC <= -50.0 THEN
    bAlarm_ShelfTemp_L_Warn := TRUE;
ELSIF rFiltered_ShelfTemp_degC >= (-50.0 + 1.0) THEN
    bAlarm_ShelfTemp_L_Warn := FALSE;
END_IF;

(* Low-Low Trip (-58.0 deg C) *)
IF rFiltered_ShelfTemp_degC <= -58.0 THEN
    bAlarm_ShelfTemp_LL_Trip := TRUE;
ELSIF rFiltered_ShelfTemp_degC >= (-58.0 + 1.0) THEN
    bAlarm_ShelfTemp_LL_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 4: ICE CONDENSER REFRIGERATION COIL TEMPERATURE ISA-18.2 ALARMS (Deadband = 1.5 deg C)                       *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF (nPackML_State >= 7) AND (nPackML_State <= 10) THEN
    (* High-High Trip (-55.0 deg C) — Loss of vapor condensation capacity *)
    IF rFiltered_CondTemp_degC >= -55.0 THEN
        bAlarm_CondTemp_HH_Trip := TRUE;
    ELSIF rFiltered_CondTemp_degC <= (-55.0 - 1.5) THEN
        bAlarm_CondTemp_HH_Trip := FALSE;
    END_IF;

    (* High Warning (-65.0 deg C) *)
    IF rFiltered_CondTemp_degC >= -65.0 THEN
        bAlarm_CondTemp_H_Warn := TRUE;
    ELSIF rFiltered_CondTemp_degC <= (-65.0 - 1.5) THEN
        bAlarm_CondTemp_H_Warn := FALSE;
    END_IF;

    (* Low Warning (-90.0 deg C) *)
    IF rFiltered_CondTemp_degC <= -90.0 THEN
        bAlarm_CondTemp_L_Warn := TRUE;
    ELSIF rFiltered_CondTemp_degC >= (-90.0 + 1.5) THEN
        bAlarm_CondTemp_L_Warn := FALSE;
    END_IF;

    (* Low-Low Trip (-98.0 deg C) *)
    IF rFiltered_CondTemp_degC <= -98.0 THEN
        bAlarm_CondTemp_LL_Trip := TRUE;
    ELSIF rFiltered_CondTemp_degC >= (-98.0 + 1.5) THEN
        bAlarm_CondTemp_LL_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_CondTemp_HH_Trip := FALSE;
    bAlarm_CondTemp_H_Warn  := FALSE;
    bAlarm_CondTemp_L_Warn  := FALSE;
    bAlarm_CondTemp_LL_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 5: SILICONE THERMAL OIL CIRCULATION PUMP DIFFERENTIAL PRESSURE (Deadband = 0.10 bar)                         *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF bCommand_Shelf_Oil_Pump_Run THEN
    (* High-High Trip (4.5 bar) — Filter clogging *)
    IF rShelf_Oil_DeltaPressure_bar >= 4.50 THEN
        bAlarm_OilDP_HH_Trip := TRUE;
    ELSIF rShelf_Oil_DeltaPressure_bar <= (4.50 - 0.10) THEN
        bAlarm_OilDP_HH_Trip := FALSE;
    END_IF;

    (* High Warning (3.8 bar) *)
    IF rShelf_Oil_DeltaPressure_bar >= 3.80 THEN
        bAlarm_OilDP_H_Warn := TRUE;
    ELSIF rShelf_Oil_DeltaPressure_bar <= (3.80 - 0.10) THEN
        bAlarm_OilDP_H_Warn := FALSE;
    END_IF;

    (* Low Warning (1.2 bar) *)
    IF rShelf_Oil_DeltaPressure_bar <= 1.20 THEN
        bAlarm_OilDP_L_Warn := TRUE;
    ELSIF rShelf_Oil_DeltaPressure_bar >= (1.20 + 0.10) THEN
        bAlarm_OilDP_L_Warn := FALSE;
    END_IF;

    (* Low-Low Trip (0.80 bar) — Pump Cavitation *)
    IF rShelf_Oil_DeltaPressure_bar <= 0.80 THEN
        bAlarm_OilDP_LL_Trip := TRUE;
    ELSIF rShelf_Oil_DeltaPressure_bar >= (0.80 + 0.10) THEN
        bAlarm_OilDP_LL_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_OilDP_HH_Trip := FALSE;
    bAlarm_OilDP_H_Warn  := FALSE;
    bAlarm_OilDP_L_Warn  := FALSE;
    bAlarm_OilDP_LL_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 6: HYDRAULIC STOPPERING RAM PRESSURE ISA-18.2 ALARMS (Deadband = 2.0 bar)                                    *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF (nPackML_State = 11) AND (nPackML_SubState = 1) THEN
    (* High-High Trip (110.0 bar) — Vial crushing hazard *)
    IF rHydraulic_Stoppering_Press_bar >= 110.0 THEN
        bAlarm_Hydraulic_HH_Trip := TRUE;
    ELSIF rHydraulic_Stoppering_Press_bar <= (110.0 - 2.0) THEN
        bAlarm_Hydraulic_HH_Trip := FALSE;
    END_IF;

    (* High Warning (95.0 bar) *)
    IF rHydraulic_Stoppering_Press_bar >= 95.0 THEN
        bAlarm_Hydraulic_H_Warn := TRUE;
    ELSIF rHydraulic_Stoppering_Press_bar <= (95.0 - 2.0) THEN
        bAlarm_Hydraulic_H_Warn := FALSE;
    END_IF;

    (* Low Warning (65.0 bar) — Incomplete stopper seating *)
    IF rHydraulic_Stoppering_Press_bar <= 65.0 THEN
        bAlarm_Hydraulic_L_Warn := TRUE;
    ELSIF rHydraulic_Stoppering_Press_bar >= (65.0 + 2.0) THEN
        bAlarm_Hydraulic_L_Warn := FALSE;
    END_IF;

    (* Low-Low Trip (50.0 bar) *)
    IF rHydraulic_Stoppering_Press_bar <= 50.0 THEN
        bAlarm_Hydraulic_LL_Trip := TRUE;
    ELSIF rHydraulic_Stoppering_Press_bar >= (50.0 + 2.0) THEN
        bAlarm_Hydraulic_LL_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_Hydraulic_HH_Trip := FALSE;
    bAlarm_Hydraulic_H_Warn  := FALSE;
    bAlarm_Hydraulic_L_Warn  := FALSE;
    bAlarm_Hydraulic_LL_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 7: STERILE 0.22 um PTFE VENT FILTER DIFFERENTIAL PRESSURE (Deadband = 20.0 mbar)                             *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF rVent_Filter_DeltaPressure_mbar >= 600.0 THEN
    bAlarm_VentFilterDP_HH_Trip := TRUE;
ELSIF rVent_Filter_DeltaPressure_mbar <= (600.0 - 20.0) THEN
    bAlarm_VentFilterDP_HH_Trip := FALSE;
END_IF;

IF rVent_Filter_DeltaPressure_mbar >= 450.0 THEN
    bAlarm_VentFilterDP_H_Warn := TRUE;
ELSIF rVent_Filter_DeltaPressure_mbar <= (450.0 - 20.0) THEN
    bAlarm_VentFilterDP_H_Warn := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 8: SIP STERILIZATION TEMPERATURE AT BOTTOM DRAIN (Deadband = 0.30 deg C)                                     *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF (nPackML_State = 2) AND (nPackML_SubState = 1) THEN
    IF rClean_Steam_Drain_Temp_degC <= 120.0 THEN
        bAlarm_SIP_Temp_LL_Trip := TRUE;
    ELSIF rClean_Steam_Drain_Temp_degC >= (120.0 + 0.30) THEN
        bAlarm_SIP_Temp_LL_Trip := FALSE;
    END_IF;

    IF rClean_Steam_Drain_Temp_degC <= 121.1 THEN
        bAlarm_SIP_Temp_L_Warn := TRUE;
    ELSIF rClean_Steam_Drain_Temp_degC >= (121.1 + 0.30) THEN
        bAlarm_SIP_Temp_L_Warn := FALSE;
    END_IF;

    IF rClean_Steam_Drain_Temp_degC >= 125.0 THEN
        bAlarm_SIP_Temp_HH_Trip := TRUE;
    ELSIF rClean_Steam_Drain_Temp_degC <= (125.0 - 0.30) THEN
        bAlarm_SIP_Temp_HH_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_SIP_Temp_LL_Trip := FALSE;
    bAlarm_SIP_Temp_L_Warn  := FALSE;
    bAlarm_SIP_Temp_HH_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 9: STERILE NITROGEN SUPPLY HEADER PRESSURE (Deadband = 0.20 bar)                                             *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF rNitrogen_Header_Pressure_bar <= 2.20 THEN
    bAlarm_N2_Header_LL_Trip := TRUE;
ELSIF rNitrogen_Header_Pressure_bar >= (2.20 + 0.20) THEN
    bAlarm_N2_Header_LL_Trip := FALSE;
END_IF;

IF rNitrogen_Header_Pressure_bar <= 3.00 THEN
    bAlarm_N2_Header_L_Warn := TRUE;
ELSIF rNitrogen_Header_Pressure_bar >= (3.00 + 0.20) THEN
    bAlarm_N2_Header_L_Warn := FALSE;
END_IF;

IF rNitrogen_Header_Pressure_bar >= 7.50 THEN
    bAlarm_N2_Header_HH_Trip := TRUE;
ELSIF rNitrogen_Header_Pressure_bar <= (7.50 - 0.20) THEN
    bAlarm_N2_Header_HH_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 10: HARDWARE EMERGENCY STOP & INFLATABLE DOOR GASKET SEAL INTEGRITY                                          *)
(* ------------------------------------------------------------------------------------------------------------------ *)
IF NOT bEmergency_Stop_OK THEN
    bAlarm_EStop_Active_Trip := TRUE;
ELSE
    bAlarm_EStop_Active_Trip := FALSE;
END_IF;

IF (nPackML_State >= 7) AND (nPackML_State <= 11) THEN
    IF NOT bDoor_Seal_Inflatable_Press_OK THEN
        bAlarm_DoorSeal_Loss_Trip := TRUE;
    ELSE
        bAlarm_DoorSeal_Loss_Trip := FALSE;
    END_IF;
ELSE
    bAlarm_DoorSeal_Loss_Trip := FALSE;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* ALARM 11: 2oo3 SENSOR DISCREPANCY LATCHES                                                                          *)
(* ------------------------------------------------------------------------------------------------------------------ *)
bAlarm_TMR_Baratron_Fault  := (nDegradationState_Baratron <= 1);
bAlarm_TMR_Pirani_Fault    := (nDegradationState_Pirani <= 1);
bAlarm_TMR_ProdTemp_Fault  := (nDegradationState_ProdTemp <= 1);
bAlarm_TMR_ShelfTemp_Fault := (nDegradationState_ShelfTemp <= 1);
bAlarm_TMR_CondTemp_Fault  := (nDegradationState_CondTemp <= 1);

(* Composite Critical Trip Condition Evaluation *)
bMaster_Critical_Trip_Active := bAlarm_Pressure_HH_Trip OR
                                bAlarm_Collapse_HH_Trip OR
                                bAlarm_ShelfTemp_HH_Trip OR
                                bAlarm_ShelfTemp_LL_Trip OR
                                bAlarm_CondTemp_HH_Trip OR
                                bAlarm_OilDP_LL_Trip OR
                                bAlarm_LeakRate_HH_Trip OR
                                bAlarm_Hydraulic_HH_Trip OR
                                bAlarm_SIP_Temp_LL_Trip OR
                                bAlarm_N2_Header_LL_Trip OR
                                bAlarm_EStop_Active_Trip OR
                                bAlarm_DoorSeal_Loss_Trip OR
                                (nDegradationState_Baratron = 0) OR
                                (nDegradationState_ProdTemp = 0);

(* Alarm Reset Logic *)
IF bReset_All_Alarms THEN
    bDiscrepancy_Baratron_Latched  := FALSE;
    bDiscrepancy_Pirani_Latched    := FALSE;
    bDiscrepancy_ProdTemp_Latched  := FALSE;
    bDiscrepancy_ShelfTemp_Latched := FALSE;
    bDiscrepancy_CondTemp_Latched  := FALSE;
    rTimer_Discrep_Baratron_12     := 0.0;
    rTimer_Discrep_Baratron_23     := 0.0;
    rTimer_Discrep_Baratron_31     := 0.0;
    rTimer_Discrep_Pirani_12       := 0.0;
    rTimer_Discrep_Pirani_23       := 0.0;
    rTimer_Discrep_Pirani_31       := 0.0;
    rTimer_Discrep_ProdTemp_12     := 0.0;
    rTimer_Discrep_ProdTemp_23     := 0.0;
    rTimer_Discrep_ProdTemp_31     := 0.0;
    rTimer_Discrep_ShelfTemp_12    := 0.0;
    rTimer_Discrep_ShelfTemp_23    := 0.0;
    rTimer_Discrep_ShelfTemp_31    := 0.0;
    rTimer_Discrep_CondTemp_12     := 0.0;
    rTimer_Discrep_CondTemp_23     := 0.0;
    rTimer_Discrep_CondTemp_31     := 0.0;
END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 6B: 32-BIT BIT-PACKED STATUS & ALARM WORDS                                                               *)
(* ------------------------------------------------------------------------------------------------------------------ *)

(* Construct 32-Bit Bit-Packed Supervisory Status Word (dwStatusWord) *)
dwStatusWord := 16#00000000;
IF bMatrices_Initialized THEN dwStatusWord := dwStatusWord OR 16#00000001; END_IF;
IF bEnable_Master_System THEN dwStatusWord := dwStatusWord OR 16#00000002; END_IF;
IF bAuto_Mode_Select THEN dwStatusWord := dwStatusWord OR 16#00000004; END_IF;
IF bCommand_VacuumPump_Run THEN dwStatusWord := dwStatusWord OR 16#00000008; END_IF;
IF bCommand_RootsBlower_Run THEN dwStatusWord := dwStatusWord OR 16#00000010; END_IF;
IF bCommand_Chamber_IsolationValve THEN dwStatusWord := dwStatusWord OR 16#00000020; END_IF;
IF bCommand_Sterile_VentValve THEN dwStatusWord := dwStatusWord OR 16#00000040; END_IF;
IF bCommand_Drain_Valve_Chamber THEN dwStatusWord := dwStatusWord OR 16#00000080; END_IF;
IF bCommand_Condenser_Defrost_Steam THEN dwStatusWord := dwStatusWord OR 16#00000100; END_IF;
IF bCommand_Shelf_Oil_Pump_Run THEN dwStatusWord := dwStatusWord OR 16#00000200; END_IF;
IF bDoor_Closed_Chamber THEN dwStatusWord := dwStatusWord OR 16#00000400; END_IF;
IF bDoor_Seal_Inflatable_Press_OK THEN dwStatusWord := dwStatusWord OR 16#00000800; END_IF;
IF bVials_Loaded_Permissive THEN dwStatusWord := dwStatusWord OR 16#00001000; END_IF;
IF bSublimation_EndPoint_Reached THEN dwStatusWord := dwStatusWord OR 16#00002000; END_IF;
IF bPirani_Convergence_Latched THEN dwStatusWord := dwStatusWord OR 16#00004000; END_IF;
IF bPRT_Active THEN dwStatusWord := dwStatusWord OR 16#00008000; END_IF;
IF (nDegradationState_Baratron = 3) THEN dwStatusWord := dwStatusWord OR 16#00010000; END_IF;
IF (nDegradationState_Pirani = 3) THEN dwStatusWord := dwStatusWord OR 16#00020000; END_IF;
IF (nDegradationState_ProdTemp = 3) THEN dwStatusWord := dwStatusWord OR 16#00040000; END_IF;
IF (nDegradationState_ShelfTemp = 3) THEN dwStatusWord := dwStatusWord OR 16#00080000; END_IF;
IF (nDegradationState_CondTemp = 3) THEN dwStatusWord := dwStatusWord OR 16#00100000; END_IF;
IF (rFiltered_CondTemp_degC <= -75.0) THEN dwStatusWord := dwStatusWord OR 16#00200000; END_IF;
IF (ABS(rFiltered_Baratron_ubar - rRecipe_Vacuum_Target_ubar) <= 5.0) THEN dwStatusWord := dwStatusWord OR 16#00400000; END_IF;
IF (ABS(rFiltered_ShelfTemp_degC - rRecipe_ShelfTemp_Target_degC) <= 0.5) THEN dwStatusWord := dwStatusWord OR 16#00800000; END_IF;
IF bEmergency_Stop_OK THEN dwStatusWord := dwStatusWord OR 16#01000000; END_IF;

(* Construct 32-Bit Bit-Packed PackML State Word (dwPackML_StatusWord) *)
dwPackML_StatusWord := SHL(INT_TO_DWORD(nPackML_State), 16) OR INT_TO_DWORD(nPackML_SubState);

(* Construct 32-Bit Bit-Packed Primary Alarm Word 1 (dwAlarmWord1) — Critical Trips *)
dwAlarmWord1 := 16#00000000;
IF bAlarm_Pressure_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000001; END_IF;
IF bAlarm_Pressure_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000002; END_IF;
IF bAlarm_Collapse_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000004; END_IF;
IF bAlarm_Collapse_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;
IF bAlarm_ShelfTemp_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;
IF bAlarm_ShelfTemp_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000020; END_IF;
IF bAlarm_CondTemp_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000040; END_IF;
IF bAlarm_CondTemp_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000080; END_IF;
IF bAlarm_OilDP_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000100; END_IF;
IF bAlarm_OilDP_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000200; END_IF;
IF bAlarm_LeakRate_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000400; END_IF;
IF bAlarm_Hydraulic_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000800; END_IF;
IF bAlarm_Hydraulic_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00001000; END_IF;
IF bAlarm_VentFilterDP_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00002000; END_IF;
IF bAlarm_SIP_Temp_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00004000; END_IF;
IF bAlarm_SIP_Temp_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00008000; END_IF;
IF bAlarm_N2_Header_LL_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00010000; END_IF;
IF bAlarm_N2_Header_HH_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00020000; END_IF;
IF bAlarm_EStop_Active_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00040000; END_IF;
IF bAlarm_DoorSeal_Loss_Trip THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00080000; END_IF;
IF bMaster_Critical_Trip_Active THEN dwAlarmWord1 := dwAlarmWord1 OR 16#80000000; END_IF;

(* Construct 32-Bit Bit-Packed Secondary Alarm Word 2 (dwAlarmWord2) — Warnings & TMR Latches *)
dwAlarmWord2 := 16#00000000;
IF bAlarm_Pressure_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000001; END_IF;
IF bAlarm_Pressure_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000002; END_IF;
IF bAlarm_Collapse_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;
IF bAlarm_Collapse_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000008; END_IF;
IF bAlarm_ShelfTemp_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000010; END_IF;
IF bAlarm_ShelfTemp_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000020; END_IF;
IF bAlarm_CondTemp_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000040; END_IF;
IF bAlarm_CondTemp_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000080; END_IF;
IF bAlarm_OilDP_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000100; END_IF;
IF bAlarm_OilDP_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000200; END_IF;
IF bAlarm_LeakRate_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000400; END_IF;
IF bAlarm_Hydraulic_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000800; END_IF;
IF bAlarm_Hydraulic_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00001000; END_IF;
IF bAlarm_VentFilterDP_H_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00002000; END_IF;
IF bAlarm_SIP_Temp_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00004000; END_IF;
IF bAlarm_N2_Header_L_Warn THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00008000; END_IF;
IF bAlarm_TMR_Baratron_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00010000; END_IF;
IF bAlarm_TMR_Pirani_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00020000; END_IF;
IF bAlarm_TMR_ProdTemp_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00040000; END_IF;
IF bAlarm_TMR_ShelfTemp_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00080000; END_IF;
IF bAlarm_TMR_CondTemp_Fault THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00100000; END_IF;
IF bDiscrepancy_Baratron_Latched THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00200000; END_IF;
IF bDiscrepancy_Pirani_Latched THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00400000; END_IF;
IF bDiscrepancy_ProdTemp_Latched THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00800000; END_IF;
IF bDiscrepancy_ShelfTemp_Latched THEN dwAlarmWord2 := dwAlarmWord2 OR 16#01000000; END_IF;
IF bDiscrepancy_CondTemp_Latched THEN dwAlarmWord2 := dwAlarmWord2 OR 16#02000000; END_IF;

(* ------------------------------------------------------------------------------------------------------------------ *)
(* SUB-PHASE 6C: METROLOGY FEEDBACK & BATCH STOPWATCH UPDATE                                                          *)
(* ------------------------------------------------------------------------------------------------------------------ *)
rPressure_Baratron_Voted_ubar    := rFiltered_Baratron_ubar;
rPressure_Pirani_Voted_ubar      := rFiltered_Pirani_ubar;
rProduct_Temp_Core_Voted_degC    := rFiltered_ProdTemp_degC;
rShelf_Oil_Temp_Inlet_Voted_degC := rFiltered_ShelfTemp_degC;
rCondenser_Temp_Voted_degC       := rFiltered_CondTemp_degC;
rEstimated_SublimationRate_kgh   := rSublimation_MassFlow_kgh;

(* Increment Master Production Cycle Stopwatch *)
rTotal_Cycle_Stopwatch_s := rTotal_Cycle_Stopwatch_s + rScanTime_s;

END_FUNCTION_BLOCK
"""

if __name__ == "__main__":
    s = get_phase5_6()
    print("Phase 5 and 6 length:", len(s))
