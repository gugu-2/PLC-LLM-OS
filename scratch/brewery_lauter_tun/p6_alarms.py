# scratch/brewery_lauter_tun/p6_alarms.py
"""
Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms with Deadband Hysteresis,
         ON/OFF Debounce Timers, Latching & Priority Escalation
System: Commercial Brewery Automated 12-Meter Lauter Tun
Covers 24 brewery-specific alarms (dP, Sparge 78 C, Turbidity, Flow, Grant Level,
Rake Torque, Hydraulic HPU, Rake Clearance, Extract Yield, Auger Current, TMR Degradation).
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS, DEBOUNCE & PRIORITY ESCALATION           *)")
    a("(* ==================================================================================================================== *)")
    a("")

    alarm_specs = [
        ("Alm01_DiffPress_H", "rVotedDiffPress_Mbar >= rSP_Alm01_DiffPress_H", "rVotedDiffPress_Mbar <= (rSP_Alm01_DiffPress_H - rDB_Alm01_DiffPress_H)", "False Bottom dP High [mbar]"),
        ("Alm02_DiffPress_HH", "rVotedDiffPress_Mbar >= rSP_Alm02_DiffPress_HH", "rVotedDiffPress_Mbar <= (rSP_Alm02_DiffPress_HH - rDB_Alm02_DiffPress_HH)", "False Bottom dP High-High [mbar]"),
        ("Alm03_DiffPress_Collapse", "rVotedDiffPress_Mbar >= rSP_Alm03_DiffPress_Collapse", "rVotedDiffPress_Mbar <= (rSP_Alm03_DiffPress_Collapse - rDB_Alm03_DiffPress_Collapse)", "False Bottom Screen Collapse Imminent [mbar]"),
        ("Alm04_DiffPress_RadialImbal", "rChannelingIndex >= rSP_Alm04_DiffPress_RadialImbal", "rChannelingIndex <= (rSP_Alm04_DiffPress_RadialImbal - rDB_Alm04_DiffPress_RadialImbal)", "Radial Zone dP Channeling Imbalance [mbar]"),
        ("Alm05_SpargeTemp_H", "(iPackMLState = 5) AND (rVotedSpargeTemp_DegC >= rSP_Alm05_SpargeTemp_H)", "rVotedSpargeTemp_DegC <= (rSP_Alm05_SpargeTemp_H - rDB_Alm05_SpargeTemp_H)", "Sparge Water Temp High (>79.5 C Tannin Risk) [deg C]"),
        ("Alm06_SpargeTemp_HH", "(iPackMLState = 5) AND (rVotedSpargeTemp_DegC >= rSP_Alm06_SpargeTemp_HH)", "rVotedSpargeTemp_DegC <= (rSP_Alm06_SpargeTemp_HH - rDB_Alm06_SpargeTemp_HH)", "Sparge Water Temp High-High (>82.0 C Alpha-Amylase Denature) [deg C]"),
        ("Alm07_SpargeTemp_L", "(iPackMLState = 5) AND (iLauterSubPhase >= 6) AND (rVotedSpargeTemp_DegC <= rSP_Alm07_SpargeTemp_L)", "rVotedSpargeTemp_DegC >= (rSP_Alm07_SpargeTemp_L + rDB_Alm07_SpargeTemp_L)", "Sparge Water Temp Low (<76.0 C Viscosity Penalty) [deg C]"),
        ("Alm08_SpargeTemp_LL", "(iPackMLState = 5) AND (iLauterSubPhase >= 6) AND (rVotedSpargeTemp_DegC <= rSP_Alm08_SpargeTemp_LL)", "rVotedSpargeTemp_DegC >= (rSP_Alm08_SpargeTemp_LL + rDB_Alm08_SpargeTemp_LL)", "Sparge Water Temp Low-Low (<72.0 C) [deg C]"),
        ("Alm09_Turbidity_H", "(iPackMLState = 5) AND bCmdKettleWortRouteActive AND (rVotedTurbidity_EBC >= rSP_Alm09_Turbidity_H)", "rVotedTurbidity_EBC <= (rSP_Alm09_Turbidity_H - rDB_Alm09_Turbidity_H)", "Kettle-Bound Wort Turbidity High [EBC]"),
        ("Alm10_Turbidity_HH", "(iPackMLState = 5) AND bCmdKettleWortRouteActive AND (rVotedTurbidity_EBC >= rSP_Alm10_Turbidity_HH)", "rVotedTurbidity_EBC <= (rSP_Alm10_Turbidity_HH - rDB_Alm10_Turbidity_HH)", "Kettle-Bound Wort Turbidity High-High [EBC]"),
        ("Alm11_RunoffFlow_L", "(iPackMLState = 5) AND (iLauterSubPhase >= 5) AND (iLauterSubPhase <= 8) AND (rVotedRunoffFlow_HLH <= rSP_Alm11_RunoffFlow_L)", "rVotedRunoffFlow_HLH >= (rSP_Alm11_RunoffFlow_L + rDB_Alm11_RunoffFlow_L)", "Wort Run-Off Flow Stuck-Mash Low [hL/h]"),
        ("Alm12_RunoffFlow_HH", "rVotedRunoffFlow_HLH >= rSP_Alm12_RunoffFlow_HH", "rVotedRunoffFlow_HLH <= (rSP_Alm12_RunoffFlow_HH - rDB_Alm12_RunoffFlow_HH)", "Wort Run-Off Flow High-High Cavitation [hL/h]"),
        ("Alm13_GrantLevel_L", "(iPackMLState = 5) AND (iLauterSubPhase >= 4) AND (iLauterSubPhase <= 8) AND (rLevelGrantVessel_Pct <= rSP_Alm13_GrantLevel_L)", "rLevelGrantVessel_Pct >= (rSP_Alm13_GrantLevel_L + rDB_Alm13_GrantLevel_L)", "Wort Grant Vessel Level Low [%]"),
        ("Alm14_GrantLevel_HH", "rLevelGrantVessel_Pct >= rSP_Alm14_GrantLevel_HH", "rLevelGrantVessel_Pct <= (rSP_Alm14_GrantLevel_HH - rDB_Alm14_GrantLevel_HH)", "Wort Grant Vessel Overflow High-High [%]"),
        ("Alm15_RakeTorque_H", "rRakeDriveTorque_Nm >= rSP_Alm15_RakeTorque_H", "rRakeDriveTorque_Nm <= (rSP_Alm15_RakeTorque_H - rDB_Alm15_RakeTorque_H)", "Rotary Rake Drive Torque High [Nm]"),
        ("Alm16_RakeTorque_HH", "rRakeDriveTorque_Nm >= rSP_Alm16_RakeTorque_HH", "rRakeDriveTorque_Nm <= (rSP_Alm16_RakeTorque_HH - rDB_Alm16_RakeTorque_HH)", "Rotary Rake Drive Torque High-High Shear Pin Protection [Nm]"),
        ("Alm17_HydPressure_L", "bCmdHydHPU_PumpEnable AND (rHydHPU_Pressure_Bar <= rSP_Alm17_HydPressure_L)", "rHydHPU_Pressure_Bar >= (rSP_Alm17_HydPressure_L + rDB_Alm17_HydPressure_L)", "Hydraulic Rake Lifting HPU Pressure Low [bar]"),
        ("Alm18_HydOilTemp_H", "rHydHPU_OilTemp_DegC >= rSP_Alm18_HydOilTemp_H", "rHydHPU_OilTemp_DegC <= (rSP_Alm18_HydOilTemp_H - rDB_Alm18_HydOilTemp_H)", "Hydraulic Power Unit Oil Temperature High [deg C]"),
        ("Alm19_RakeClearance_LL", "rVotedRakeHeight_Mm <= rSP_Alm19_RakeClearance_LL", "rVotedRakeHeight_Mm >= (rSP_Alm19_RakeClearance_LL + rDB_Alm19_RakeClearance_LL)", "Rake Blade Sieve Clearance Low-Low Screen Strike Risk [mm]"),
        ("Alm20_SpargePress_L", "(iPackMLState = 5) AND (iLauterSubPhase >= 6) AND (iLauterSubPhase <= 8) AND (rPressSpargeHeader_Bar <= rSP_Alm20_SpargePress_L)", "rPressSpargeHeader_Bar >= (rSP_Alm20_SpargePress_L + rDB_Alm20_SpargePress_L)", "Sparging Header Pressure Low [bar]"),
        ("Alm21_BedTemp_L", "(iPackMLState = 5) AND (rTempMashBed_DegC <= rSP_Alm21_BedTemp_L)", "rTempMashBed_DegC >= (rSP_Alm21_BedTemp_L + rDB_Alm21_BedTemp_L)", "Grain Bed Temperature Low [deg C]"),
        ("Alm22_ExtractYield_L", "(iPackMLState = 5) AND (iLauterSubPhase = 9) AND (rBatchExtractRecovery_Pct <= rSP_Alm22_ExtractYield_L)", "rBatchExtractRecovery_Pct >= (rSP_Alm22_ExtractYield_L + rDB_Alm22_ExtractYield_L)", "Brewhouse Extract Recovery Yield Low [%]"),
        ("Alm23_AugerCurrent_HH", "bCmdSpentGrainAugerRun AND (rSpentGrainAugerCurrent_A >= rSP_Alm23_AugerCurrent_HH)", "rSpentGrainAugerCurrent_A <= (rSP_Alm23_AugerCurrent_HH - rDB_Alm23_AugerCurrent_HH)", "Spent Grain Screw Auger Overcurrent Jam [A]"),
        ("Alm24_TMR_SystemDegraded", "bTMR_DiffPress_Degraded2oo2 OR bTMR_DiffPress_Degraded1oo1 OR bTMR_TempSparge_Degraded2oo2 OR bTMR_TempSparge_Degraded1oo1 OR bTMR_FlowRunoff_Degraded2oo2 OR bTMR_FlowRunoff_Degraded1oo1 OR bTMR_Turbidity_Degraded2oo2 OR bTMR_Turbidity_Degraded1oo1 OR bTMR_RakePos_Degraded2oo2 OR bTMR_RakePos_Degraded1oo1 OR bTMR_RakeSpeed_Degraded2oo2 OR bTMR_RakeSpeed_Degraded1oo1", "NOT (bTMR_DiffPress_Degraded2oo2 OR bTMR_DiffPress_Degraded1oo1 OR bTMR_TempSparge_Degraded2oo2 OR bTMR_TempSparge_Degraded1oo1 OR bTMR_FlowRunoff_Degraded2oo2 OR bTMR_FlowRunoff_Degraded1oo1 OR bTMR_Turbidity_Degraded2oo2 OR bTMR_Turbidity_Degraded1oo1 OR bTMR_RakePos_Degraded2oo2 OR bTMR_RakePos_Degraded1oo1 OR bTMR_RakeSpeed_Degraded2oo2 OR bTMR_RakeSpeed_Degraded1oo1)", "2oo3 TMR Redundancy Degraded [boolean]"),
    ]

    a("bProcessAlarmActive := FALSE;")
    a("bCriticalTripAlarmActive := FALSE;")
    a("")

    for aname, trip_cond, clear_cond, desc in alarm_specs:
        a(f"(* ISA-18.2 {aname}: {desc} *)")
        a(f"IF ({trip_cond}) THEN")
        a(f"    rTmrOn_{aname} := rTmrOn_{aname} + rDtSec;")
        a(f"    rTmrOff_{aname} := 0.0;")
        a(f"    IF (rTmrOn_{aname} >= rDly_{aname}) THEN")
        a(f"        IF NOT bAct_{aname} THEN")
        a(f"            bAck_{aname} := FALSE;")
        a(f"        END_IF;")
        a(f"        bAct_{aname} := TRUE;")
        a(f"        bLatch_{aname} := TRUE;")
        a(f"    END_IF;")
        a(f"ELSIF ({clear_cond}) THEN")
        a(f"    rTmrOff_{aname} := rTmrOff_{aname} + rDtSec;")
        a(f"    rTmrOn_{aname} := 0.0;")
        a(f"    IF (rTmrOff_{aname} >= rDly_{aname}) THEN")
        a(f"        bAct_{aname} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a(f"IF bLauterAlarmAckPB THEN")
        a(f"    bAck_{aname} := TRUE;")
        a(f"END_IF;")
        a(f"IF bLauterResetPB AND NOT bAct_{aname} THEN")
        a(f"    bLatch_{aname} := FALSE;")
        a(f"    bEsc_{aname} := FALSE;")
        a(f"END_IF;")
        a(f"IF bAct_{aname} AND NOT bAck_{aname} AND (rTmrOn_{aname} >= (rDly_{aname} + 15.0)) THEN")
        a(f"    bEsc_{aname} := TRUE; (* Unacknowledged persistence escalates priority *)")
        a(f"END_IF;")
        a(f"IF bAct_{aname} THEN")
        a(f"    bProcessAlarmActive := TRUE;")
        a(f"    IF (iPrio_{aname} = 1) OR bEsc_{aname} THEN")
        a(f"        bCriticalTripAlarmActive := TRUE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)
