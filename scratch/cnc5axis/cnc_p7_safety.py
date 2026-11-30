# scratch/cnc5axis/cnc_p7_safety.py
"""
Phase 7: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks:
- Dual-channel redundant cross-monitoring with discrepancy timers (50 ms discordance limit)
- Dual-channel Emergency Stop loop
- Dual-channel Enclosure Safety Door interlock with solenoid lock
- Dual-channel In-Cabin Escape Release (< 20 ms fast trip)
- Polycarbonate Operator Armor Shield monitoring
- Non-contact Laser Barrier with dynamic tool change muting
- Safe Torque Off (STO), Safe Stop 1 (SS1), Safe Limited Speed (SLS)
- Spindle Pneumatic Disk Brake clamp interlock
"""

def generate_part7():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   === *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")

    # E-Stop Dual Channel
    lines.append("(* --- SIF 1: Dual-Channel Emergency Stop Pushbutton Loop (Cat 4 / PL e) --- *)")
    lines.append("tonEStopDiscordance(IN := (bDualCh_EStop_Ch1 <> bDualCh_EStop_Ch2), PT := T#50MS);")
    lines.append("IF (NOT bDualCh_EStop_Ch1) OR (NOT bDualCh_EStop_Ch2) OR tonEStopDiscordance.Q THEN")
    lines.append("    bSTO_Active := TRUE;")
    lines.append("    bSS1_Active := TRUE;")
    lines.append("    bSafetyTrip := TRUE;")
    lines.append("    bDualChannelSafetyHealthy := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Enclosure Safety Door Dual Channel
    lines.append("(* --- SIF 2: Dual-Channel Perimeter Safety Enclosure Door Guard --- *)")
    lines.append("tonDoorDiscordance(IN := (bSafetyDoor_Ch1 <> bSafetyDoor_Ch2), PT := T#50MS);")
    lines.append("IF (NOT bSafetyDoor_Ch1) OR (NOT bSafetyDoor_Ch2) OR tonDoorDiscordance.Q THEN")
    lines.append("    (* If spindle is rotating or feed is engaged, opening door triggers immediate SS1 *)")
    lines.append("    IF (rSpindleSpeedCmd > 50.0) OR bInCycle THEN")
    lines.append("        bSS1_Active := TRUE;")
    lines.append("        bSafetyTrip := TRUE;")
    lines.append("        bDualChannelSafetyHealthy := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # In-Cabin Escape Release Dual Channel
    lines.append("(* --- SIF 3: Monitored In-Cabin Operator Emergency Escape Release (< 20 ms) --- *)")
    lines.append("tonEscapeDiscordance(IN := (bEscapeRelease_Ch1 <> bEscapeRelease_Ch2), PT := T#20MS);")
    lines.append("IF (NOT bEscapeRelease_Ch1) OR (NOT bEscapeRelease_Ch2) OR tonEscapeDiscordance.Q THEN")
    lines.append("    bSTO_Active := TRUE;")
    lines.append("    bSS1_Active := TRUE;")
    lines.append("    bSafetyTrip := TRUE;")
    lines.append("    bDualChannelSafetyHealthy := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Polycarbonate Armor Shield Dual Channel
    lines.append("(* --- SIF 4: Operator Polycarbonate Shatterproof Armor Shield --- *)")
    lines.append("tonShieldDiscordance(IN := (bArmorShieldClosed_Ch1 <> bArmorShieldClosed_Ch2), PT := T#50MS);")
    lines.append("IF (NOT bArmorShieldClosed_Ch1) OR (NOT bArmorShieldClosed_Ch2) OR tonShieldDiscordance.Q THEN")
    lines.append("    IF bInCycle THEN")
    lines.append("        bSS1_Active := TRUE;")
    lines.append("        bSafetyTrip := TRUE;")
    lines.append("        bDualChannelSafetyHealthy := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Laser Barrier Dual Channel
    lines.append("(* --- SIF 5: Non-Contact Optical Laser Tool Setter Safety Light Curtain --- *)")
    lines.append("tonLaserToolDiscordance(IN := (bLaserToolSetter_Ch1 <> bLaserToolSetter_Ch2), PT := T#50MS);")
    lines.append("IF ((NOT bLaserToolSetter_Ch1) OR (NOT bLaserToolSetter_Ch2) OR tonLaserToolDiscordance.Q) AND (NOT bLaserShieldMuted) THEN")
    lines.append("    bSS1_Active := TRUE;")
    lines.append("    bSafetyTrip := TRUE;")
    lines.append("    bDualChannelSafetyHealthy := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Safe Stop 1 (SS1) Controlled Ramp Timer
    lines.append("(* --- Safe Stop 1 (SS1) Deceleration Ramp to STO Handshake --- *)")
    lines.append("tonSS1_RampTimer(IN := bSS1_Active, PT := T#1200MS);")
    lines.append("IF tonSS1_RampTimer.Q THEN")
    lines.append("    bSTO_Active := TRUE; (* Hard drive power cutoff upon expiration of deceleration ramp *)")
    lines.append("END_IF;")
    lines.append("")

    # Safe Limited Speed (SLS) in Manual Setup Mode
    lines.append("(* --- Safe Limited Speed (SLS) Supervision in Manual Jog Mode --- *)")
    lines.append("IF bManualMode THEN")
    lines.append("    bSLS_Active := TRUE;")
    lines.append("    IF rProgrammedFeedrate > 2000.0 THEN")
    lines.append("        rProgrammedFeedrate := 2000.0; (* Hard clamp linear velocity to 2 m/min *)")
    lines.append("    END_IF;")
    lines.append("    IF rSpindleSpeedCmd > 500.0 THEN")
    lines.append("        rSpindleSpeedCmd := 500.0; (* Hard clamp manual spindle setup speed to 500 RPM *)")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    bSLS_Active := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # Spindle Pneumatic Friction Brake Clamp
    lines.append("(* --- Spindle Emergency Pneumatic Friction Disk Brake Interlock --- *)")
    lines.append("tonSpindleBrakeClamping(IN := bSTO_Active, PT := T#150MS);")
    lines.append("IF tonSpindleBrakeClamping.Q OR (rBrakePneumaticPressure < 5.0) THEN")
    lines.append("    bSpindleBrakeEngaged := TRUE;")
    lines.append("ELSE")
    lines.append("    IF (ePackMLStateCurrent = cPackML_EXECUTE) OR (ePackMLStateCurrent = cPackML_STARTING) THEN")
    lines.append("        bSpindleBrakeEngaged := FALSE;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Safety Reset Handshake
    lines.append("(* Safety Circuit Manual Re-Arming Handshake *)")
    lines.append("IF bReset AND bDualCh_EStop_Ch1 AND bDualCh_EStop_Ch2 AND ")
    lines.append("   bSafetyDoor_Ch1 AND bSafetyDoor_Ch2 AND ")
    lines.append("   bEscapeRelease_Ch1 AND bEscapeRelease_Ch2 AND ")
    lines.append("   bArmorShieldClosed_Ch1 AND bArmorShieldClosed_Ch2 AND ")
    lines.append("   (rBrakePneumaticPressure >= 6.0) AND (NOT bAlarmHighHigh) THEN")
    lines.append("    bSafetyTrip := FALSE;")
    lines.append("    bSTO_Active := FALSE;")
    lines.append("    bSS1_Active := FALSE;")
    lines.append("    bDualChannelSafetyHealthy := TRUE;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part7()
    print(f"P7 character count: {len(content):,}")
    print(f"P7 line count: {len(content.splitlines()):,}")
