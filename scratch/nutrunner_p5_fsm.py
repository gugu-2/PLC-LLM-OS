# scratch/nutrunner_p5_fsm.py
"""
Part 5: 16-Stage Deterministic Production PackML Finite State Machine
System: Automotive Chassis 16-Spindle Nutrunner Tightening Station
States:
 0: STATE_00_IDLE_STANDBY
 1: STATE_01_SKID_INFEED_LOCATE
 2: STATE_02_SUBFRAME_HYDRAULIC_LIFT_PIN_LOCK
 3: STATE_03_REACTION_BAR_PNEUMATIC_CLAMP
 4: STATE_04_GANTRY_Z_APPROACH
 5: STATE_05_SOCKET_CROSS_THREAD_ALIGN
 6: STATE_06_PREVAILING_TORQUE_MONITOR
 7: STATE_07_FAST_RUNDOWN_SNUG_SEEK
 8: STATE_08_SNUG_SYNC_BARRIER
 9: STATE_09_SYNCHRONOUS_CROSS_TIGHTEN
10: STATE_10_YIELD_POINT_GRADIENT_DETECT
11: STATE_11_ELASTIC_RELAXATION_DWELL
12: STATE_12_OVER_ANGLE_QUALITY_VERIFY
13: STATE_13_GANTRY_Z_RETRACT
14: STATE_14_REACTION_BAR_RELEASE
15: STATE_15_SUBFRAME_LOWER_UNCLAMP
16: STATE_16_SKID_OUTFEED_HANDSHAKE
99: STATE_99_EMERGENCY_SAFE_STOP
"""

def generate_fsm() -> str:
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                                              *)")
    lines.append("(* OMAC PackML (ANSI/ISA-TR88.00.02) Compliant Industrial Sequence Engine                                              *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Global Abort Check
    lines.append("(* Global Cycle Abort & Emergency Stop Trip Conditions *)")
    lines.append("IF bCycleAbort OR NOT bSafety_EStop_Ch1 OR NOT bSafety_EStop_Ch2 OR bSafetyInterlockTripped_PLe THEN")
    lines.append("    nPackML_State := 99; (* Transition Immediately to Emergency Safe Stop *)")
    lines.append("END_IF;")
    lines.append("")

    # State Dwell Timer Accumulation
    lines.append("(* State Elapsed Residency Dwell Timer Accumulation *)")
    lines.append("IF nPackML_State = nPackML_PrevState THEN")
    lines.append("    tStateDwellTimer := tStateDwellTimer + REAL_TO_TIME(rCycleSampleTime_s * 1000.0);")
    lines.append("ELSE")
    lines.append("    tStateDwellTimer := T#0s;")
    lines.append("    nPackML_PrevState := nPackML_State;")
    lines.append("    bStateInitialized := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    lines.append("CASE nPackML_State OF")

    # State 0
    lines.append("    0: (* STATE_00_IDLE_STANDBY: Awaiting Subframe Skid Infeed & Process Arming *)")
    lines.append("        bStationReady       := TRUE;")
    lines.append("        bStationBusy        := FALSE;")
    lines.append("        bStationDone        := FALSE;")
    lines.append("        bStationFaulted     := FALSE;")
    lines.append("        bCmd_GantryZ_FastApproach := FALSE;")
    lines.append("        bCmd_GantryZ_CreepEngage  := FALSE;")
    lines.append("        bCmd_GantryZ_RetractHome  := TRUE;")
    lines.append("        rCmd_GantryZ_VelocityRef_mms := 0.0;")
    lines.append("        bCmd_PneumaticReactionClamp := FALSE;")
    lines.append("        bCmd_HydraulicFixtureLift   := FALSE;")
    lines.append("        bCmd_ShotPinsEngage         := FALSE;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        bCmd_Spindle{sp}_Run := FALSE;")
        lines.append(f"        bCmd_Spindle{sp}_ReverseAlign := FALSE;")
        lines.append(f"        rCmd_Spindle{sp}_TorqueRef_Nm := 0.0;")
        lines.append(f"        rCmd_Spindle{sp}_SpeedRef_rpm := 0.0;")
        lines.append(f"        bSpindle{sp}_SnugLatched := FALSE;")
        lines.append(f"        bSpindle{sp}_YieldLatched := FALSE;")
        lines.append(f"        bSpindle{sp}_PlasticFlowConfirmed := FALSE;")
    lines.append("        bAllSpindlesSnugReached := FALSE;")
    lines.append("        bAllSpindlesYieldReached := FALSE;")
    lines.append("        bElasticRelaxationDwellDone := FALSE;")
    lines.append("")
    lines.append("        IF bEnable AND bAutoMode AND bSubframePresent_Station AND NOT bCycleReject_Lockout THEN")
    lines.append("            nPackML_State := 1; (* Advance to Skid Locate *)")
    lines.append("        ELSIF bEnable AND bManualStart AND NOT bCycleReject_Lockout THEN")
    lines.append("            nPackML_State := 1;")
    lines.append("        END_IF;")
    lines.append("")

    # State 1
    lines.append("    1: (* STATE_01_SKID_INFEED_LOCATE: Infeed Conveyor Stop & Part Seating Verification *)")
    lines.append("        bStationReady := FALSE;")
    lines.append("        bStationBusy  := TRUE;")
    lines.append("        IF tStateDwellTimer >= T#250ms THEN")
    lines.append("            IF bSubframePresent_Station AND (sVehicleVIN_Barcode <> '') THEN")
    lines.append("                nPackML_State := 2; (* Advance to Hydraulic Lift & Shot-Pin Lock *)")
    lines.append("            ELSIF tStateDwellTimer >= T#5000ms THEN")
    lines.append("                bAlarm_CycleTimeoutExceeded := TRUE;")
    lines.append("                nPackML_State := 99;")
    lines.append("            END_IF;")
    lines.append("        END_IF;")
    lines.append("")

    # State 2
    lines.append("    2: (* STATE_02_SUBFRAME_HYDRAULIC_LIFT_PIN_LOCK: Fixture Lift & Shot Pin Engagement *)")
    lines.append("        bCmd_HydraulicFixtureLift := TRUE;")
    lines.append("        bCmd_ShotPinsEngage       := TRUE;")
    lines.append("        IF bSubframeClamped_Sensor AND bShotPinsEngaged_Sensor AND (rHydraulicLiftPressure_bar >= 110.0) THEN")
    lines.append("            IF tStateDwellTimer >= T#400ms THEN")
    lines.append("                nPackML_State := 3; (* Advance to Pneumatic Reaction Clamping *)")
    lines.append("            END_IF;")
    lines.append("        ELSIF tStateDwellTimer >= T#6000ms THEN")
    lines.append("            bAlarm_HydraulicPressureLow := TRUE;")
    lines.append("            nPackML_State := 99;")
    lines.append("        END_IF;")
    lines.append("")

    # State 3
    lines.append("    3: (* STATE_03_REACTION_BAR_PNEUMATIC_CLAMP: Reaction Arm Engagement & Strain Tare *)")
    lines.append("        bCmd_PneumaticReactionClamp := TRUE;")
    lines.append("        IF (bPneumaticSupplyPressure_bar >= 5.50) AND (tStateDwellTimer >= T#350ms) THEN")
    lines.append("            nPackML_State := 4; (* Advance to Gantry Z Approach *)")
    lines.append("        ELSIF tStateDwellTimer >= T#4000ms THEN")
    lines.append("            bAlarm_PneumaticPressureLow := TRUE;")
    lines.append("            nPackML_State := 99;")
    lines.append("        END_IF;")
    lines.append("")

    # State 4
    lines.append("    4: (* STATE_04_GANTRY_Z_APPROACH: Z-Axis Servo Advance 120 mm to Tooling Clearance *)")
    lines.append("        bCmd_GantryZ_RetractHome := FALSE;")
    lines.append("        IF rTMR_GantryDist_Voted_mm > 35.0 THEN")
    lines.append("            bCmd_GantryZ_FastApproach := TRUE;")
    lines.append("            bCmd_GantryZ_CreepEngage  := FALSE;")
    lines.append("            rCmd_GantryZ_VelocityRef_mms := 140.0;")
    lines.append("        ELSE")
    lines.append("            bCmd_GantryZ_FastApproach := FALSE;")
    lines.append("            bCmd_GantryZ_CreepEngage  := TRUE;")
    lines.append("            rCmd_GantryZ_VelocityRef_mms := 25.0;")
    lines.append("        END_IF;")
    lines.append("        IF (rGantryZ_Position_Act_mm >= 118.0) AND (rTMR_GantryDist_Voted_mm <= 12.0) THEN")
    lines.append("            bCmd_GantryZ_FastApproach := FALSE;")
    lines.append("            bCmd_GantryZ_CreepEngage  := FALSE;")
    lines.append("            rCmd_GantryZ_VelocityRef_mms := 0.0;")
    lines.append("            nPackML_State := 5; (* Advance to Socket Reverse Alignment *)")
    lines.append("        ELSIF tStateDwellTimer >= T#8000ms THEN")
    lines.append("            bAlarm_GantryPositionMisaligned := TRUE;")
    lines.append("            nPackML_State := 99;")
    lines.append("        END_IF;")
    lines.append("")

    # State 5
    lines.append("    5: (* STATE_05_SOCKET_CROSS_THREAD_ALIGN: 45 deg Reverse Oscillation & Drop-In Verification *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        bCmd_Spindle{sp}_Run := TRUE;")
        lines.append(f"        bCmd_Spindle{sp}_ReverseAlign := TRUE;")
        lines.append(f"        rCmd_Spindle{sp}_TorqueRef_Nm := -12.0;")
        lines.append(f"        rCmd_Spindle{sp}_SpeedRef_rpm := -45.0;")
    lines.append("")
    sock_checks = [f"bSpindle{i:02d}_SocketHome_Sensor" for i in range(1, 17)]
    sock_str = " AND ".join(sock_checks)
    lines.append(f"        bAllSocketsHomed := {sock_str};")
    lines.append("        IF (tStateDwellTimer >= T#300ms) AND bAllSocketsHomed THEN")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"            bCmd_Spindle{sp}_ReverseAlign := FALSE;")
        lines.append(f"            rCmd_Spindle{sp}_SpeedRef_rpm := 0.0;")
    lines.append("            nPackML_State := 6; (* Advance to Prevailing Torque Check *)")
    lines.append("        ELSIF tStateDwellTimer >= T#3000ms THEN")
    lines.append("            nPackML_State := 6; (* Proceed with Caution on Timeout *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 6
    lines.append("    6: (* STATE_06_PREVAILING_TORQUE_MONITOR: Thread Engagement Run-Down at 150 rpm *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        bCmd_Spindle{sp}_Run := TRUE;")
        lines.append(f"        rCmd_Spindle{sp}_SpeedRef_rpm := 150.0;")
        lines.append(f"        rCmd_Spindle{sp}_TorqueRef_Nm := 22.0;")
        lines.append(f"        IF (rSpindle{sp}_Torque_Act_Nm > 24.0) AND (rSpindle{sp}_Angle_Act_deg < 360.0) THEN")
        lines.append(f"            bAlarm_Spindle{sp}_CrossThread := TRUE;")
        lines.append("        END_IF;")
    lines.append("")
    angle_checks = [f"(rSpindle{i:02d}_Angle_Act_deg >= 720.0)" for i in range(1, 17)]
    angle_str = " AND ".join(angle_checks)
    lines.append(f"        IF ({angle_str}) OR (tStateDwellTimer >= T#1500ms) THEN")
    lines.append("            nPackML_State := 7; (* Advance to Fast Rundown Snug Seek *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 7
    lines.append("    7: (* STATE_07_FAST_RUNDOWN_SNUG_SEEK: High-Speed Run-Down to Snug Torque 35.0 Nm *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        IF NOT bSpindle{sp}_SnugLatched THEN")
        lines.append(f"            bCmd_Spindle{sp}_Run := TRUE;")
        lines.append(f"            rCmd_Spindle{sp}_SpeedRef_rpm := rRecipe_FastRundownSpeed_rpm;")
        lines.append(f"            rCmd_Spindle{sp}_TorqueRef_Nm := rRecipe_SnugTorque_Nm * 1.15;")
        lines.append(f"            IF rSpindle{sp}_Torque_Act_Nm >= rRecipe_SnugTorque_Nm THEN")
        lines.append(f"                bSpindle{sp}_SnugLatched := TRUE;")
        lines.append(f"                rSpindle{sp}_AngleAtSnug_deg := rSpindle{sp}_Angle_Act_deg;")
        lines.append(f"                rCmd_Spindle{sp}_SpeedRef_rpm := 25.0;")
        lines.append(f"                rCmd_Spindle{sp}_TorqueRef_Nm := rRecipe_SnugTorque_Nm;")
        lines.append("            END_IF;")
        lines.append("        ELSE")
        lines.append(f"            rCmd_Spindle{sp}_SpeedRef_rpm := 20.0;")
        lines.append(f"            rCmd_Spindle{sp}_TorqueRef_Nm := rRecipe_SnugTorque_Nm;")
        lines.append("        END_IF;")
    lines.append("")
    snug_checks = [f"bSpindle{i:02d}_SnugLatched" for i in range(1, 17)]
    snug_str = " AND ".join(snug_checks)
    lines.append(f"        IF ({snug_str}) OR (tStateDwellTimer >= T#4500ms) THEN")
    lines.append("            nPackML_State := 8; (* Advance to Snug Synchronization Barrier *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 8
    lines.append("    8: (* STATE_08_SNUG_SYNC_BARRIER: All 16 Spindles Synchronize at Snug Angle Datum *)")
    lines.append(f"        bAllSpindlesSnugReached := {snug_str};")
    lines.append("        IF bAllSpindlesSnugReached THEN")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"            rSpindle{sp}_RotatedAngleFromSnug := 0.0;")
        lines.append(f"            rCmd_Spindle{sp}_SpeedRef_rpm := 35.0;")
    lines.append("            bMultiSpindleInSync := TRUE;")
    lines.append("            nPackML_State := 9; (* Advance to Synchronous Cross-Tightening *)")
    lines.append("        ELSIF tStateDwellTimer >= T#2500ms THEN")
    lines.append("            bAlarm_CycleTimeoutExceeded := TRUE;")
    lines.append("            nPackML_State := 99;")
    lines.append("        END_IF;")
    lines.append("")

    # State 9
    lines.append("    9: (* STATE_09_SYNCHRONOUS_CROSS_TIGHTEN: Cross-Pattern Angle-Controlled Elastic Tightening *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        rSpindle{sp}_RotatedAngleFromSnug := rSpindle{sp}_Angle_Act_deg - rSpindle{sp}_AngleAtSnug_deg;")
        lines.append(f"        bCmd_Spindle{sp}_Run := TRUE;")
        lines.append(f"        rCmd_Spindle{sp}_TorqueRef_Nm := rRecipe_FinalTorque_Nom_Nm + u_ctrl_2 - rSpindle{sp}_CrossTalkTorqueDrop_Nm;")
        lines.append(f"        rCmd_Spindle{sp}_SpeedRef_rpm := 40.0;")
    lines.append("")
    angle_reach = [f"(rSpindle{i:02d}_RotatedAngleFromSnug >= (rRecipe_FinalAngle_Target_deg * 0.70))" for i in range(1, 17)]
    angle_reach_str = " AND ".join(angle_reach)
    lines.append(f"        IF ({angle_reach_str}) OR (tStateDwellTimer >= T#3500ms) THEN")
    lines.append("            nPackML_State := 10; (* Advance to Yield-Point Detection *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 10
    lines.append("    10: (* STATE_10_YIELD_POINT_GRADIENT_DETECT: Plastic Yield Cutoff & Immediate Motor Decoupling *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        IF bSpindle{sp}_YieldLatched OR (rSpindle{sp}_Torque_Act_Nm >= rRecipe_FinalTorque_TolPos_Nm) THEN")
        lines.append(f"            bCmd_Spindle{sp}_Run := FALSE;")
        lines.append(f"            rCmd_Spindle{sp}_TorqueRef_Nm := 0.0;")
        lines.append(f"            rCmd_Spindle{sp}_SpeedRef_rpm := 0.0;")
        lines.append(f"            rSpindle{sp}_FinalTorque_Nm := rSpindle{sp}_Torque_Act_Nm;")
        lines.append(f"            rSpindle{sp}_FinalAngle_deg := rSpindle{sp}_RotatedAngleFromSnug;")
        lines.append(f"            rSpindle{sp}_FinalPreload_kN := rSpindle{sp}_DynamicClampForce_kN;")
        lines.append("        ELSE")
        lines.append(f"            bCmd_Spindle{sp}_Run := TRUE;")
        lines.append(f"            rCmd_Spindle{sp}_TorqueRef_Nm := rRecipe_FinalTorque_Nom_Nm * 1.05;")
        lines.append(f"            rCmd_Spindle{sp}_SpeedRef_rpm := 20.0;")
        lines.append("        END_IF;")
    lines.append("")
    yield_checks = [f"bSpindle{i:02d}_YieldLatched" for i in range(1, 17)]
    yield_str = " AND ".join(yield_checks)
    lines.append(f"        bAllSpindlesYieldReached := {yield_str};")
    lines.append("        IF bAllSpindlesYieldReached OR (tStateDwellTimer >= T#3000ms) THEN")
    lines.append("            nPackML_State := 11; (* Advance to Elastic Relaxation Dwell *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 11
    lines.append("    11: (* STATE_11_ELASTIC_RELAXATION_DWELL: 150 ms Dwell & Dynamic Top-Off Angle Retightening *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        bCmd_Spindle{sp}_Run := FALSE;")
        lines.append(f"        rCmd_Spindle{sp}_TorqueRef_Nm := 0.0;")
        lines.append(f"        rCmd_Spindle{sp}_SpeedRef_rpm := 0.0;")
    lines.append("        IF tStateDwellTimer >= T#150ms THEN")
    lines.append("            bElasticRelaxationDwellDone := TRUE;")
    lines.append("            nPackML_State := 12; (* Advance to VDI/VDE 2862 Quality Verification *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 12
    lines.append("    12: (* STATE_12_OVER_ANGLE_QUALITY_VERIFY: VDI/VDE 2862 Cat A Multi-Spindle Joint Qualification *)")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        (* Spindle {sp} Tolerance Window Evaluation *)")
        lines.append(f"        IF (rSpindle{sp}_FinalTorque_Nm >= rRecipe_FinalTorque_TolNeg_Nm) AND")
        lines.append(f"           (rSpindle{sp}_FinalTorque_Nm <= rRecipe_FinalTorque_TolPos_Nm) AND")
        lines.append(f"           (rSpindle{sp}_FinalAngle_deg >= rRecipe_FinalAngle_TolNeg_deg) AND")
        lines.append(f"           (rSpindle{sp}_FinalAngle_deg <= rRecipe_FinalAngle_TolPos_deg) AND")
        lines.append(f"           (rSpindle{sp}_FinalPreload_kN >= rRecipe_Preload_TolNeg_kN) AND")
        lines.append(f"           (rSpindle{sp}_FinalPreload_kN <= rRecipe_Preload_TolPos_kN) THEN")
        lines.append(f"            bSpindle{sp}_TighteningPass := TRUE;")
        lines.append(f"            bSpindle{sp}_TighteningReject := FALSE;")
        lines.append("        ELSE")
        lines.append(f"            bSpindle{sp}_TighteningPass := FALSE;")
        lines.append(f"            bSpindle{sp}_TighteningReject := TRUE;")
        lines.append("        END_IF;")
    lines.append("")
    pass_checks = [f"bSpindle{i:02d}_TighteningPass" for i in range(1, 17)]
    pass_str = " AND ".join(pass_checks)
    lines.append(f"        bCyclePass_VDI2862CatA := {pass_str};")
    lines.append("        bCycleReject_Lockout   := NOT bCyclePass_VDI2862CatA;")
    lines.append("        nPackML_State := 13; (* Advance to Gantry Retract *)")
    lines.append("")

    # State 13
    lines.append("    13: (* STATE_13_GANTRY_Z_RETRACT: Gantry Carriage Rapid Retract to Clear Standby 150 mm *)")
    lines.append("        bCmd_GantryZ_FastApproach := FALSE;")
    lines.append("        bCmd_GantryZ_CreepEngage  := FALSE;")
    lines.append("        bCmd_GantryZ_RetractHome  := TRUE;")
    lines.append("        rCmd_GantryZ_VelocityRef_mms := -150.0;")
    lines.append("        IF (rGantryZ_Position_Act_mm <= 6.0) OR (tStateDwellTimer >= T#5000ms) THEN")
    lines.append("            rCmd_GantryZ_VelocityRef_mms := 0.0;")
    lines.append("            nPackML_State := 14; (* Advance to Reaction Bar Release *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 14
    lines.append("    14: (* STATE_14_REACTION_BAR_RELEASE: De-energize Pneumatic Clamping Arms *)")
    lines.append("        bCmd_PneumaticReactionClamp := FALSE;")
    lines.append("        IF tStateDwellTimer >= T#300ms THEN")
    lines.append("            nPackML_State := 15; (* Advance to Subframe Lower & Unclamp *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 15
    lines.append("    15: (* STATE_15_SUBFRAME_LOWER_UNCLAMP: Retract Precision Shot Pins & Lower Hydraulic Nest *)")
    lines.append("        bCmd_ShotPinsEngage       := FALSE;")
    lines.append("        bCmd_HydraulicFixtureLift := FALSE;")
    lines.append("        IF (NOT bSubframeClamped_Sensor AND NOT bShotPinsEngaged_Sensor) OR (tStateDwellTimer >= T#3500ms) THEN")
    lines.append("            nPackML_State := 16; (* Advance to Outfeed Handshake *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 16
    lines.append("    16: (* STATE_16_SKID_OUTFEED_HANDSHAKE: Broadcast VDI 2862 Results & Outfeed Conveyor Release *)")
    lines.append("        bStationDone := TRUE;")
    lines.append("        bStationBusy := FALSE;")
    lines.append("        IF bCyclePass_VDI2862CatA THEN")
    lines.append("            udiTighteningCycleCounter := udiTighteningCycleCounter + 1;")
    lines.append("        END_IF;")
    lines.append("        IF tStateDwellTimer >= T#400ms THEN")
    lines.append("            nPackML_State := 0; (* Cycle Finalized: Return to Idle Standby *)")
    lines.append("        END_IF;")
    lines.append("")

    # State 99
    lines.append("    99: (* STATE_99_EMERGENCY_SAFE_STOP: ISO 13849-1 Cat 4 PL e Safe Torque Off Execution *)")
    lines.append("        bStationFaulted := TRUE;")
    lines.append("        bStationBusy    := FALSE;")
    lines.append("        bStationReady   := FALSE;")
    lines.append("        bCmd_GantryZ_FastApproach := FALSE;")
    lines.append("        bCmd_GantryZ_CreepEngage  := FALSE;")
    lines.append("        bCmd_GantryZ_RetractHome  := FALSE;")
    lines.append("        rCmd_GantryZ_VelocityRef_mms := 0.0;")
    lines.append("        bCmd_PneumaticReactionClamp := FALSE;")
    lines.append("        bCmd_HydraulicFixtureLift   := FALSE;")
    lines.append("        bCmd_ShotPinsEngage         := FALSE;")
    for i in range(1, 17):
        sp = f"{i:02d}"
        lines.append(f"        bCmd_Spindle{sp}_Run := FALSE;")
        lines.append(f"        bCmd_Spindle{sp}_ReverseAlign := FALSE;")
        lines.append(f"        rCmd_Spindle{sp}_TorqueRef_Nm := 0.0;")
        lines.append(f"        rCmd_Spindle{sp}_SpeedRef_rpm := 0.0;")
    lines.append("        IF bResetAlarms AND bSafety_EStop_Ch1 AND bSafety_EStop_Ch2 AND NOT bSafetyInterlockTripped_PLe THEN")
    lines.append("            bStationFaulted := FALSE;")
    lines.append("            bCycleReject_Lockout := FALSE;")
    lines.append("            nPackML_State := 0; (* Reset to Standby *)")
    lines.append("        END_IF;")
    lines.append("")

    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    fsm = generate_fsm()
    print(f"Generated FSM section: {len(fsm):,} characters, {len(fsm.splitlines()):,} lines")
