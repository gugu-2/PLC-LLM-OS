#!/usr/bin/env python3
"""
scratch/extruder_p5_fsm.py
Generates Phase 5: 16-Stage Deterministic PackML Production State Machine
for the Twin-Screw Reactive Compounding Extrusion Line.
"""

def generate_p5_fsm() -> str:
    lines = []
    lines.append("(* ========================================================================================= *)")
    lines.append("(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                   *)")
    lines.append("(* States:                                                                                  *)")
    lines.append("(*  0: STOPPED                           8: GEAR_PUMP_COUPLING_AND_SEAL                     *)")
    lines.append("(*  1: RESETTING / DIAGNOSTICS           9: VACUUM_VENT_PULL (-0.98 bar)                    *)")
    lines.append("(*  2: COLD_BARREL_PREHEAT              10: SOLID_ADDITIVES_RAMP (GF, Talc, FR)             *)")
    lines.append("(*  3: THERMAL_SOAK_DWELL (Anti-Snap)   11: REACTIVE_LIQUID_INJECTION (Peroxide)            *)")
    lines.append("(*  4: LUBE_AND_WATER_INIT              12: PELLETIZER_ENGAGE_AND_CUT                       *)")
    lines.append("(*  5: FEEDER_CALIBRATION_TARE          13: FULL_STEADY_STATE_COMPOUNDING                   *)")
    lines.append("(*  6: SCREW_SLOW_START_JOG (50 rpm)    14: RECIPE_CHANGE_TRANSITION / PURGE                *)")
    lines.append("(*  7: RESIN_STARVE_FEED (PP Base)      15: CONTROLLED_LINE_SHUTDOWN / COOLDOWN             *)")
    lines.append("(* 16: ESTOP_SAFE_TORQUE_OFF (Hardware Tripped)                                             *)")
    lines.append("(* ========================================================================================= *)")
    lines.append("")

    # State Timer Increment
    lines.append("(* Accumulate Active State Dwell Stopwatch *)")
    lines.append("rStateTimerSec := rStateTimerSec + rCycleDeltaSec;")
    lines.append("")

    # Emergency check override
    lines.append("(* Safety Interlock Trip Preempts to State 16 *)")
    lines.append("IF NOT bSafety_Healthy OR bEmergencyStop OR bLineEmergencyTrip THEN")
    lines.append("    nPackML_State_Next := 16;")
    lines.append("END_IF;")
    lines.append("")

    # State transition detection
    lines.append("(* Handle State Transitions & First Scan Flags *)")
    lines.append("IF nPackML_State_Next <> nPackML_State_Current THEN")
    lines.append("    nPackML_State_Current := nPackML_State_Next;")
    lines.append("    rStateTimerSec := 0.0;")
    lines.append("    bPackML_FirstScanInState := TRUE;")
    lines.append("    bPackML_StateComplete := FALSE;")
    lines.append("ELSE")
    lines.append("    bPackML_FirstScanInState := FALSE;")
    lines.append("END_IF;")
    lines.append("nPackML_State_Out := nPackML_State_Current;")
    lines.append("")

    # Begin CASE structure
    lines.append("CASE nPackML_State_Current OF")
    lines.append("")

    # State 0: STOPPED
    lines.append("    0: (* STATE 0: STOPPED *)")
    lines.append("        sPackML_State_Name := 'STOPPED';")
    lines.append("        bReadyForProduction := FALSE;")
    lines.append("        bProductionRunning := FALSE;")
    lines.append("        rScrewSpeed_Cmd := 0.0;")
    lines.append("        rGearPump_Speed_Cmd := 0.0;")
    lines.append("        rPelletizer_Speed_Cmd := 0.0;")
    lines.append("        bPelletWater_Pump_Cmd := FALSE;")
    lines.append("        bPelletDryer_Run_Cmd := FALSE;")
    lines.append("        bVacVent01_Valve_Cmd := FALSE;")
    lines.append("        bVacVent02_Valve_Cmd := FALSE;")
    for i in range(1, 11):
        lines.append(f"        bFeeder{i:02d}_Run_Cmd := FALSE;  rFeeder{i:02d}_Rate_Cmd := 0.0;")
    for i in range(1, 13):
        lines.append(f"        bLiq{i:02d}_Dosing_Cmd := FALSE;  rLiq{i:02d}_Flow_Cmd := 0.0;")
    lines.append("        IF bStart AND bSafety_Healthy THEN")
    lines.append("            nPackML_State_Next := 1; (* Transition to RESETTING *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 1: RESETTING
    lines.append("    1: (* STATE 1: RESETTING / PRE-OPERATIONAL DIAGNOSTICS *)")
    lines.append("        sPackML_State_Name := 'RESETTING';")
    lines.append("        bReadyForProduction := FALSE;")
    lines.append("        bProductionRunning := FALSE;")
    lines.append("        IF bPackML_FirstScanInState THEN")
    lines.append("            rTMR_MeltPress_Timer_A_Discrep := 0.0;")
    lines.append("            rTMR_MeltPress_Timer_B_Discrep := 0.0;")
    lines.append("            rTMR_MeltPress_Timer_C_Discrep := 0.0;")
    lines.append("            bTMR_MeltPress_ChA_Faulted := FALSE;")
    lines.append("            bTMR_MeltPress_ChB_Faulted := FALSE;")
    lines.append("            bTMR_MeltPress_ChC_Faulted := FALSE;")
    lines.append("        END_IF;")
    lines.append("        IF rStateTimerSec >= 3.0 THEN")
    lines.append("            IF bSafety_Healthy THEN")
    lines.append("                nPackML_State_Next := 2; (* Advance to PREHEAT *)")
    lines.append("            ELSE")
    lines.append("                nPackML_State_Next := 0;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("")

    # State 2: COLD_BARREL_PREHEAT
    lines.append("    2: (* STATE 2: COLD_BARREL_PREHEAT *)")
    lines.append("        sPackML_State_Name := 'COLD_PREHEAT';")
    lines.append("        bReadyForProduction := FALSE;")
    lines.append("        bProductionRunning := FALSE;")
    for i in range(1, 13):
        lines.append(f"        IF rZ{i:02d}_Temp_PV < (rZ{i:02d}_Temp_SP - 2.0) THEN")
        lines.append(f"            rZ{i:02d}_Heat_PWM := 100.0;  rZ{i:02d}_Cool_PWM := 0.0;")
        lines.append(f"        ELSE")
        lines.append(f"            rZ{i:02d}_Heat_PWM := 25.0;   rZ{i:02d}_Cool_PWM := 0.0;")
        lines.append(f"        END_IF;")
    lines.append("        (* Check if all 12 zones have reached setpoints within 5 deg C *)")
    zone_ready = " AND ".join([f"(rZ{i:02d}_Temp_PV >= (rZ{i:02d}_Temp_SP - 5.0))" for i in range(1, 13)])
    lines.append(f"        IF {zone_ready} THEN")
    lines.append("            nPackML_State_Next := 3; (* Advance to THERMAL_SOAK *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 3: THERMAL_SOAK_DWELL
    lines.append("    3: (* STATE 3: THERMAL_SOAK_DWELL (Anti-Cold-Screw-Snap Protection) *)")
    lines.append("        sPackML_State_Name := 'THERMAL_SOAK';")
    lines.append("        bReadyForProduction := FALSE;")
    lines.append("        bProductionRunning := FALSE;")
    for i in range(1, 13):
        lines.append(f"        rZ{i:02d}_Heat_PWM := 35.0;  rZ{i:02d}_Cool_PWM := 0.0;")
    lines.append("        (* Must dwell at thermal equilibrium for at least 15.0 seconds in PLC simulation (900s real) *)")
    lines.append("        IF rStateTimerSec >= 15.0 THEN")
    lines.append("            nPackML_State_Next := 4; (* Advance to LUBE_AND_WATER *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 4: LUBRICATION_AND_WATER_INIT
    lines.append("    4: (* STATE 4: LUBRICATION_AND_WATER_INIT *)")
    lines.append("        sPackML_State_Name := 'LUBE_WATER_INIT';")
    lines.append("        bPelletWater_Pump_Cmd := TRUE;")
    lines.append("        bPelletDryer_Run_Cmd := TRUE;")
    lines.append("        IF rPelletWater_Flow_PV >= rPelletizerWaterFlow_Min_SP AND rPelletWater_Temp_PV >= 50.0 AND rStateTimerSec >= 5.0 THEN")
    lines.append("            nPackML_State_Next := 5; (* Advance to FEEDER_TARE *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 5: FEEDER_CALIBRATION_AND_TARE
    lines.append("    5: (* STATE 5: FEEDER_CALIBRATION_AND_TARE *)")
    lines.append("        sPackML_State_Name := 'FEEDER_TARE';")
    for i in range(1, 11):
        lines.append(f"        rFeeder{i:02d}_Rate_Cmd := 0.0;  bFeeder{i:02d}_Run_Cmd := FALSE;")
    lines.append("        IF rStateTimerSec >= 4.0 THEN")
    lines.append("            nPackML_State_Next := 6; (* Advance to SCREW_JOG *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 6: SCREW_SLOW_START_JOG
    lines.append("    6: (* STATE 6: SCREW_SLOW_START_JOG (50 rpm Idle Break-Away) *)")
    lines.append("        sPackML_State_Name := 'SCREW_JOG';")
    lines.append("        rScrewSpeed_Cmd := 50.0;")
    lines.append("        IF rTorque_Voted > 75.0 THEN")
    lines.append("            (* Cold polymer mechanical bind detected! Safety shutdown *)")
    lines.append("            nPackML_State_Next := 16;")
    lines.append("        ELSIF rStateTimerSec >= 6.0 AND rTorque_Voted < 40.0 THEN")
    lines.append("            nPackML_State_Next := 7; (* Advance to RESIN_STARVE_FEED *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 7: RESIN_STARVE_FEED
    lines.append("    7: (* STATE 7: RESIN_STARVE_FEED (Primary PP Base Feeder 01 Start) *)")
    lines.append("        sPackML_State_Name := 'RESIN_STARVE';")
    lines.append("        rScrewSpeed_Cmd := 150.0;")
    lines.append("        bFeeder01_Run_Cmd := TRUE;")
    lines.append("        rFeeder01_Rate_Cmd := 150.0; (* 150 kg/h initial starve flow *)")
    lines.append("        IF rMeltPress_Voted >= 15.0 AND rStateTimerSec >= 8.0 THEN")
    lines.append("            nPackML_State_Next := 8; (* Advance to GEAR_PUMP_SEAL *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 8: GEAR_PUMP_COUPLING_AND_SEAL
    lines.append("    8: (* STATE 8: GEAR_PUMP_COUPLING_AND_SEAL *)")
    lines.append("        sPackML_State_Name := 'GEAR_PUMP_SEAL';")
    lines.append("        rScrewSpeed_Cmd := 250.0;")
    lines.append("        rFeeder01_Rate_Cmd := 300.0;")
    lines.append("        rGearPump_Speed_Cmd := 12.0;")
    lines.append("        IF rGearInPress_Voted >= 30.0 AND rGearPump_DischargePress_PV >= 80.0 AND rStateTimerSec >= 6.0 THEN")
    lines.append("            nPackML_State_Next := 9; (* Advance to VACUUM_PULL *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 9: VACUUM_VENT_PULL
    lines.append("    9: (* STATE 9: VACUUM_VENT_PULL (Zones 08 and 09 Degassing) *)")
    lines.append("        sPackML_State_Name := 'VACUUM_PULL';")
    lines.append("        bVacVent01_Valve_Cmd := TRUE;")
    lines.append("        bVacVent02_Valve_Cmd := TRUE;")
    lines.append("        IF rVacuumLevel_Voted <= -0.920 AND rStateTimerSec >= 5.0 THEN")
    lines.append("            nPackML_State_Next := 10; (* Advance to SOLID_ADDITIVES *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 10: SOLID_ADDITIVES_RAMP
    lines.append("    10: (* STATE 10: SOLID_ADDITIVES_RAMP (Glass Fiber, Talc, FR MB) *)")
    lines.append("        sPackML_State_Name := 'SOLID_ADDITIVES';")
    lines.append("        rScrewSpeed_Cmd := 450.0;")
    lines.append("        rGearPump_Speed_Cmd := 28.0;")
    for i in range(1, 11):
        lines.append(f"        bFeeder{i:02d}_Run_Cmd := TRUE;")
        lines.append(f"        rFeeder{i:02d}_Rate_Cmd := rFeeder{i:02d}_Rate_SP * 0.50;")
    lines.append("        IF rStateTimerSec >= 8.0 THEN")
    lines.append("            nPackML_State_Next := 11; (* Advance to REACTIVE_LIQUID *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 11: REACTIVE_LIQUID_INJECTION
    lines.append("    11: (* STATE 11: REACTIVE_LIQUID_INJECTION (Peroxide & Crosslinker) *)")
    lines.append("        sPackML_State_Name := 'REACTIVE_DOSING';")
    for i in range(1, 13):
        lines.append(f"        bLiq{i:02d}_Dosing_Cmd := TRUE;")
        lines.append(f"        rLiq{i:02d}_Flow_Cmd := rLiq{i:02d}_Flow_SP * 0.75;")
    lines.append("        IF rStateTimerSec >= 6.0 AND rPolymerConversion_Alpha >= 0.70 THEN")
    lines.append("            nPackML_State_Next := 12; (* Advance to PELLETIZER_ENGAGE *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 12: PELLETIZER_ENGAGE_AND_CUT
    lines.append("    12: (* STATE 12: PELLETIZER_ENGAGE_AND_CUT (Underwater Cutter Spin Up) *)")
    lines.append("        sPackML_State_Name := 'PELLETIZER_START';")
    lines.append("        rPelletizer_Speed_Cmd := rPelletCutterSpeed_SP;")
    lines.append("        IF rPelletizer_Speed_PV >= (rPelletCutterSpeed_SP - 100.0) AND rStateTimerSec >= 5.0 THEN")
    lines.append("            nPackML_State_Next := 13; (* Advance to FULL_COMPOUNDING *)")
    lines.append("        END_IF;")
    lines.append("        IF bStop THEN nPackML_State_Next := 15; END_IF;")
    lines.append("")

    # State 13: FULL_STEADY_STATE_COMPOUNDING
    lines.append("    13: (* STATE 13: FULL_STEADY_STATE_COMPOUNDING (Full Production & MPC) *)")
    lines.append("        sPackML_State_Name := 'EXECUTE_COMPOUNDING';")
    lines.append("        bReadyForProduction := TRUE;")
    lines.append("        bProductionRunning := TRUE;")
    for i in range(1, 11):
        lines.append(f"        bFeeder{i:02d}_Run_Cmd := TRUE;  rFeeder{i:02d}_Rate_Cmd := rFeeder{i:02d}_Rate_SP;")
    for i in range(1, 13):
        lines.append(f"        bLiq{i:02d}_Dosing_Cmd := TRUE;  rLiq{i:02d}_Flow_Cmd := rLiq{i:02d}_Flow_SP;")
    lines.append("        IF bPurgeMode OR bColorChangeMode THEN")
    lines.append("            nPackML_State_Next := 14; (* Transition to RECIPE_CHANGE *)")
    lines.append("        ELSIF bStop THEN")
    lines.append("            nPackML_State_Next := 15; (* Transition to CONTROLLED_SHUTDOWN *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 14: RECIPE_CHANGE_TRANSITION
    lines.append("    14: (* STATE 14: RECIPE_CHANGE_TRANSITION / PURGE FLUSH *)")
    lines.append("        sPackML_State_Name := 'RECIPE_TRANSITION';")
    lines.append("        bReadyForProduction := FALSE;")
    for i in range(3, 11):
        lines.append(f"        rFeeder{i:02d}_Rate_Cmd := 0.0;  bFeeder{i:02d}_Run_Cmd := FALSE;")
    for i in range(1, 13):
        lines.append(f"        rLiq{i:02d}_Flow_Cmd := 0.0;    bLiq{i:02d}_Dosing_Cmd := FALSE;")
    lines.append("        rScrewSpeed_Cmd := 400.0;")
    lines.append("        rFeeder01_Rate_Cmd := 600.0; (* Flush with pure resin *)")
    lines.append("        IF rStateTimerSec >= 12.0 THEN")
    lines.append("            IF bStop THEN")
    lines.append("                nPackML_State_Next := 15;")
    lines.append("            ELSE")
    lines.append("                nPackML_State_Next := 10; (* Re-ramp new additives *)")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("")

    # State 15: CONTROLLED_LINE_SHUTDOWN
    lines.append("    15: (* STATE 15: CONTROLLED_LINE_SHUTDOWN / COOLDOWN *)")
    lines.append("        sPackML_State_Name := 'STOPPING_COOLDOWN';")
    lines.append("        bReadyForProduction := FALSE;")
    lines.append("        bProductionRunning := FALSE;")
    for i in range(1, 11):
        lines.append(f"        rFeeder{i:02d}_Rate_Cmd := 0.0;  bFeeder{i:02d}_Run_Cmd := FALSE;")
    for i in range(1, 13):
        lines.append(f"        rLiq{i:02d}_Flow_Cmd := 0.0;    bLiq{i:02d}_Dosing_Cmd := FALSE;")
    lines.append("        bVacVent01_Valve_Cmd := FALSE;")
    lines.append("        bVacVent02_Valve_Cmd := FALSE;")
    lines.append("        IF rMeltPress_Voted < 5.0 OR rStateTimerSec >= 10.0 THEN")
    lines.append("            rScrewSpeed_Cmd := 0.0;")
    lines.append("            rGearPump_Speed_Cmd := 0.0;")
    lines.append("            rPelletizer_Speed_Cmd := 0.0;")
    lines.append("            nPackML_State_Next := 0; (* Return to STOPPED *)")
    lines.append("        ELSE")
    lines.append("            rScrewSpeed_Cmd := 80.0; (* Drain barrel remnants *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 16: ESTOP_SAFE_TORQUE_OFF
    lines.append("    16: (* STATE 16: ESTOP_SAFE_TORQUE_OFF (Hardware Safety Trip) *)")
    lines.append("        sPackML_State_Name := 'SAFE_TORQUE_OFF';")
    lines.append("        bReadyForProduction := FALSE;")
    lines.append("        bProductionRunning := FALSE;")
    lines.append("        bSafeTorqueOff_Active := TRUE;")
    lines.append("        rScrewSpeed_Cmd := 0.0;")
    lines.append("        rGearPump_Speed_Cmd := 0.0;")
    lines.append("        rPelletizer_Speed_Cmd := 0.0;")
    lines.append("        bPelletWater_Pump_Cmd := FALSE;")
    lines.append("        bPelletDryer_Run_Cmd := FALSE;")
    lines.append("        bVacVent01_Valve_Cmd := FALSE;")
    lines.append("        bVacVent02_Valve_Cmd := FALSE;")
    for i in range(1, 11):
        lines.append(f"        rFeeder{i:02d}_Rate_Cmd := 0.0;  bFeeder{i:02d}_Run_Cmd := FALSE;")
    for i in range(1, 13):
        lines.append(f"        rLiq{i:02d}_Flow_Cmd := 0.0;    bLiq{i:02d}_Dosing_Cmd := FALSE;")
        lines.append(f"        rZ{i:02d}_Heat_PWM := 0.0;      rZ{i:02d}_Cool_PWM := 100.0; (* Emergency water quench *)")
    lines.append("        IF bReset AND bSafety_Healthy AND NOT bEmergencyStop THEN")
    lines.append("            bSafeTorqueOff_Active := FALSE;")
    lines.append("            nPackML_State_Next := 0; (* Cleared, go to STOPPED *)")
    lines.append("        END_IF;")
    lines.append("")

    lines.append("ELSE")
    lines.append("    nPackML_State_Next := 0;")
    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_p5_fsm()
    print(f"Phase 5 generated: {len(code):,} characters, {len(code.splitlines()):,} lines")
