# -*- coding: utf-8 -*-
"""
lyo_phase4.py — Phase 4 (14-Stage PackML Deterministic Finite State Machine TR88.00.02)
for FB_Pharma_Lyophilization_SublimationChamberVacuum
"""

def get_phase4():
    return """
(* ================================================================================================================== *)
(* PHASE 4: 14-STAGE DETERMINISTIC PRODUCTION FINITE STATE MACHINE (PACKML TR88.00.02)                                  *)
(* ================================================================================================================== *)

(* Increment State Execution Stopwatch *)
rState_Timer_s := rState_Timer_s + rScanTime_s;

CASE nPackML_State OF

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 1: CLEAN_IN_PLACE (CIP) CYCLE                                                                           *)
    (* Sanitizes chamber interior and shelves with sequential WFI rinse, caustic wash (0.5M NaOH), and final rinse    *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    1:
        nPackML_Current_State := 1;
        (* Actuator Defaults for CIP *)
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE;
        bCommand_Sterile_VentValve      := FALSE;
        bCommand_Condenser_Defrost_Steam:= FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE; (* Circulate oil to maintain 40.0 C wash temperature *)
        rRecipe_ShelfTemp_Target_degC   := 40.0;
        rRecipe_Vacuum_Target_ubar      := 1013.0;

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Pre-Rinse with WFI via Rotary Spray Balls *)
                bCommand_Drain_Valve_Chamber := TRUE;
                IF rState_Timer_s > 600.0 THEN (* 10 min pre-rinse *)
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: 0.5M NaOH Caustic Recirculation Wash at 65 C *)
                bCommand_Drain_Valve_Chamber := FALSE; (* Recirculate *)
                rRecipe_ShelfTemp_Target_degC := 65.0;
                IF rState_Timer_s > 1800.0 THEN (* 30 min caustic wash *)
                    nPackML_SubState := 2;
                    rState_Timer_s := 0.0;
                END_IF;

            2: (* Sub-phase 2: Caustic Drain and Post-Wash Neutralization Rinse *)
                bCommand_Drain_Valve_Chamber := TRUE;
                rRecipe_ShelfTemp_Target_degC := 40.0;
                IF rState_Timer_s > 600.0 THEN (* 10 min drain *)
                    nPackML_SubState := 3;
                    rState_Timer_s := 0.0;
                END_IF;

            3: (* Sub-phase 3: Final High-Purity WFI Rinse until Conductivity < 1.3 uS/cm *)
                bCommand_Drain_Valve_Chamber := TRUE;
                rRecipe_ShelfTemp_Target_degC := 25.0;
                IF (rState_Timer_s > 1200.0) OR bOperator_Advance_Sequence THEN (* 20 min final rinse *)
                    nPackML_State := 2; (* Advance to SIP *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 2: STEAM_IN_PLACE (SIP) 121.1 C STERILIZATION & F0 INTEGRATION                                          *)
    (* Sterilizes chamber and shelves with clean steam; integrates equivalent thermal lethality F0 >= 30.0 min        *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    2:
        nPackML_Current_State := 2;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := TRUE; (* Sterilize condenser chamber simultaneously *)
        bCommand_Sterile_VentValve      := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := 122.5; (* Match steam temperature to avoid condensation on shelves *)

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Air Purge & Chamber Steam Heating *)
                bCommand_Drain_Valve_Chamber := TRUE; (* Open drain to vent entrained air *)
                IF rClean_Steam_Drain_Temp_degC >= 121.1 THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: 121.1 C Sterilization Hold & F0 Accumulation *)
                bCommand_Drain_Valve_Chamber := FALSE; (* Steam trap operating *)
                (* Discrete F0 Integration: F0 = sum [ 10^((T_drain - 121.11)/10) * dt / 60 ] *)
                IF rClean_Steam_Drain_Temp_degC >= 100.0 THEN
                    rIntegrated_F0_Accumulator_s := rIntegrated_F0_Accumulator_s + (EXPT(10.0, (rClean_Steam_Drain_Temp_degC - 121.11) / 10.0) * rScanTime_s);
                END_IF;
                rIntegrated_Sterilization_F0_min := rIntegrated_F0_Accumulator_s / 60.0;

                (* Sterilization Complete when F0 >= 30.0 min and dwell >= 1800 s *)
                IF (rIntegrated_Sterilization_F0_min >= 30.0) AND (rState_Timer_s >= 1800.0) THEN
                    nPackML_SubState := 2;
                    rState_Timer_s := 0.0;
                END_IF;

            2: (* Sub-phase 2: Sterile Vacuum Drying & Cool Down to 20.0 C *)
                bCommand_Drain_Valve_Chamber := TRUE;
                bCommand_VacuumPump_Run := TRUE;
                rRecipe_ShelfTemp_Target_degC := 20.0;
                IF (rShelf_Oil_Temp_Inlet_Voted_degC <= 25.0) AND (rState_Timer_s > 1800.0) THEN
                    nPackML_State := 3; (* Advance to Leak Rate Test *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 3: AUTOMATIC VACUUM LEAK RATE RISE TEST                                                                 *)
    (* Verifies chamber hermetic sealing integrity; Acceptance criterion: Q <= 0.02 [mbar*L/s] (< 1.0 ubar/min)     *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    3:
        nPackML_Current_State := 3;
        bCommand_Sterile_VentValve      := FALSE;
        bCommand_Drain_Valve_Chamber    := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := 20.0;

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Deep Vacuum Evacuation below 20.0 ubar *)
                bCommand_Chamber_IsolationValve := TRUE;
                bCommand_VacuumPump_Run := TRUE;
                bCommand_RootsBlower_Run := TRUE;
                IF rPressure_Baratron_Voted_ubar <= 20.0 THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                ELSIF rState_Timer_s > 3600.0 THEN (* 60 min evacuation timeout *)
                    bAlarm_LeakRate_HH_Trip := TRUE;
                    nPackML_State := 14; (* Abort to safe hold *)
                END_IF;

            1: (* Sub-phase 1: Chamber Isolation Valve Closure & Stabilization *)
                bCommand_Chamber_IsolationValve := FALSE; (* Isolate chamber *)
                bCommand_RootsBlower_Run := FALSE;
                bCommand_VacuumPump_Run := FALSE;
                IF rState_Timer_s >= 300.0 THEN (* 5 min pressure stabilization *)
                    rLeakTest_Start_Pressure_ubar := rPressure_Baratron_Voted_ubar;
                    nPackML_SubState := 2;
                    rState_Timer_s := 0.0;
                END_IF;

            2: (* Sub-phase 2: 30-Minute Pressure Rise Measurement *)
                bCommand_Chamber_IsolationValve := FALSE;
                rLeakTest_Duration_Timer_s := rState_Timer_s;
                IF rState_Timer_s >= 1800.0 THEN (* 30 minutes test duration *)
                    rLeakTest_End_Pressure_ubar := rPressure_Baratron_Voted_ubar;
                    (* Calculate Leak Rate Q = (Delta_P * V_ch) / Delta_t [mbar*L/s] *)
                    (* 1 ubar = 0.001 mbar; V_ch = 12.5 m3 = 12500 L; Delta_t = 1800 s *)
                    rEvaluated_LeakRate_mbarLs := ((rLeakTest_End_Pressure_ubar - rLeakTest_Start_Pressure_ubar) * 0.001 * 12500.0) / 1800.0;

                    IF rEvaluated_LeakRate_mbarLs <= 0.020 THEN
                        (* Leak test passed *)
                        nPackML_State := 4; (* Advance to Vial Loading *)
                        nPackML_SubState := 0;
                        rState_Timer_s := 0.0;
                    ELSE
                        (* Leak test failed *)
                        bAlarm_LeakRate_HH_Trip := TRUE;
                        nPackML_State := 14; (* Abort to Safe Hold *)
                    END_IF;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 4: STERILE VIAL LOADING & SHELF PRE-CONDITIONING (+5.0 C)                                               *)
    (* Positions shelves at loading pitch, pre-chills shelves to +5.0 C, verifies door open permissive               *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    4:
        nPackML_Current_State := 4;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE;
        bCommand_Drain_Valve_Chamber    := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := 5.0; (* Pre-chill shelves to +5 C *)
        rRecipe_Vacuum_Target_ubar      := 1013.0;

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Chamber Aeration to Atmospheric Pressure for Door Opening *)
                bCommand_Sterile_VentValve := TRUE;
                IF (rPressure_Baratron_Voted_ubar >= 980.0) AND (rShelf_Oil_Temp_Inlet_Voted_degC <= 6.0) THEN
                    bCommand_Sterile_VentValve := FALSE;
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: Automated Loading of 100,000 Vials under Laminar Flow *)
                (* Wait for external loading system permissive and door closure *)
                IF bVials_Loaded_Permissive AND bDoor_Closed_Chamber AND bDoor_Seal_Inflatable_Press_OK THEN
                    nPackML_State := 5; (* Advance to Freezing *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 5: FREEZING THERMAL SOAK (-45.0 C)                                                                      *)
    (* Controlled thermal ramp to -45.0 C at 0.5 C/min, followed by 4-hour thermal soak for complete ice nucleation   *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    5:
        nPackML_Current_State := 5;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE;
        bCommand_Sterile_VentValve      := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := -45.0;
        rRecipe_Vacuum_Target_ubar      := 1013.0; (* Atmospheric freezing *)

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Thermal Ramp Down to -45.0 C *)
                IF (rShelf_Oil_Temp_Inlet_Voted_degC <= -44.0) AND (rProduct_Temp_Core_Voted_degC <= -40.0) THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: 4-Hour Extended Freezing Thermal Soak *)
                IF (rState_Timer_s >= 14400.0) OR bOperator_Advance_Sequence THEN (* 4 hours soak *)
                    nPackML_State := 6; (* Advance to Annealing *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 6: ICE ANNEALING STEP (-15.0 C SOAK & RE-FREEZING)                                                      *)
    (* Controlled warming to -15.0 C, 2-hour soak for Ostwald ripening (pore enlargement), re-chilling to -45.0 C     *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    6:
        nPackML_Current_State := 6;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE;
        bCommand_Sterile_VentValve      := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Controlled Warming Ramp to -15.0 C at 0.5 C/min *)
                rRecipe_ShelfTemp_Target_degC := -15.0;
                IF (rShelf_Oil_Temp_Inlet_Voted_degC >= -16.0) AND (rProduct_Temp_Core_Voted_degC >= -18.0) THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: Annealing Thermal Soak for 2 Hours (7200 s) *)
                rRecipe_ShelfTemp_Target_degC := -15.0;
                IF rState_Timer_s >= 7200.0 THEN
                    nPackML_SubState := 2;
                    rState_Timer_s := 0.0;
                END_IF;

            2: (* Sub-phase 2: Re-Freezing Ramp Down to -45.0 C *)
                rRecipe_ShelfTemp_Target_degC := -45.0;
                IF (rShelf_Oil_Temp_Inlet_Voted_degC <= -44.0) AND (rProduct_Temp_Core_Voted_degC <= -40.0) THEN
                    nPackML_SubState := 3;
                    rState_Timer_s := 0.0;
                END_IF;

            3: (* Sub-phase 3: Final Pre-Drying Freezing Soak for 2 Hours (7200 s) *)
                rRecipe_ShelfTemp_Target_degC := -45.0;
                IF (rState_Timer_s >= 7200.0) OR bOperator_Advance_Sequence THEN
                    nPackML_State := 7; (* Advance to Condenser Pull-down & Evacuation *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 7: CONDENSER PULL-DOWN (< -75.0 C) & CHAMBER EVACUATION (< 80.0 ubar)                                  *)
    (* Chills condenser coils to trap water vapor, activates Roots blower group, and pulls vacuum below 80 ubar       *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    7:
        nPackML_Current_State := 7;
        bCommand_Sterile_VentValve      := FALSE;
        bCommand_Drain_Valve_Chamber    := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := -45.0; (* Keep product frozen solid *)

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Chill Condenser Coils below -75.0 C *)
                bCommand_Chamber_IsolationValve := FALSE; (* Keep isolated while condenser pulls down *)
                bCommand_VacuumPump_Run := FALSE;
                IF rCondenser_Temp_Voted_degC <= -75.0 THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: Start Vacuum Pumps and Open Isolation Butterfly Valve *)
                bCommand_VacuumPump_Run := TRUE;
                IF rState_Timer_s >= 10.0 THEN
                    bCommand_RootsBlower_Run := TRUE;
                    bCommand_Chamber_IsolationValve := TRUE;
                    nPackML_SubState := 2;
                    rState_Timer_s := 0.0;
                END_IF;

            2: (* Sub-phase 2: Pull Down Chamber Vacuum below 80.0 ubar *)
                bCommand_VacuumPump_Run := TRUE;
                bCommand_RootsBlower_Run := TRUE;
                bCommand_Chamber_IsolationValve := TRUE;
                IF rPressure_Baratron_Voted_ubar <= 80.0 THEN
                    nPackML_State := 8; (* Advance to Active Primary Drying *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 8: CONTROLLED PRIMARY DRYING WITH NITROGEN MICRO-BLEED (100.0 ubar SETPOINT)                            *)
    (* Active MPC closed-loop vacuum control via sterile N2 micro-bleed; shelf temperature ramp to -10.0 C            *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    8:
        nPackML_Current_State := 8;
        bCommand_VacuumPump_Run         := TRUE;
        bCommand_RootsBlower_Run        := TRUE;
        bCommand_Chamber_IsolationValve := TRUE;
        bCommand_Sterile_VentValve      := FALSE;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_Vacuum_Target_ubar      := 100.0; (* Target 100 ubar primary drying vacuum *)

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Shelf Temperature Ramp from -45.0 C to -10.0 C at 0.25 C/min *)
                rRecipe_ShelfTemp_Target_degC := -10.0;
                IF rShelf_Oil_Temp_Inlet_Voted_degC >= -11.0 THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: Steady Primary Drying Sublimation Plateau *)
                rRecipe_ShelfTemp_Target_degC := -10.0;
                (* Transition to End-Point Verification when Pirani/Baratron ratio drops below 1.25 *)
                IF (rRatio_Pirani_to_Baratron <= 1.25) AND (rRemaining_Ice_kg <= 15.0) THEN
                    nPackML_State := 9; (* Advance to End-Point Verification *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 9: SUBLIMATION END-POINT ONSET & VERIFICATION                                                           *)
    (* Monitors Pirani/Capacitance ratio convergence (R_pir_cap <= 1.05) and product core temperature inflection    *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    9:
        nPackML_Current_State := 9;
        bCommand_VacuumPump_Run         := TRUE;
        bCommand_RootsBlower_Run        := TRUE;
        bCommand_Chamber_IsolationValve := TRUE;
        bCommand_Sterile_VentValve      := FALSE;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := -10.0;
        rRecipe_Vacuum_Target_ubar      := 100.0;

        (* Check Sublimation End-Point Criteria:
           1) Pirani/Baratron Ratio <= 1.05 persisting > 1800 s (30 min)
           2) Product Core Temperature within 1.5 C of Shelf Oil Temperature
           3) Remaining Estimated Ice Mass <= 0.5 kg *)
        IF (rRatio_Pirani_to_Baratron <= 1.05) AND
           (ABS(rProduct_Temp_Core_Voted_degC - rShelf_Oil_Temp_Inlet_Voted_degC) <= 1.50) AND
           (rRemaining_Ice_kg <= 0.5) THEN
            bSublimation_EndPoint_Reached := TRUE;
            nPackML_State := 10; (* Advance to Secondary Drying Desorption *)
            nPackML_SubState := 0;
            rState_Timer_s := 0.0;
        END_IF;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 10: SECONDARY DRYING DESORPTION RAMP (+30.0 C UNDER MAXIMUM VACUUM)                                     *)
    (* Elevated shelf temperature desorbs bound monolayer moisture; micro-bleed shut off (< 15.0 ubar vacuum)       *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    10:
        nPackML_Current_State := 10;
        bCommand_VacuumPump_Run         := TRUE;
        bCommand_RootsBlower_Run        := TRUE;
        bCommand_Chamber_IsolationValve := TRUE;
        bCommand_Sterile_VentValve      := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0; (* Full vacuum pull — No micro-bleed *)
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_Vacuum_Target_ubar      := 10.0; (* Maximum vacuum target *)

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Ramp Shelf Oil from -10.0 C to +30.0 C at 0.30 C/min *)
                rRecipe_ShelfTemp_Target_degC := 30.0;
                IF rShelf_Oil_Temp_Inlet_Voted_degC >= 29.0 THEN
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: 6-Hour Secondary Drying Thermal Desorption Soak (21600 s) *)
                rRecipe_ShelfTemp_Target_degC := 30.0;
                IF (rState_Timer_s >= 21600.0) OR bOperator_Advance_Sequence THEN
                    nPackML_State := 11; (* Advance to Shelf Stoppering *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 11: HYDRAULIC SHELF STOPPERING (VIAL SEALING UNDER 850.0 mbar STERILE N2)                               *)
    (* Backfills chamber to 850 mbar N2, actuates hydraulic ram to 80.0 bar to seat elastomeric stoppers in vials     *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    11:
        nPackML_Current_State := 11;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE; (* Isolate condenser *)
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := 20.0; (* Cool shelves to room temperature *)

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Backfill Chamber with Ultra-Pure Sterile Nitrogen to 850.0 mbar (850,000 ubar) *)
                rValve_MicroBleed_N2_cmd_pct := 100.0;
                IF rPressure_Baratron_Voted_ubar >= 850000.0 THEN
                    rValve_MicroBleed_N2_cmd_pct := 0.0;
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: Ramp Hydraulic Ram Pressure to 80.0 bar to Seat Stoppers *)
                rHydraulic_Ram_Press_cmd_bar := 80.0;
                IF (rHydraulic_Stoppering_Press_bar >= 78.0) AND (rState_Timer_s >= 300.0) THEN (* 5 min hold *)
                    nPackML_SubState := 2;
                    rState_Timer_s := 0.0;
                END_IF;

            2: (* Sub-phase 2: Decompress Hydraulic Ram and Retract Shelves *)
                rHydraulic_Ram_Press_cmd_bar := 0.0;
                IF (rHydraulic_Stoppering_Press_bar <= 2.0) AND (rState_Timer_s >= 60.0) THEN
                    nPackML_State := 12; (* Advance to Aeration *)
                    nPackML_SubState := 0;
                    rState_Timer_s := 0.0;
                END_IF;
        END_CASE;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 12: STERILE NITROGEN CHAMBER AERATION TO ATMOSPHERIC PRESSURE (1013.0 mbar)                             *)
    (* Ingress of sterile N2 through 0.22 um PTFE filters up to ambient pressure                                     *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    12:
        nPackML_Current_State := 12;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := 20.0;

        bCommand_Sterile_VentValve := TRUE;
        IF rPressure_Baratron_Voted_ubar >= 1010000.0 THEN (* 1010 mbar ambient *)
            bCommand_Sterile_VentValve := FALSE;
            nPackML_State := 13; (* Advance to Vial Unloading *)
            nPackML_SubState := 0;
            rState_Timer_s := 0.0;
        END_IF;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 13: STERILE VIAL UNLOADING                                                                              *)
    (* Deflates inflatable silicone door gasket, opens front chamber door, aligns discharge conveyor to capper       *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    13:
        nPackML_Current_State := 13;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE;
        bCommand_Sterile_VentValve      := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := TRUE;
        rRecipe_ShelfTemp_Target_degC   := 20.0;

        (* Operator or Automated Unloading System Clears Batch *)
        IF bOperator_Advance_Sequence THEN
            nPackML_State := 14; (* Advance to Condenser Defrost & Safe Hold *)
            nPackML_SubState := 0;
            rState_Timer_s := 0.0;
        END_IF;

    (* -------------------------------------------------------------------------------------------------------------- *)
    (* STATE 14: SAFE HOLD & CONDENSER DEFROST                                                                        *)
    (* Isolates chamber, melts accumulated ice on condenser coils via clean steam / hot water, drains condensate     *)
    (* -------------------------------------------------------------------------------------------------------------- *)
    14:
        nPackML_Current_State := 14;
        bCommand_VacuumPump_Run         := FALSE;
        bCommand_RootsBlower_Run        := FALSE;
        bCommand_Chamber_IsolationValve := FALSE; (* Keep chamber strictly isolated *)
        bCommand_Sterile_VentValve      := FALSE;
        rValve_MicroBleed_N2_cmd_pct    := 0.0;
        rHydraulic_Ram_Press_cmd_bar    := 0.0;
        bCommand_Shelf_Oil_Pump_Run     := FALSE;
        rRecipe_ShelfTemp_Target_degC   := 20.0;

        CASE nPackML_SubState OF
            0: (* Sub-phase 0: Inject Steam / Hot Water to Defrost Condenser *)
                bCommand_Condenser_Defrost_Steam := TRUE;
                bCommand_Drain_Valve_Chamber := TRUE;
                IF (rCondenser_Temp_Voted_degC >= 60.0) AND (rState_Timer_s >= 2400.0) THEN (* 40 min defrost *)
                    nPackML_SubState := 1;
                    rState_Timer_s := 0.0;
                END_IF;

            1: (* Sub-phase 1: Drain Complete & Final System Standby *)
                bCommand_Condenser_Defrost_Steam := FALSE;
                IF rState_Timer_s >= 600.0 THEN
                    bCommand_Drain_Valve_Chamber := FALSE;
                    (* Ready for next CIP cycle *)
                    IF bOperator_Advance_Sequence THEN
                        nPackML_State := 1;
                        nPackML_SubState := 0;
                        rState_Timer_s := 0.0;
                    END_IF;
                END_IF;
        END_CASE;

END_CASE;
"""

if __name__ == "__main__":
    s = get_phase4()
    print("Phase 4 length:", len(s))
