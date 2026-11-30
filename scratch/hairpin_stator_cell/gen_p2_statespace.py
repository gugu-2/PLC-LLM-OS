"""
gen_p2_statespace.py — Phase 2: First-Principles Cyber-Physical State-Space Observer
Explicitly unrolled 8x8 Discrete State-Space Propagation & Luenberger/Kalman
Innovation Update:
    y_hat[k] = C * x[k] + D * u[k]
    e[k]     = y_meas[k] - y_hat[k]
    x[k+1]   = A * x[k] + B * u[k] + L * e[k]
"""

def generate_p2_statespace() -> str:
    lines = []
    lines.append("(* ============================================================================ *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION              *)")
    lines.append("(*          x[k+1] = A*x[k] + B*u[k] + L*(y_meas[k] - C*x[k] - D*u[k])        *)")
    lines.append("(* ============================================================================ *)")
    lines.append("")
    lines.append("(* --- 2.1 First-Principles EV Stator Copper & Laser Physics Pre-Calculations --- *)")
    lines.append("(* Temperature-compensated copper flat-wire elastic springback model [deg] *)")
    lines.append("rSpringbackComp_deg := 1.85 + 0.0142 * (rWireTemp_degC - 22.0) + 0.0028 * rWireTensionMeas_N;")
    lines.append("IF rSpringbackComp_deg < 0.50 THEN rSpringbackComp_deg := 0.50; END_IF;")
    lines.append("IF rSpringbackComp_deg > 6.50 THEN rSpringbackComp_deg := 6.50; END_IF;")
    lines.append("")
    lines.append("(* Dual-Head CO2 (10.6 um) & Pulsed Fiber (1064 nm) Fluence Energy Density [J/cm2] *)")
    lines.append("IF rLaserScanVel_mms > 50.0 THEN")
    lines.append("    (* Effective CO2 spot dia = 0.28 mm (0.028 cm); scan vel in cm/s = 0.1 * mm/s *)")
    lines.append("    rCO2Fluence_Jcm2 := rVotedLaserPower_W / ((0.1 * rLaserScanVel_mms) * 0.028 * 3.14159);")
    lines.append("    (* Effective Fiber spot dia = 0.08 mm (0.008 cm) *)")
    lines.append("    rFiberFluence_Jcm2 := rFiberLaserPowerMeas_W / ((0.1 * rLaserScanVel_mms) * 0.008 * 3.14159);")
    lines.append("ELSE")
    lines.append("    rCO2Fluence_Jcm2 := 0.0;")
    lines.append("    rFiberFluence_Jcm2 := 0.0;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* 48-Slot Dual-Stage Axial Insertion Press Contact Stiffness dF/dz [kN/mm] *)")
    lines.append("rTmpDiff := rPressRamPosMeas_mm - rPrevPressPos_mm;")
    lines.append("IF ABS(rTmpDiff) > 0.015 THEN")
    lines.append("    rSlotLinerStiffness_kNmm := (rVotedPressForce_kN - rPrevPressForce_kN) / rTmpDiff;")
    lines.append("ELSE")
    lines.append("    rSlotLinerStiffness_kNmm := 0.85 * rSlotLinerStiffness_kNmm;")
    lines.append("END_IF;")
    lines.append("IF rSlotLinerStiffness_kNmm < -20.0 THEN rSlotLinerStiffness_kNmm := -20.0; END_IF;")
    lines.append("IF rSlotLinerStiffness_kNmm > 35.0 THEN rSlotLinerStiffness_kNmm := 35.0; END_IF;")
    lines.append("rPrevPressPos_mm := rPressRamPosMeas_mm;")
    lines.append("rPrevPressForce_kN := rVotedPressForce_kN;")
    lines.append("")
    lines.append("(* --- 2.2 Assemble 8-Element Physical Measurement Vector y_meas[k] --- *)")
    lines.append("aMeasY[1] := rWireTensionMeas_N;")
    lines.append("aMeasY[2] := rVotedMandrelPos_deg - rSpringbackComp_deg;")
    lines.append("aMeasY[3] := 24.0 + (0.68 * rVotedLaserPower_W) + (0.45 * rFiberLaserPowerMeas_W) - (0.04 * rExtractFlowMeas_m3h);")
    lines.append("aMeasY[4] := 100.0 * (1.0 - (rCuResidueIndex_pct / 100.0)) * 0.92;")
    lines.append("aMeasY[5] := rExtractFlowMeas_m3h;")
    lines.append("aMeasY[6] := rPressRamPosMeas_mm;")
    lines.append("aMeasY[7] := rVotedPressForce_kN;")
    lines.append("aMeasY[8] := rVotedPinTipZ_um;")
    lines.append("")
    lines.append("(* --- 2.3 Explicit Unrolled Measurement Prediction: y_hat[k] = C*x[k] + D*u[k] --- *)")
    for r in range(1, 9):
        c_terms = " + ".join([f"(aMatC[{r}, {c}] * aStateX[{c}])" for c in range(1, 9)])
        d_terms = " + ".join([f"(aMatD[{r}, {c}] * aControlU[{c}])" for c in range(1, 7)])
        lines.append(f"aPredY[{r}] := ({c_terms}) + ({d_terms});")
    lines.append("")
    lines.append("(* --- 2.4 Innovation Residual Computation & L2 Norm --- *)")
    for r in range(1, 9):
        lines.append(f"aInnovErr[{r}] := aMeasY[{r}] - aPredY[{r}];")
    norm_terms = " + ".join([f"(aInnovErr[{r}] * aInnovErr[{r}] * 0.01)" for r in range(1, 9)])
    lines.append(f"rObserverResidualNorm := SQRT({norm_terms});")
    lines.append("IF rObserverResidualNorm > 45.0 THEN")
    lines.append("    xObserverDiverged := TRUE;")
    lines.append("ELSE")
    lines.append("    xObserverDiverged := FALSE;")
    lines.append("END_IF;")
    lines.append("")
    lines.append("(* --- 2.5 Explicit Unrolled State Propagation: x[k+1] = A*x[k] + B*u[k] + L*e[k] --- *)")
    state_labels = [
        "x1: Wire Straightening & Feed Tension [N]",
        "x2: Residual 3D Crown Bend Angle [deg]",
        "x3: Laser Ablation Interface Thermal State [deg C]",
        "x4: Enamel Ablation & Copper Polish Depth [um]",
        "x5: Fume & Cross-Jet Extraction Airflow [m3/h]",
        "x6: 80 kN Insertion Press Ram Position [mm]",
        "x7: Axial Stator Slot Insertion Force [kN]",
        "x8: Pin-Tip Coplanarity & Seam Alignment Error [um]",
    ]
    for r in range(1, 9):
        lines.append(f"(* Propagate {state_labels[r-1]} *)")
        a_terms = " + ".join([f"(aMatA[{r}, {c}] * aStateX[{c}])" for c in range(1, 9)])
        b_terms = " + ".join([f"(aMatB[{r}, {c}] * aControlU[{c}])" for c in range(1, 7)])
        l_terms = " + ".join([f"(aMatL[{r}, {c}] * aInnovErr[{c}])" for c in range(1, 9)])
        lines.append(f"aStateX_Next[{r}] := ({a_terms}) + ({b_terms}) + ({l_terms});")
    lines.append("")
    lines.append("(* --- 2.6 Physical State Envelope Clamping & Commit x[k] := x[k+1] --- *)")
    bounds = [
        (1, 0.0, 320.0),
        (2, -15.0, 90.0),
        (3, 15.0, 650.0),
        (4, 0.0, 140.0),
        (5, 0.0, 1800.0),
        (6, -10.0, 180.0),
        (7, -5.0, 95.0),
        (8, -250.0, 250.0),
    ]
    for idx, lo, hi in bounds:
        lines.append(f"IF aStateX_Next[{idx}] < {lo:.2f} THEN aStateX_Next[{idx}] := {lo:.2f}; ELSIF aStateX_Next[{idx}] > {hi:.2f} THEN aStateX_Next[{idx}] := {hi:.2f}; END_IF;")
        lines.append(f"aStateX[{idx}] := aStateX_Next[{idx}];")
    lines.append("")
    return "\n".join(lines)
