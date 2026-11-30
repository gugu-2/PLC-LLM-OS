# scratch/spi_p7_safety.py
"""
Phase 7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e & IEC 62061 SIL 3 Interlocks
System: High-Speed Automated 3D Dual-Projector Moire Fringe Phase-Shifting Solder Paste Inspection (SPI) Machine
Safety Functions:
1. Dual-Channel Protective Hood Enclosure Cover Interlock Switches (< 20 ms discrepancy)
2. Dual-Channel Emergency Stop Circuit Relay Loop (< 20 ms discrepancy)
3. Infeed & Outfeed Conveyor Optical Safety Light Curtains (OSSD1 / OSSD2)
4. External Device Monitoring (EDM) Feedback Verification for Linear Motor Power Contactors
5. SIL 3 Safe Torque Off (STO) & Gantry Fail-Safe Dynamic Mechanical Friction Brake Drop (< 15 ms)
"""

def generate_safety():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS                               *)")
    a("(* ==================================================================================================================== *)")
    a("(* Hardwired dual-channel fail-safe cross-monitoring for machine enclosure cover interlocks, e-stops, conveyor optical  *)")
    a("(* safety light curtains, and linear motor safe torque off (STO) contactor EDM feedback in conformance with EN ISO 13849-1. *)")
    a("(* ==================================================================================================================== *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* SAFETY FUNCTION 1: ENCLOSURE HOOD COVER DUAL-CHANNEL INTERLOCK (Cat 4 / PL e)                                     *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("tonSafetyCoverDiscordance(IN := (bSafetyCoverInterlock_ChA XOR bSafetyCoverInterlock_ChB), PT := T#20MS);")
    a("IF tonSafetyCoverDiscordance.Q THEN")
    a("    bSafetyCover_Fault := TRUE; (* Discordance fault latched: switch contact welding or wiring fault *)")
    a("ELSIF (NOT bSafetyCoverInterlock_ChA) AND (NOT bSafetyCoverInterlock_ChB) AND bResetSystemFaults THEN")
    a("    bSafetyCover_Fault := FALSE;")
    a("END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* SAFETY FUNCTION 2: EMERGENCY STOP PUSHBUTTON DUAL-CHANNEL LOOP (Cat 4 / PL e)                                     *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("tonEStopDiscordance(IN := (bEStopSafetyRelay_ChA XOR bEStopSafetyRelay_ChB), PT := T#20MS);")
    a("IF tonEStopDiscordance.Q THEN")
    a("    bEStop_Fault := TRUE;")
    a("ELSIF (NOT bEStopSafetyRelay_ChA) AND (NOT bEStopSafetyRelay_ChB) AND bResetSystemFaults THEN")
    a("    bEStop_Fault := FALSE;")
    a("END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* SAFETY FUNCTION 3: INFEED CONVEYOR SAFETY LIGHT CURTAIN OSSD CROSS-MONITORING                                      *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("tonInfeedCurtainDiscordance(IN := (bInfeedLightCurtain_OSSD1 XOR bInfeedLightCurtain_OSSD2), PT := T#15MS);")
    a("IF tonInfeedCurtainDiscordance.Q THEN")
    a("    bInfeedCurtain_Fault := TRUE;")
    a("ELSIF bInfeedLightCurtain_OSSD1 AND bInfeedLightCurtain_OSSD2 AND bResetSystemFaults THEN")
    a("    bInfeedCurtain_Fault := FALSE;")
    a("END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* SAFETY FUNCTION 4: OUTFEED CONVEYOR SAFETY LIGHT CURTAIN OSSD CROSS-MONITORING                                     *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("tonOutfeedCurtainDiscordance(IN := (bOutfeedLightCurtain_OSSD1 XOR bOutfeedLightCurtain_OSSD2), PT := T#15MS);")
    a("IF tonOutfeedCurtainDiscordance.Q THEN")
    a("    bOutfeedCurtain_Fault := TRUE;")
    a("ELSIF bOutfeedLightCurtain_OSSD1 AND bOutfeedLightCurtain_OSSD2 AND bResetSystemFaults THEN")
    a("    bOutfeedCurtain_Fault := FALSE;")
    a("END_IF;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* SAFETY FUNCTION 5: EXTERNAL DEVICE MONITORING (EDM) FEEDBACK VERIFICATION                                         *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("tonEDM_FeedbackTimeout(IN := bLinearMotor_SafeTorqueOff AND (NOT bLinearMotor_EDM_Feedback), PT := T#50MS);")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("(* MASTER SAFETY INTERLOCK TRIP & ACTUATOR FAST DISCONNECT LOGIC                                                      *)")
    a("(* ---------------------------------------------------------------------------------------------------------------- *)")
    a("IF (NOT bSafetyCoverInterlock_ChA) OR (NOT bSafetyCoverInterlock_ChB) OR")
    a("   (NOT bEStopSafetyRelay_ChA) OR (NOT bEStopSafetyRelay_ChB) OR")
    a("   (NOT bInfeedLightCurtain_OSSD1) OR (NOT bInfeedLightCurtain_OSSD2) OR")
    a("   (NOT bOutfeedLightCurtain_OSSD1) OR (NOT bOutfeedLightCurtain_OSSD2) OR")
    a("   bSafetyCover_Fault OR bEStop_Fault OR bInfeedCurtain_Fault OR bOutfeedCurtain_Fault OR")
    a("   bManualEStopTripOverride OR tonEDM_FeedbackTimeout.Q THEN")
    a("    (* Immediate Safety Shutdown Action: Trip Safe Torque Off & Drop Friction Brakes *)")
    a("    bLinearMotor_SafeTorqueOff := TRUE;")
    a("    bDynamicMechanicalBrakeDrop := TRUE;")
    a("    bSPI_EmergencyStopEngaged := TRUE;")
    a("    nPackML_CurrentState := 15; (* Force state machine into EMERGENCY_STOP_ABORT *)")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_safety()
    print(f"Generated Safety section: {len(out)} characters, {len(out.splitlines())} lines")
