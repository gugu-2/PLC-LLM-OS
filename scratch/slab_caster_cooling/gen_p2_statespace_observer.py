# scratch/slab_caster_cooling/gen_p2_statespace_observer.py
"""
Generates Phase 2: First-Principles Cyber-Physical State-Space Estimation,
2D Real-Time Finite-Difference Solidification Shell Growth & Core Liquid Crater End Tracking.
Explicit unrolled 8x8 discrete Kalman observer state propagation, 14-zone air-mist spray HTC,
transverse nodal enthalpy conduction across 14 longitudinal slices (5 nodes per slice), dynamic metallurgical length,
and thermal crack mitigation constraint evaluations.
"""

def generate_phase2() -> str:
    lines = []
    a = lines.append

    a("(* ==================================================================================================== *)")
    a("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & SOLIDIFICATION OBSERVERS           *)")
    a("(* ==================================================================================================== *)")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 1. DISCRETE STATE-SPACE OBSERVER PROPAGATION (8x8 Plant with Luenberger Innovation)                 *)")
    a("(*    x[k+1] = A * x[k] + B * u[k] + L_obs * (y_meas - C * x_pred)                                      *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* Map Measurements from 2oo3 Voted Sensor Inputs to Output Vector y_meas *)")
    a("rY_meas_0 := rVoted_Pyrometer_Unbend - 950.0;     (* Zone 7 Surface Temp Deviation [deg C] *)")
    a("rY_meas_1 := (rVoted_StrandSpeed - 1.20) * 10.0;   (* Casting Speed Deviation Dynamic [m/min] *)")
    a("rY_meas_2 := rVoted_MouldHeatFlux - 1450.0;       (* Mould Primary Heat Flux Deviation [kW/m2] *)")
    a("rY_meas_3 := rVoted_TundishSuperheat - 28.0;      (* Tundish Superheat Deviation [deg C] *)")
    a("rY_meas_4 := rVoted_Pyrometer_Crater - 780.0;     (* DSR Exit Surface Temp Deviation [deg C] *)")
    a("rY_meas_5 := rVoted_SprayMainWaterPres - 8.5;     (* Main Spray Water Pressure Deviation [bar] *)")
    a("rY_meas_6 := rCraterEnd_Distance_Calculated - rMetallurgicalLength_Target; (* Crater Distance Dev [m] *)")
    a("rY_meas_7 := rVoted_SegmentClampPres - 180.0;     (* DSR Clamping Pressure Deviation [bar] *)")
    a("")

    a("(* Compute Forward Predicted State x_pred = A * x + B * u *)")
    for i in range(8):
        a_terms = " + ".join([f"(rSS_A_{i}_{j} * rX_state_{j})" for j in range(8)])
        b_terms = " + ".join([f"(rSS_B_{i}_{j} * rU_ctrl_{j})" for j in range(8)])
        a(f"rX_pred_{i} := ({a_terms}) + ({b_terms});")
    a("")

    a("(* Compute Estimated Outputs y_est = C * x_pred *)")
    for i in range(8):
        c_terms = " + ".join([f"(rSS_C_{i}_{j} * rX_pred_{j})" for j in range(8)])
        a(f"rY_est_{i} := {c_terms};")
        a(f"rObs_Error_{i} := rY_meas_{i} - rY_est_{i}; (* Innovation Error *)")
    a("")

    a("(* Update State Estimation with Luenberger Gain: x_state = x_pred + L_obs * e_obs *)")
    for i in range(8):
        l_terms = " + ".join([f"(rL_obs_{i}_{j} * rObs_Error_{j})" for j in range(8)])
        a(f"rX_state_{i} := rX_pred_{i} + ({l_terms});")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 2. 14-ZONE AIR-MIST SPRAY HYDRAULIC & HEAT TRANSFER COEFFICIENT (HTC) COMPUTATION                   *)")
    a("(*    h_total = h_spray + h_rad + h_roll                                                                *)")
    a("(*    h_spray = alpha * W_flux^0.75 * (1.0 - 0.0075 * (T_water - 25.0))                                *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    zone_alphas = [145.0, 138.0, 125.0, 115.0, 105.0, 95.0, 88.0, 80.0, 72.0, 65.0, 58.0, 50.0, 44.0, 38.0]
    zone_areas = [2.2, 2.5, 3.1, 3.4, 3.8, 4.0, 4.2, 4.5, 4.8, 5.0, 5.2, 5.2, 5.4, 5.4]

    for z in range(1, 15):
        za = zone_alphas[z-1]
        area = zone_areas[z-1]
        a(f"(* --- Zone {z:02d} Air-Mist HTC Calculation --- *)")
        a(f"rZone_{z:02d}_WaterFlux := rZone_{z:02d}_WaterFlow_FB / ({area:.2f} * 60.0);")
        a(f"IF rZone_{z:02d}_WaterFlux < 0.05 THEN")
        a(f"    rZone_{z:02d}_WaterFlux := 0.05;")
        a(f"END_IF;")
        a(f"IF rZone_{z:02d}_AirPressure_FB > 0.5 THEN")
        a(f"    rZone_{z:02d}_DropletSauterD32 := 58.0 * (rZone_{z:02d}_WaterPressure_FB / rZone_{z:02d}_AirPressure_FB) + 25.0;")
        a(f"ELSE")
        a(f"    rZone_{z:02d}_DropletSauterD32 := 120.0;")
        a(f"END_IF;")
        a(f"rZone_{z:02d}_HTC_Spray := {za:.1f} * (rZone_{z:02d}_WaterFlux ** 0.75) * (1.0 - 0.0075 * (rSprayWaterSupplyHeader_Temp - 25.0));")
        a(f"rZone_{z:02d}_HTC_Radiation := rStefan_BoltzmannConst * rStrand_Emissivity * 4.0 * ((rSurfaceTemp_Model_Z{z:02d} + 273.15) ** 3.0);")
        a(f"rZone_{z:02d}_HTC_Total := rZone_{z:02d}_HTC_Spray + rZone_{z:02d}_HTC_Radiation + rZone_{z:02d}_HTC_RollContact;")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 3. 2D MULTI-SLICE FINITE-DIFFERENCE TRANSIENT SOLIDIFICATION ENTHALPY MODEL                           *)")
    a("(*    Eulerian-Lagrangian Moving Slice Formulation with Latent Heat Phase Inversion                     *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rMathTemp_B := MAX(0.20, rVoted_StrandSpeed); (* Effective Casting Speed [m/min] *)")
    a("")

    for sl in range(14):
        z_idx = sl + 1
        dist = sl * 2.75
        a(f"(* --- Slice {sl:02d} (z = {dist:.2f} m, Mapped Zone {z_idx:02d}) --- *)")
        a(f"rSlice_{sl:02d}_DistFromMould := {dist:.2f};")
        a(f"rSlice_{sl:02d}_ResidenceTime := rSlice_{sl:02d}_DistFromMould / (rMathTemp_B / 60.0);")
        a(f"nSlice_{sl:02d}_ZoneIndex := {z_idx};")
        a(f"rMathTemp_C := rZone_{z_idx:02d}_HTC_Total * (rSlice_{sl:02d}_Tnode_00 - rSprayWaterSupplyHeader_Temp);")
        a(f"rSlice_{sl:02d}_Hnode_00 := rSlice_{sl:02d}_Hnode_00 + (rCycleTimeDeltaT * ((12.5 * (rSlice_{sl:02d}_Tnode_01 - rSlice_{sl:02d}_Tnode_00)) - (0.016 * rMathTemp_C)));")
        for nd in range(1, 4):
            a(f"rSlice_{sl:02d}_Hnode_{nd:02d} := rSlice_{sl:02d}_Hnode_{nd:02d} + (rCycleTimeDeltaT * 6.25 * (rSlice_{sl:02d}_Tnode_{nd-1:02d} - (2.0 * rSlice_{sl:02d}_Tnode_{nd:02d}) + rSlice_{sl:02d}_Tnode_{nd+1:02d}));")
        a(f"rSlice_{sl:02d}_Hnode_04 := rSlice_{sl:02d}_Hnode_04 + (rCycleTimeDeltaT * 12.5 * (rSlice_{sl:02d}_Tnode_03 - rSlice_{sl:02d}_Tnode_04));")
        a("")
        a(f"(* Invert Enthalpy to Temperature for Slice {sl:02d} Nodes 0..4 *)")
        for nd in range(5):
            a(f"IF rSlice_{sl:02d}_Hnode_{nd:02d} <= 1000.0 THEN")
            a(f"    rSlice_{sl:02d}_Tnode_{nd:02d} := rSlice_{sl:02d}_Hnode_{nd:02d} / rSteel_SpecificHeatSolid;")
            a(f"ELSIF rSlice_{sl:02d}_Hnode_{nd:02d} >= 1270.0 THEN")
            a(f"    rSlice_{sl:02d}_Tnode_{nd:02d} := rSteel_LiquidusTemp + ((rSlice_{sl:02d}_Hnode_{nd:02d} - 1270.0) / rSteel_SpecificHeatLiquid);")
            a(f"ELSE")
            a(f"    rSlice_{sl:02d}_Tnode_{nd:02d} := rSteel_SolidusTemp + ((rSlice_{sl:02d}_Hnode_{nd:02d} - 1000.0) / 270.0) * (rSteel_LiquidusTemp - rSteel_SolidusTemp);")
            a(f"END_IF;")
        a("")
        a(f"(* Centerline Core Solid Fraction for Slice {sl:02d} *)")
        a(f"IF rSlice_{sl:02d}_Tnode_04 <= rSteel_SolidusTemp THEN")
        a(f"    rSlice_{sl:02d}_CenterSolidFrac := 1.0;")
        a(f"ELSIF rSlice_{sl:02d}_Tnode_04 >= rSteel_LiquidusTemp THEN")
        a(f"    rSlice_{sl:02d}_CenterSolidFrac := 0.0;")
        a(f"ELSE")
        a(f"    rSlice_{sl:02d}_CenterSolidFrac := (rSteel_LiquidusTemp - rSlice_{sl:02d}_Tnode_04) / MAX(1.0, (rSteel_LiquidusTemp - rSteel_SolidusTemp));")
        a(f"END_IF;")
        a(f"rSlice_{sl:02d}_CenterEnthalpy := rSlice_{sl:02d}_Hnode_04;")
        a(f"rSlice_{sl:02d}_ShellThickness := MIN(135.0, 24.5 * SQRT(MAX(0.1, rSlice_{sl:02d}_ResidenceTime)));")
        a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 4. MAP SLICE THERMAL PROFILES TO 14 SPRAY ZONE OUTPUT REGISTERS                                      *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    for z in range(1, 15):
        sl_idx = z - 1
        a(f"rShellThickness_Z{z:02d} := rSlice_{sl_idx:02d}_ShellThickness;")
        a(f"rSurfaceTemp_Model_Z{z:02d} := rSlice_{sl_idx:02d}_Tnode_00;")
        a(f"rCenterTemp_Model_Z{z:02d} := rSlice_{sl_idx:02d}_Tnode_04;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 5. DYNAMIC METALLURGICAL CRATER END & SOLIDIFICATION PROFILE ESTIMATION                              *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("rCraterEnd_Distance_Calculated := 36.0; (* Machine exit default bound *)")
    a("rCraterEnd_SolidFraction := 0.0;")
    for sl in range(13):
        a(f"IF (rSlice_{sl:02d}_CenterSolidFrac < 1.0) AND (rSlice_{sl+1:02d}_CenterSolidFrac >= 1.0) THEN")
        a(f"    rCraterEnd_Distance_Calculated := rSlice_{sl:02d}_DistFromMould + ((rSlice_{sl+1:02d}_DistFromMould - rSlice_{sl:02d}_DistFromMould) * (1.0 - rSlice_{sl:02d}_CenterSolidFrac) / MAX(0.01, (rSlice_{sl+1:02d}_CenterSolidFrac - rSlice_{sl:02d}_CenterSolidFrac)));")
        a(f"    rCraterEnd_SolidFraction := rSlice_{sl:02d}_CenterSolidFrac;")
        a(f"END_IF;")
    a("")

    a("(* Classify Crater End Location into Physical Guide Segment (Segments 1 to 14) *)")
    a("IF rCraterEnd_Distance_Calculated < 3.2 THEN")
    a("    nCraterEnd_Segment_Current := 1;")
    a("ELSIF rCraterEnd_Distance_Calculated < 6.0 THEN")
    a("    nCraterEnd_Segment_Current := 2;")
    a("ELSIF rCraterEnd_Distance_Calculated < 9.0 THEN")
    a("    nCraterEnd_Segment_Current := 3;")
    a("ELSIF rCraterEnd_Distance_Calculated < 12.0 THEN")
    a("    nCraterEnd_Segment_Current := 4;")
    a("ELSIF rCraterEnd_Distance_Calculated < 15.0 THEN")
    a("    nCraterEnd_Segment_Current := 5;")
    a("ELSIF rCraterEnd_Distance_Calculated < 18.0 THEN")
    a("    nCraterEnd_Segment_Current := 6;")
    a("ELSIF rCraterEnd_Distance_Calculated < 21.0 THEN")
    a("    nCraterEnd_Segment_Current := 7;")
    a("ELSIF rCraterEnd_Distance_Calculated < 24.0 THEN")
    a("    nCraterEnd_Segment_Current := 8;")
    a("ELSIF rCraterEnd_Distance_Calculated < 27.0 THEN")
    a("    nCraterEnd_Segment_Current := 9;")
    a("ELSIF rCraterEnd_Distance_Calculated < 30.0 THEN")
    a("    nCraterEnd_Segment_Current := 10;")
    a("ELSIF rCraterEnd_Distance_Calculated < 32.5 THEN")
    a("    nCraterEnd_Segment_Current := 11;")
    a("ELSIF rCraterEnd_Distance_Calculated < 34.5 THEN")
    a("    nCraterEnd_Segment_Current := 12;")
    a("ELSIF rCraterEnd_Distance_Calculated < 36.0 THEN")
    a("    nCraterEnd_Segment_Current := 13;")
    a("ELSE")
    a("    nCraterEnd_Segment_Current := 14;")
    a("END_IF;")
    a("")
    a("IF nCraterEnd_Segment_Current = nDSR_TargetCraterSegment THEN")
    a("    bCraterEnd_InTargetZone := TRUE;")
    a("ELSE")
    a("    bCraterEnd_InTargetZone := FALSE;")
    a("END_IF;")
    a("rSolidificationMargin_Meters := 36.0 - rCraterEnd_Distance_Calculated;")
    a("")

    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("(* 6. SURFACE REHEAT RATE, DUCTILITY TROUGH & THERMAL STRESS CRACK PREVENTION EVALUATION               *)")
    a("(* ---------------------------------------------------------------------------------------------------- *)")
    a("bSurfaceReheatExceededViolation := FALSE;")
    for z in range(1, 14):
        a(f"IF rSurfaceTemp_Model_Z{z+1:02d} > rSurfaceTemp_Model_Z{z:02d} THEN")
        a(f"    rReheatRate_Z{z:02d}_{z+1:02d} := (rSurfaceTemp_Model_Z{z+1:02d} - rSurfaceTemp_Model_Z{z:02d}) / 2.75;")
        a(f"ELSE")
        a(f"    rReheatRate_Z{z:02d}_{z+1:02d} := 0.0;")
        a(f"END_IF;")
        a(f"IF rReheatRate_Z{z:02d}_{z+1:02d} > rMaxPermissibleReheatRate THEN")
        a(f"    bSurfaceReheatExceededViolation := TRUE;")
        a(f"END_IF;")
    a("")

    a("(* Ductility Trough Check at Unbending Section (Zone 7 / Segment 7) *)")
    a("IF (rSurfaceTemp_Model_Z07 >= rDuctilityTrough_TempMin) AND (rSurfaceTemp_Model_Z07 <= rDuctilityTrough_TempMax) THEN")
    a("    bUnbendingDuctilityTroughViolation := TRUE;")
    a("ELSE")
    a("    bUnbendingDuctilityTroughViolation := FALSE;")
    a("END_IF;")
    a("")

    a("(* Corner Overcooling Protection Check *)")
    a("IF (rSurfaceTemp_Model_Z01 * 0.82) < rCornerMinPermissibleTemp THEN")
    a("    bCornerOvercoolingViolation := TRUE;")
    a("ELSE")
    a("    bCornerOvercoolingViolation := FALSE;")
    a("END_IF;")
    a("")

    a("(* Segment Clamping Roll Force Bulging Overload Check *)")
    a("bSegmentRollOverloadInterlock := FALSE;")
    for s in range(1, 15):
        a(f"IF rSegment_{s:02d}_RollForce_LoadCell_FB > 1850.0 THEN")
        a(f"    bSegmentRollOverloadInterlock := TRUE;")
        a(f"END_IF;")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    code = generate_phase2()
    print(f"Phase 2 generated: {len(code):,d} characters, {len(code.splitlines()):,d} lines")
