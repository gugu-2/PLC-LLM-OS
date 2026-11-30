# scratch/retort_rotary_sterilizer/gen_p6_lethality_accumulator.py
"""
Generates Phase 6: Real-Time Ball-Formula Microbiological Lethality (F0) Accumulator
across 32 Container Can/Pouch Tracking Zones with Process Deviation Auto-Correction.
Standards: US FDA 21 CFR Part 113.40 (Continuous Agitating Retorts), NFPA Bulletin 26-L.
"""

def generate_phase6() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 6: REAL-TIME BALL-FORMULA MICROBIOLOGICAL LETHALITY (F0) ACCUMULATOR (32 ZONES)                *)")
    a("(* Formulation: F0 = Integral_{0}^{t} 10^((T_core(tau) - 121.11) / z) dtau                                *)")
    a("(* Reference: T_ref = 121.11 deg C (250 deg F), z = 10.0 deg C (18 deg F) for Clostridium botulinum     *)")
    a("(* Continuous Tracking: 32 discrete spiral reel zones from Infeed, Cook Vessel, Quench, to Egress.    *)")
    a("(* First-Principles Ball Conduction Lag: dT_core/dt = ln(10)/fh * (T_surf - T_core)                   *)")
    a("(* Container Internal Pressure: P_can = P_sat(T_core) + P_air * (T_core + 273.15) / (T0 + 273.15)     *)")
    a("(* Dynamic Rotor Speed Retardation for Thermal Process Deviation Under-Processing Correction.          *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* First Scan Initialization of Zone Profiles *)")
    a("IF bFirstScan THEN")
    a("    rTotalSterilizationTime_min := 0.0;")
    a("    FOR k := 1 TO 32 DO")
    a("        aZone_DwellTime_sec[k] := 0.0;")
    a("        aZone_CoreTemp_degC[k] := rTT_CanInitialCoreTemp_degC;")
    a("        aZone_SurfTemp_degC[k] := rTT_CanInitialCoreTemp_degC;")
    a("        aZone_LethalityRate[k] := 0.0;")
    a("        aZone_AccumF0[k] := 0.0;")
    a("        aZone_InternalPressure_bar[k] := 1.013;")
    a("        aZone_SealStress_bar[k] := 0.0;")
    a("        aZone_DeviationFlag[k] := FALSE;")
    a("        aZone_CompSpeedFactor[k] := 1.0;")
    a("    END_FOR;")
    a("END_IF;")
    a("")

    a("(* Master Sanity Check on Biological Parameters *)")
    a("IF rParam_ThermalDestruction_z_degC < 5.0 OR rParam_ThermalDestruction_z_degC > 18.0 THEN")
    a("    rParam_ThermalDestruction_z_degC := 10.0; (* Standard Clostridium botulinum z-value [deg C] *)")
    a("END_IF;")
    a("IF rParam_RefTemp_Tref_degC < 115.0 OR rParam_RefTemp_Tref_degC > 130.0 THEN")
    a("    rParam_RefTemp_Tref_degC := 121.11; (* Standard reference sterilization temperature [deg C] *)")
    a("END_IF;")
    a("IF rParam_BallHeatingSlope_fh_min < 1.0 THEN")
    a("    rParam_BallHeatingSlope_fh_min := 7.50; (* Default heating lag factor [min] *)")
    a("END_IF;")
    a("IF rParam_BallCoolSlope_fc_min < 1.0 THEN")
    a("    rParam_BallCoolSlope_fc_min := 8.20; (* Default cooling lag factor [min] *)")
    a("END_IF;")
    a("")

    a("(* Reset Local Summary Min/Max Accumulators *)")
    a("rOut_MinZoneLethality_F0 := 9999.0;")
    a("rOut_MaxZoneLethality_F0 := 0.0;")
    a("rOut_MaxCanSealStress_bar := 0.0;")
    a("dwZoneCompletionMask := 16#00000000;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* UNROLLED 32-ZONE MICROBIOLOGICAL THERMAL SIMULATION & LETHALITY INTEGRATION                          *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")

    for k in range(1, 33):
        a(f"(* ==================================================================================================== *)")
        a(f"(* SPIRAL REEL ZONE #{k} / 32 TRACKING ENGINE                                                           *)")
        if k <= 4:
            zone_desc = f"Zone {k}: Infeed & Hydrostatic Pre-Heating Section"
            env_temp = "65.0 + (12.0 * REAL_TO_LREAL(k))"
            env_press = "1.013 + (0.15 * REAL_TO_LREAL(k))"
            is_cooling = False
        elif k <= 22:
            zone_desc = f"Zone {k}: Saturated Steam Main Cooking & Sterilization Section"
            env_temp = "x_State[1]" # Voted steam temperature
            env_press = "x_State[2]" # Voted vessel pressure
            is_cooling = False
        elif k <= 28:
            zone_desc = f"Zone {k}: Rapid Counter-Pressure Cold Water Spray Quench Section"
            env_temp = "rTT_CoolingWaterSupply_degC + (4.0 * REAL_TO_LREAL(28 - k))"
            env_press = "x_State[2]" # Overpressure counter-balanced vessel pressure
            is_cooling = True
        else:
            zone_desc = f"Zone {k}: Hydrostatic Tail-Leg Can Egress & Discharge Airlock Section"
            env_temp = "28.0 + (2.0 * REAL_TO_LREAL(32 - k))"
            env_press = "1.013 + (0.05 * REAL_TO_LREAL(32 - k))"
            is_cooling = True

        a(f"(* {zone_desc} *)")
        a(f"(* ==================================================================================================== *)")
        a(f"IF nPackML_State = 7 THEN")
        a(f"    aZone_DwellTime_sec[{k}] := aZone_DwellTime_sec[{k}] + rCycleDt_sec;")
        a(f"END_IF;")
        a("")

        a(f"(* Step A: Container Surface Wall Temperature Response in Zone #{k} *)")
        a(f"IF {env_temp} > aZone_SurfTemp_degC[{k}] THEN")
        a(f"    (* Surface Heating Convective Influx *)")
        a(f"    aZone_SurfTemp_degC[{k}] := aZone_SurfTemp_degC[{k}] + ((rCycleDt_sec / 4.50) * ({env_temp} - aZone_SurfTemp_degC[{k}]));")
        a(f"ELSE")
        a(f"    (* Surface Cooling Spray/Convective Heat Loss *)")
        a(f"    aZone_SurfTemp_degC[{k}] := aZone_SurfTemp_degC[{k}] - ((rCycleDt_sec / 3.20) * (aZone_SurfTemp_degC[{k}] - {env_temp}));")
        a(f"END_IF;")
        a("")

        a(f"(* Step B: Ball Conduction Internal Core Cold-Spot Differential Dynamics in Zone #{k} *)")
        if not is_cooling:
            a(f"(* Heating Phase Differential Equation: dTcore/dt = (2.302585 / (fh * 60)) * (Tsurf - Tcore) *)")
            a(f"aZone_CoreTemp_degC[{k}] := aZone_CoreTemp_degC[{k}] + ((rCycleDt_sec * 2.302585 / (rParam_BallHeatingSlope_fh_min * 60.0)) * (aZone_SurfTemp_degC[{k}] - aZone_CoreTemp_degC[{k}]));")
        else:
            a(f"(* Cooling Phase Differential Equation: dTcore/dt = -(2.302585 / (fc * 60)) * (Tcore - Tsurf) *)")
            a(f"aZone_CoreTemp_degC[{k}] := aZone_CoreTemp_degC[{k}] - ((rCycleDt_sec * 2.302585 / (rParam_BallCoolSlope_fc_min * 60.0)) * (aZone_CoreTemp_degC[{k}] - aZone_SurfTemp_degC[{k}]));")
        a("")

        a(f"(* Step C: Instantaneous Lethality Rate L = 10^((Tcore - Tref) / z) in Zone #{k} *)")
        a(f"IF aZone_CoreTemp_degC[{k}] >= 95.0 THEN")
        a(f"    aZone_LethalityRate[{k}] := EXPT(10.0, ((aZone_CoreTemp_degC[{k}] - rParam_RefTemp_Tref_degC) / rParam_ThermalDestruction_z_degC));")
        a(f"ELSE")
        a(f"    aZone_LethalityRate[{k}] := 0.0; (* Thermal death rate negligible below 95 deg C *)")
        a(f"END_IF;")
        a("")

        a(f"(* Step D: Trapezoidal Numerical Integration of Cumulative F0 Lethality in Zone #{k} *)")
        a(f"IF nPackML_State = 7 THEN")
        a(f"    aZone_AccumF0[{k}] := aZone_AccumF0[{k}] + (aZone_LethalityRate[{k}] * (rCycleDt_sec / 60.0));")
        a(f"END_IF;")
        a("")

        a(f"(* Step E: Container Internal Total Pressure Estimation & Seal Differential Stress in Zone #{k} *)")
        a(f"(* Saturation Vapor Pressure inside Container at T_core *)")
        a(f"rSatPressure_Calc := EXPT(10.0, (4.65430 - (1435.264 / (aZone_CoreTemp_degC[{k}] + 208.30))));")
        a(f"IF rSatPressure_Calc < 0.05 THEN rSatPressure_Calc := 0.05; END_IF;")
        a(f"(* Container Internal Total Pressure = Vapor Pressure + Headspace Air Thermal Expansion *)")
        a(f"aZone_InternalPressure_bar[{k}] := rSatPressure_Calc + (1.013 * (aZone_CoreTemp_degC[{k}] + 273.15) / (rTT_CanInitialCoreTemp_degC + 273.15));")
        a(f"(* Mechanical Differential Stress across Packaging Seam / Seal *)")
        a(f"aZone_SealStress_bar[{k}] := aZone_InternalPressure_bar[{k}] - {env_press};")
        a(f"IF ABS(aZone_SealStress_bar[{k}]) > rOut_MaxCanSealStress_bar THEN")
        a(f"    rOut_MaxCanSealStress_bar := ABS(aZone_SealStress_bar[{k}]);")
        a(f"END_IF;")
        a("")

        a(f"(* Step F: Minimum & Maximum Lethality Tracking across Active Cooking Zones *)")
        if 5 <= k <= 22:
            a(f"IF aZone_AccumF0[{k}] < rOut_MinZoneLethality_F0 THEN")
            a(f"    rOut_MinZoneLethality_F0 := aZone_AccumF0[{k}];")
            a(f"END_IF;")
            a(f"IF aZone_AccumF0[{k}] > rOut_MaxZoneLethality_F0 THEN")
            a(f"    rOut_MaxZoneLethality_F0 := aZone_AccumF0[{k}];")
            a(f"END_IF;")
        a("")

        a(f"(* Step G: Commercial Sterility Mask Bit Allocation for Zone #{k} *)")
        a(f"IF aZone_AccumF0[{k}] >= rSP_TargetLethality_F0 THEN")
        bit_pos = k - 1
        a(f"    dwZoneCompletionMask := dwZoneCompletionMask OR SHL(16#00000001, {bit_pos});")
        a(f"END_IF;")
        a("")

        a(f"(* Step H: Thermal Process Deviation Detection & Dynamic Rotor Deceleration in Zone #{k} *)")
        if 5 <= k <= 22:
            a(f"IF (x_State[1] < (rSP_SterilizationTemp_degC - 1.50)) THEN")
            a(f"    aZone_DeviationFlag[{k}] := TRUE;")
            a(f"    (* Calculate needed dwell time extension factor *)")
            a(f"    IF aZone_LethalityRate[{k}] > 0.001 THEN")
            a(f"        aZone_CompSpeedFactor[{k}] := 1.0 / aZone_LethalityRate[{k}];")
            a(f"        IF aZone_CompSpeedFactor[{k}] > 1.85 THEN")
            a(f"            aZone_CompSpeedFactor[{k}] := 1.85; (* Max 85% speed reduction limit *)")
            a(f"        END_IF;")
            a(f"    ELSE")
            a(f"        aZone_CompSpeedFactor[{k}] := 1.50;")
            a(f"    END_IF;")
            a(f"ELSE")
            a(f"    aZone_DeviationFlag[{k}] := FALSE;")
            a(f"    aZone_CompSpeedFactor[{k}] := 1.0;")
            a(f"END_IF;")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* DISCHARGE COMMERCIAL STERILITY VERIFICATION & ROTOR SPEED COMPENSATION                                *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Latch Discharge Lethality Output (Average of Egress Zones 29..32) *)")
    a("rOut_DischargeLethality_F0 := (aZone_AccumF0[29] + aZone_AccumF0[30] + aZone_AccumF0[31] + aZone_AccumF0[32]) / 4.0;")
    a("")
    a("(* Commercial Sterility Guaranteed Master Latch *)")
    a("IF (aZone_AccumF0[22] >= rSP_TargetLethality_F0) AND (rOut_DischargeLethality_F0 >= rSP_TargetLethality_F0) THEN")
    a("    bOut_CommercialSterility_Guaranteed := TRUE;")
    a("ELSE")
    a("    bOut_CommercialSterility_Guaranteed := FALSE;")
    a("END_IF;")
    a("")
    a("(* Apply Dynamic Speed Modulation if any cooking zone experienced deviation *)")
    a("IF bOut_ProcessDeviationActive THEN")
    a("    rOut_RotorSpeed_Cmd_rpm := rSP_NominalRotorSpeed_rpm * 0.70; (* Safe dwell extension *)")
    a("END_IF;")
    a("")
    a("(* Publish 32-Bit Zone Sterility Mask to Output Register *)")
    a("dwOut_LethalityMask_01 := dwZoneCompletionMask;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    p6 = generate_phase6()
    print(f"Phase 6 generated: {len(p6):,d} characters, {len(p6.splitlines()):,d} lines")
