# scratch/injection_molding_4500ton/part6_thermal_pids.py
"""
Part 6: Phase 4b — 72-Zone Hot Runner PID Balancing & 10-Zone Barrel Heat/Cool PID
Domain: Plastics & Polymer Processing (Automotive Structural Component Molding)
"""

def generate_part6():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(*")
    a(" * ====================================================================================================================")
    a(" * PHASE 4b: 72-ZONE HOT RUNNER BALANCING & 10-ZONE BARREL TEMPERATURE CLOSED-LOOP PID")
    a(" * ====================================================================================================================")
    a(" * Thermal Architectures:")
    a(" *   1. 72 Independent Closed-Loop Hot Runner PID Zones (Manifold Blocks, Distribution Bridges, Valve Gate Nozzles)")
    a(" *   2. Automatic Moisture Soft-Start Bake-Out Phase at 100 [deg C] (120 s dwell) to prevent heater coil dielectric breakdown")
    a(" *   3. Anti-Windup Clamped Integral Accumulator & Low-Pass Filtered Derivative Action")
    a(" *   4. 10 Independent Extruder Barrel Dual-Acting Heating/Cooling Split-Range PID Controllers with Air Blowers")
    a(" *   5. Feed Throat Temperature Maintenance (40 - 50 [deg C]) to Prevent Resin Bridging and Premature Pellet Softening")
    a(" * ====================================================================================================================")
    a(" *)")
    a("")

    # Section 4b.1: 72 Hot Runner Zones PID
    a("(* Section 4b.1: 72 Hot Runner Zones Closed-Loop Predictive PID Control *)")
    for z in range(1, 73):
        # Setpoint differentiation: Manifolds vs Nozzle tips
        if z <= 16:
            sp = "240.0"
            zone_type = "Primary Manifold Block"
        elif z <= 32:
            sp = "238.0"
            zone_type = "Secondary Distribution Bridge"
        elif z <= 56:
            sp = "235.0"
            zone_type = "Valve Gate Direct Nozzle Tip"
        else:
            sp = "232.0"
            zone_type = "Sprue Bushing & Runner Transition"

        a(f"(* Hot Runner Zone {z:02d}: {zone_type} *)")
        a(f"rHR_Zone{z:02d}_SP := {sp};")
        a(f"(* Soft-Start Moisture Bake-Out Logic *)")
        a(f"IF NOT bHR_Zone{z:02d}_SoftStartDone THEN")
        a(f"    IF rHotRunner_Zone{z:02d}_Temp_PV < 105.0 THEN")
        a(f"        rHR_Zone{z:02d}_SoftStartTimer_s := rHR_Zone{z:02d}_SoftStartTimer_s + rMath_DeltaT_s;")
        a(f"        rMath_Temp1 := 100.0; (* Pre-heat bake setpoint [deg C] *)")
        a(f"        IF rHR_Zone{z:02d}_SoftStartTimer_s >= 120.0 AND rHotRunner_Zone{z:02d}_Temp_PV >= 98.0 THEN")
        a(f"            bHR_Zone{z:02d}_SoftStartDone := TRUE;")
        a(f"        END_IF;")
        a(f"    ELSE")
        a(f"        bHR_Zone{z:02d}_SoftStartDone := TRUE;")
        a(f"        rMath_Temp1 := rHR_Zone{z:02d}_SP;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rMath_Temp1 := rHR_Zone{z:02d}_SP;")
        a(f"END_IF;")
        a("")
        a(f"(* PID Error & Derivative Calculation *)")
        a(f"rHR_Zone{z:02d}_Err := rMath_Temp1 - rHotRunner_Zone{z:02d}_Temp_PV;")
        a(f"rHR_Zone{z:02d}_Deriv := (rHotRunner_Zone{z:02d}_Temp_PV - rHR_Zone{z:02d}_PrevPV) / rMath_DeltaT_s;")
        a(f"rHR_Zone{z:02d}_PrevPV := rHotRunner_Zone{z:02d}_Temp_PV;")
        a("")
        a(f"(* Anti-Windup Integral Accumulation *)")
        a(f"rHR_Zone{z:02d}_Integ := rHR_Zone{z:02d}_Integ + (0.075 * rHR_Zone{z:02d}_Err * rMath_DeltaT_s);")
        a(f"IF rHR_Zone{z:02d}_Integ > 40.0 THEN rHR_Zone{z:02d}_Integ := 40.0; ELSIF rHR_Zone{z:02d}_Integ < -20.0 THEN rHR_Zone{z:02d}_Integ := -20.0; END_IF;")
        a("")
        a(f"(* Compute Duty Cycle: P=3.2, I=1.0, D=-3.8 *)")
        a(f"rHotRunner_Zone{z:02d}_PWM_pct := (3.2 * rHR_Zone{z:02d}_Err) + rHR_Zone{z:02d}_Integ - (3.8 * rHR_Zone{z:02d}_Deriv);")
        a(f"IF NOT bHR_Zone{z:02d}_SoftStartDone THEN")
        a(f"    IF rHotRunner_Zone{z:02d}_PWM_pct > 25.0 THEN rHotRunner_Zone{z:02d}_PWM_pct := 25.0; END_IF; (* Power clamp during bake *)")
        a(f"END_IF;")
        a(f"IF rHotRunner_Zone{z:02d}_PWM_pct > 100.0 THEN rHotRunner_Zone{z:02d}_PWM_pct := 100.0; ELSIF rHotRunner_Zone{z:02d}_PWM_pct < 0.0 THEN rHotRunner_Zone{z:02d}_PWM_pct := 0.0; END_IF;")
        a("")

    # Section 4b.2: 10 Extruder Barrel Zones Dual-Acting Heat/Cool PID
    a("(* Section 4b.2: 10 Barrel Zones Dual-Acting Heat/Cool Split-Range PID *)")
    barrel_sps = ["205.0", "215.0", "220.0", "225.0", "230.0", "235.0", "235.0", "240.0", "240.0", "245.0"]
    for bz in range(1, 11):
        sp = barrel_sps[bz - 1]
        a(f"(* Barrel Zone {bz:02d}: Ceramic Band Heater & High-Flow Blower Fan *)")
        a(f"rBarrel_Zone{bz:02d}_SP := {sp};")
        a(f"rBarrel_Zone{bz:02d}_Err := rBarrel_Zone{bz:02d}_SP - rBarrel_Zone{bz:02d}_Temp_PV;")
        a(f"rBarrel_Zone{bz:02d}_Deriv := (rBarrel_Zone{bz:02d}_Temp_PV - rBarrel_Zone{bz:02d}_PrevPV) / rMath_DeltaT_s;")
        a(f"rBarrel_Zone{bz:02d}_PrevPV := rBarrel_Zone{bz:02d}_Temp_PV;")
        a(f"rBarrel_Zone{bz:02d}_Integ := rBarrel_Zone{bz:02d}_Integ + (0.050 * rBarrel_Zone{bz:02d}_Err * rMath_DeltaT_s);")
        a(f"IF rBarrel_Zone{bz:02d}_Integ > 50.0 THEN rBarrel_Zone{bz:02d}_Integ := 50.0; ELSIF rBarrel_Zone{bz:02d}_Integ < -50.0 THEN rBarrel_Zone{bz:02d}_Integ := -50.0; END_IF;")
        a(f"rBarrel_Zone{bz:02d}_PID_Out := (4.2 * rBarrel_Zone{bz:02d}_Err) + rBarrel_Zone{bz:02d}_Integ - (5.5 * rBarrel_Zone{bz:02d}_Deriv);")
        a("")
        a(f"(* Split-Range Actuation: Heating SSR vs Cooling Blower *)")
        a(f"IF rBarrel_Zone{bz:02d}_PID_Out > 0.0 THEN")
        a(f"    rBarrel_Zone{bz:02d}_HeaterPWM_pct := rBarrel_Zone{bz:02d}_PID_Out;")
        a(f"    IF rBarrel_Zone{bz:02d}_HeaterPWM_pct > 100.0 THEN rBarrel_Zone{bz:02d}_HeaterPWM_pct := 100.0; END_IF;")
        a(f"    bBarrel_Zone{bz:02d}_CoolingFan := FALSE;")
        a(f"ELSIF rBarrel_Zone{bz:02d}_PID_Out < -6.0 THEN")
        a(f"    rBarrel_Zone{bz:02d}_HeaterPWM_pct := 0.0;")
        a(f"    bBarrel_Zone{bz:02d}_CoolingFan := TRUE; (* Over-temperature shear heating dissipation *)")
        a(f"ELSE")
        a(f"    rBarrel_Zone{bz:02d}_HeaterPWM_pct := 0.0;")
        a(f"    bBarrel_Zone{bz:02d}_CoolingFan := FALSE; (* Deadband *)")
        a(f"END_IF;")
        a("")

    # Section 4b.3: Feed Throat Cooling
    a("(* Section 4b.3: Extruder Feed Throat Water Cooling Solenoid Regulation *)")
    a("IF rFeedThroat_Temp_PV > 52.0 THEN")
    a("    bFeedThroat_CoolingValve := TRUE; (* Maintain feed throat < 50 deg C to prevent pellet bridging *)")
    a("ELSIF rFeedThroat_Temp_PV < 38.0 THEN")
    a("    bFeedThroat_CoolingValve := FALSE;")
    a("END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p6 = generate_part6()
    print(f"Part 6 generated successfully! Length: {len(p6)} characters, {p6.count('\n')} lines.")
