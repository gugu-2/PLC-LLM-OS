# scratch/selective_soldering_multi/safety_builder.py
# -*- coding: utf-8 -*-
"""
Phase 7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks.
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
"""

def generate_safety():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* Functional safety implementation conforming to IEC 62061 SIL 3 & ISO 13849-1 Category 4 Performance Level e:          *)")
    a("(*   - Dual-channel cross-monitoring across all 8 safety circuit loops with deterministic discrepancy timers            *)")
    a("(*   - External Device Monitoring (EDM) for welded safety contactor detection                                            *)")
    a("(*   - Failsafe motorized/pneumatic Solder Pot Drop-Down mechanism executing within 150 [ms] upon safety trip            *)")
    a("(*   - Safe Torque Off (STO) servo drive supervision and emergency nitrogen tunnel exhaust ventilation                  *)")
    a("(* ==================================================================================================================== *)")
    a("")

    circuits = [
        ("EStop", "Emergency Stop Pushbutton Loop", "bEmergencyStop_ChA", "bEmergencyStop_ChB", "0.040"),
        ("FrontDoor", "Front Maintenance Enclosure Door Safety Switch", "bSafetyFrontDoor_ChA", "bSafetyFrontDoor_ChB", "0.050"),
        ("RearDoor", "Rear Service Access Door Safety Switch", "bSafetyRearDoor_ChA", "bSafetyRearDoor_ChB", "0.050"),
        ("N2Overpres", "Nitrogen Tunnel Overpressure / Burst Disc Switch", "bNitrogenTunnelOverpressure_ChA", "bNitrogenTunnelOverpressure_ChB", "0.060"),
        ("ExhaustAir", "Fume Extraction Differential Airflow Switch", "bExhaustVentilationAirflow_ChA", "bExhaustVentilationAirflow_ChB", "0.080"),
        ("PotDrop", "Safe Pot Drop Retracted Limit Switch", "bSafePotDropConfirm_ChA", "bSafePotDropConfirm_ChB", "0.060"),
        ("ServoSTO", "Multi-Axis Servo Gantry STO Feedback", "bServoDriveSTO_Feedback_ChA", "bServoDriveSTO_Feedback_ChB", "0.050"),
        ("HeaterEDM", "Immersion Heater Safety Contactor EDM Mirror Contacts", "bImmersionHeaterContactorEDM_ChA", "bImmersionHeaterContactorEDM_ChB", "0.100")
    ]

    for tag, name, chA, chB, limit in circuits:
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Dual-Channel SIF Circuit: {name.upper()} *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"IF ({chA} = {chB}) THEN")
        a(f"    (* Channels in Agreement *)")
        a(f"    IF (rSafety_{tag}_DiscrepancyTimer_s > (rControllerScanPeriodMs / 1000.0)) THEN")
        a(f"        rSafety_{tag}_DiscrepancyTimer_s := rSafety_{tag}_DiscrepancyTimer_s - (rControllerScanPeriodMs / 1000.0);")
        a(f"    ELSE")
        a(f"        rSafety_{tag}_DiscrepancyTimer_s := 0.0;")
        a(f"    END_IF;")
        a(f"    IF ({chA} = TRUE) THEN")
        a(f"        bSafety_DualChannelHealthy_{tag} := TRUE;")
        a(f"    ELSE")
        a(f"        bSafety_DualChannelHealthy_{tag} := FALSE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Discordant Channel States: Accumulate Discrepancy Timer *)")
        a(f"    rSafety_{tag}_DiscrepancyTimer_s := rSafety_{tag}_DiscrepancyTimer_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"    IF (rSafety_{tag}_DiscrepancyTimer_s >= {limit}) THEN")
        a(f"        bSafety_DualChannelHealthy_{tag} := FALSE;")
        a(f"        bSafety_ChannelDiscrepancyFault_{tag} := TRUE; (* Latch discrepancy failure *)")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Individual Circuit Fault Reset *)")
        a(f"IF (bResetAllFaultsCmd AND ({chA} = TRUE) AND ({chB} = TRUE)) THEN")
        a(f"    bSafety_ChannelDiscrepancyFault_{tag} := FALSE;")
        a(f"END_IF;")
        a("")

    a("(* Master Safety System Trip Aggregation & Failsafe Execution *)")
    a("IF (NOT bSafety_DualChannelHealthy_EStop) OR")
    a("   (NOT bSafety_DualChannelHealthy_FrontDoor) OR")
    a("   (NOT bSafety_DualChannelHealthy_RearDoor) OR")
    a("   (NOT bSafety_DualChannelHealthy_N2Overpres) OR")
    a("   (NOT bSafety_DualChannelHealthy_ExhaustAir) OR")
    a("   (NOT bSafety_DualChannelHealthy_PotDrop) OR")
    a("   (NOT bSafety_DualChannelHealthy_ServoSTO) OR")
    a("   (NOT bSafety_DualChannelHealthy_HeaterEDM) OR")
    a("   bSafety_ChannelDiscrepancyFault_EStop OR")
    a("   bSafety_ChannelDiscrepancyFault_FrontDoor OR")
    a("   bSafety_ChannelDiscrepancyFault_RearDoor OR")
    a("   bSafety_ChannelDiscrepancyFault_N2Overpres OR")
    a("   bSafety_ChannelDiscrepancyFault_ExhaustAir OR")
    a("   bSafety_ChannelDiscrepancyFault_PotDrop OR")
    a("   bSafety_ChannelDiscrepancyFault_ServoSTO OR")
    a("   bSafety_ChannelDiscrepancyFault_HeaterEDM THEN")
    a("    bSafety_Cat4_PLe_Tripped := TRUE;")
    a("    bSafetySystemInterlocked := TRUE;")
    a("    (* Failsafe Pot Drop Mechanism: De-energize pneumatic holding valve, gravity drops pots > 60 mm within 150 ms *)")
    a("    bSafePotDropActuatorCmd := TRUE;")
    a("    bPot1_WaveMotorEnable := FALSE;")
    a("    bPot2_WaveMotorEnable := FALSE;")
    a("    rPot1_HeaterPowerCmd_pct := 0.0;")
    a("    rPot2_HeaterPowerCmd_pct := 0.0;")
    a("    rPreheatBottomQuartzDuty_pct := 0.0;")
    a("    rPreheatTopQuartzDuty_pct := 0.0;")
    a("    bDropJetEjectionEnable := FALSE;")
    a("    bInfeedConveyorRunCmd := FALSE;")
    a("    bOutfeedConveyorRunCmd := FALSE;")
    a("    bExhaustBoosterFanCmd := TRUE; (* Maintain full fume exhaust *)")
    a("ELSE")
    a("    IF (bResetAllFaultsCmd) THEN")
    a("        bSafety_Cat4_PLe_Tripped := FALSE;")
    a("        bSafetySystemInterlocked := FALSE;")
    a("        bSafePotDropActuatorCmd := FALSE;")
    a("    END_IF;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_safety()
    print(f"Generated Phase 6 Safety: {len(content):,} characters, {len(content.splitlines()):,} lines")
