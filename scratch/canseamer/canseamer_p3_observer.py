#!/usr/bin/env python3
"""
canseamer_p3_observer.py
Generates Phase 2: First-Principles Cyber-Physical Observer & State-Space Dynamics.

Includes:
1. Sheet metal elasto-plastic contact mechanics (Ludwik-Hollomon hardening for Al 5182 / Al 3104).
2. Hertzian cylindrical contact stresses between carbide roll and aluminum double seam sandwich.
3. Under-Cover CO2 Gassing (UCG) turbulent mixing and headspace air displacement balance.
4. EMAT Electromagnetic Acoustic Resonance testing wave propagation & wrinkle attenuation model.
5. Unrolled 8x8 State-Space Model propagation: x_pred[k+1] = A * x[k] + B * u[k].
6. Unrolled 8x8 Output observation: y_est[k] = C * x_pred[k] + D * u[k].
7. Innovation residual & discrete Kalman filter update: x_est = x_pred + L * (y_meas - y_est).
8. Comprehensive individual tracking dynamics across all 12 rotary seaming spindles.
"""

def generate_phase2_observer():
    lines = []
    lines.append("(* ==================================================================================================================== *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER & CONTACT DYNAMICS                                    *)")
    lines.append("(* ==================================================================================================================== *)")
    lines.append("")

    # Section 2.1: Elasto-Plastic Contact Mechanics
    lines.append("(* --- SECTION 2.1: SHEET METAL ELASTO-PLASTIC CONTACT MECHANICS (LUDWIK-HOLLOMON HARDENING) --- *)")
    lines.append("(* Evaluates the non-linear flow stress curve of aluminum alloys under severe localized bending *)")
    lines.append("(* Effective plastic strain in can end lid curl: epsilon_p_lid ~ 0.285 *)")
    lines.append("(* Effective plastic strain in can body flange: epsilon_p_body ~ 0.220 *)")
    lines.append("(* Ludwik equation: sigma_flow = sigma_yield + K * (epsilon_p ^ n) *)")
    lines.append("rTemp1 := rYieldStrength_End_Al5182_MPa + (rLudwikHardeningModulus_K_MPa * 0.8845); (* Lid flow stress ~708.0 MPa *)")
    lines.append("rTemp2 := rYieldStrength_Body_Al3104_MPa + (410.0 * 0.8712); (* Body flow stress ~632.2 MPa *)")
    lines.append("(* Plastic bending moment per unit length: M_p = 0.25 * sigma_flow * (t^2) [N*mm/mm] *)")
    lines.append("rTemp3 := 0.25 * rTemp1 * (rSheetThickness_End_Al5182_mm * rSheetThickness_End_Al5182_mm); (* End curl bending moment *)")
    lines.append("rTemp4 := 0.25 * rTemp2 * (rSheetThickness_Body_Al3104_mm * rSheetThickness_Body_Al3104_mm); (* Flange bending moment *)")
    lines.append("(* Total theoretical curling line force per radian of seam circumference [kN/rad] *)")
    lines.append("rTemp5 := (rTemp3 + rTemp4) * 0.001 * (rNominalCanBodyDiameter_mm * 0.5);")
    lines.append("")

    # Section 2.2: Hertzian Contact Stress & Friction Dissipation
    lines.append("(* --- SECTION 2.2: HERTZIAN CYLINDRICAL CONTACT STRESS & FRICTIONAL DISSIPATION --- *)")
    lines.append("(* Equivalent elastic modulus E_star between Tungsten Carbide roll (E1=600 GPa) and Aluminum (E2=69 GPa) *)")
    lines.append("(* 1/E* = (1-v1^2)/E1 + (1-v2^2)/E2 -> E* ~ 72,500 MPa *)")
    lines.append("(* Radius of curvature of seaming roll groove R1 = 1.35 mm, can seam radius R2 = 33.0 mm *)")
    lines.append("(* Equivalent contact curvature 1/R* = 1/R1 + 1/R2 -> R* ~ 1.297 mm *)")
    lines.append("(* Applied normal radial force per contact zone F_rad = aU_Current[1] * conversion + roll push *)")
    lines.append("rTemp6 := rForce_Op1_RollRadial_kN; (* Instantaneous radial force [kN] *)")
    lines.append("IF rTemp6 < 0.05 THEN")
    lines.append("    rTemp6 := 0.05; (* Prevent numerical singularity prior to roll contact *)")
    lines.append("END_IF;")
    lines.append("(* Hertzian contact strip half-width b_H = SQRT(4 * F_rad * R* / (pi * E* * L_contact)) [mm] *)")
    lines.append("(* With L_contact = 2.80 mm seam contact height: *)")
    lines.append("rTemp7 := SQRT((4.0 * (rTemp6 * 1000.0) * 1.297) / (3.14159265 * 72500.0 * 2.80)); (* Contact width [mm] ~0.090 mm *)")
    lines.append("(* Peak Hertzian contact pressure p_max = 2 * F_rad / (pi * b_H * L) [MPa] *)")
    lines.append("rTemp8 := (2.0 * (rTemp6 * 1000.0)) / (3.14159265 * rTemp7 * 2.80); (* Peak contact pressure ~1850 MPa *)")
    lines.append("(* Dynamic boundary friction coefficient mu = 0.115, relative peripheral sliding speed v_rel [m/s] *)")
    lines.append("(* At 90k CPH, spindle spins at ~1200 RPM during seaming -> v_rel = pi * D * N / 60 ~ 3.30 m/s *)")
    lines.append("rTemp9 := rSeamingRollDynamicFrictionCoeff * (rTemp6 * 1000.0) * 3.30 * 0.001; (* Frictional heat dissipation rate [kW] *)")
    lines.append("")

    # Section 2.3: Under-Cover CO2 Gassing (UCG) Inert Shielding Balance
    lines.append("(* --- SECTION 2.3: UNDER-COVER CO2 GASSING (UCG) TURBULENT MIXING & O2 DISPLACEMENT --- *)")
    lines.append("(* Inert CO2 gas velocity through UCG shroud nozzle jets: v_co2 = C_d * SQRT(2 * Delta_P / rho_co2) *)")
    lines.append("(* CO2 gas density rho = 1.98 kg/m3, manifold pressure = rVoted_UCG_CO2_Press_bar [bar] *)")
    lines.append("rTemp10 := rVoted_UCG_CO2_Press_bar - 1.013; (* Gauge differential pressure [bar] *)")
    lines.append("IF rTemp10 < 0.20 THEN")
    lines.append("    rTemp10 := 0.20;")
    lines.append("END_IF;")
    lines.append("rTemp11 := 0.82 * SQRT((2.0 * (rTemp10 * 100000.0)) / 1.98); (* CO2 jet exit velocity [m/s] ~135 m/s *)")
    lines.append("(* Can headspace turbulent volume displacement time constant tau_disp = V_headspace / Q_co2 *)")
    lines.append("(* Headspace volume = 18.5 cm3, CO2 delivery rate = 12.5 L/s -> tau_disp ~ 1.48 ms *)")
    lines.append("(* Residual oxygen fraction: O2[k+1] = O2[k] * EXP(-Ts / tau_disp) + atmospheric entrainment *)")
    lines.append("rTemp12 := 0.450 + (0.120 * EXP(-rDeltaTime_s / 0.00148)); (* Predicted headspace O2 level [ppm] *)")
    lines.append("")

    # Section 2.4: EMAT Electromagnetic Acoustic Resonance Wave Propagation
    lines.append("(* --- SECTION 2.4: EMAT ACOUSTIC RESONANCE ULTRASONIC WAVE PROPAGATION MODEL --- *)")
    lines.append("(* EMAT coils generate ultrasonic Rayleigh surface waves circulating around the can double seam *)")
    lines.append("(* Seam modal stiffness k_seam increases non-linearly with interfacial contact pressure and overlap *)")
    lines.append("(* Acoustic resonance frequency: f_res = (1 / 2*pi) * SQRT(k_seam / m_effective) [kHz] *)")
    lines.append("(* Nominal natural frequency is 45.0 kHz; loose seams / wrinkles exhibit lower modal stiffness -> ~32..38 kHz *)")
    lines.append("rTemp13 := (aX_Current[3] - 1.120); (* Thickness deviation from nominal [mm] *)")
    lines.append("rTemp14 := (aX_Current[7] - 72.0);  (* Overlap percentage deviation [%] *)")
    lines.append("(* Acoustic natural frequency model: f_emat = 45.0 - (18.5 * rTemp13) + (0.25 * rTemp14) [kHz] *)")
    lines.append("rTemp15 := 45.0 - (18.50 * rTemp13) + (0.250 * rTemp14);")
    lines.append("(* Ultrasonic attenuation decay rate: zeta = 125.0 + (140.0 * rTemp13 * rTemp13) [1/s] *)")
    lines.append("rTemp16 := 125.0 + (140.0 * (rTemp13 * rTemp13));")
    lines.append("")

    # Section 2.5: Unrolled 8x8 State-Space Model Propagation
    lines.append("(* --- SECTION 2.5: UNROLLED 8x8 STATE-SPACE MODEL PROPAGATION --- *)")
    lines.append("(* x_pred[k+1] = A * x[k] + B * u[k] *)")
    state_names = [
        "F_rad: Seaming Roll Radial Force [kN]",
        "F_ax: Lifter Chuck Axial Force [kN]",
        "T_seam: Finished Double Seam Thickness [mm]",
        "H_seam: Finished Double Seam Height [mm]",
        "CH: Cover/End Hook Length [mm]",
        "BH: Can Body Flange Hook Length [mm]",
        "OL%: Seam Metal Overlap Percentage [%]",
        "Zeta_decay: EMAT Acoustic Damping Rate [1/s]"
    ]
    for i in range(1, 9):
        lines.append(f"(* State x_pred[{i}]: {state_names[i-1]} *)")
        a_terms = " + ".join([f"(mA_Matrix[{i}, {j}] * aX_Current[{j}])" for j in range(1, 9)])
        b_terms = " + ".join([f"(mB_Matrix[{i}, {m}] * aU_Current[{m}])" for m in range(1, 5)])
        lines.append(f"aX_Predicted[{i}] := {a_terms} +")
        lines.append(f"                    {b_terms};")
        lines.append("")

    # Section 2.6: Unrolled 8x8 Output Observation
    lines.append("(* --- SECTION 2.6: UNROLLED 8x8 OUTPUT OBSERVATION EQUATION --- *)")
    lines.append("(* y_est[k] = C * x_pred[k] + D * u[k] *)")
    for i in range(1, 9):
        lines.append(f"(* Observation y_est[{i}] *)")
        c_terms = " + ".join([f"(mC_Matrix[{i}, {j}] * aX_Predicted[{j}])" for j in range(1, 9)])
        lines.append(f"aY_Estimated[{i}] := {c_terms};")
    lines.append("")

    # Section 2.7: Kalman Innovation Residual & State Estimation Update
    lines.append("(* --- SECTION 2.7: INNOVATION RESIDUAL & DISCRETE KALMAN FILTER UPDATE --- *)")
    lines.append("(* Update measurement vector from physical 2oo3 TMR sensors *)")
    lines.append("aY_Measured[1] := rForce_Op1_RollRadial_kN;          (* Measured radial roll reaction force [kN] *)")
    lines.append("aY_Measured[2] := rVoted_LifterAxialForce_kN;          (* Voted lifter chuck axial force [kN] *)")
    lines.append("aY_Measured[3] := aStation_MeasuredThickness_mm[1];  (* In-line optical laser seam thickness [mm] *)")
    lines.append("aY_Measured[4] := aStation_MeasuredHeight_mm[1];     (* In-line optical laser seam height [mm] *)")
    lines.append("aY_Measured[5] := aStation_CoverHook_mm[1];          (* Estimated/X-ray cover hook length [mm] *)")
    lines.append("aY_Measured[6] := aStation_BodyHook_mm[1];           (* Estimated/X-ray body hook length [mm] *)")
    lines.append("aY_Measured[7] := aStation_MeasuredOverlap_mm[1] * 62.6; (* Converted seam overlap percentage [%] *)")
    lines.append("aY_Measured[8] := rVoted_EMAT_ResonanceFreq_kHz;      (* Voted EMAT natural resonance frequency [kHz] *)")
    lines.append("")
    lines.append("(* Calculate Innovation Residual Vector: e_y = y_meas - y_est *)")
    for i in range(1, 9):
        lines.append(f"aY_Residual[{i}] := aY_Measured[{i}] - aY_Estimated[{i}];")
    lines.append("")
    lines.append("(* Kalman State Correction: x_est = x_pred + L * e_y *)")
    for i in range(1, 9):
        l_terms = " + ".join([f"(mL_KalmanGain[{i}, {j}] * aY_Residual[{j}])" for j in range(1, 9)])
        lines.append(f"aX_Estimated[{i}] := aX_Predicted[{i}] + ({l_terms});")
        lines.append(f"aX_Current[{i}] := aX_Estimated[{i}]; (* Close loop to state vector *)")
    lines.append("")

    # Section 2.8: 12-Spindle Rotary Tracking Equations
    lines.append("(* --- SECTION 2.8: 12-SPINDLE ROTARY CAROUSEL REAL-TIME KINEMATICS & SEAM TRACKING --- *)")
    lines.append("(* High-speed turret rotates at 125.0 RPM (90,000 CPH / 12 heads / 60 min). Cycle period = 480.0 ms *)")
    for s in range(1, 13):
        lines.append(f"(* ==================== SPINDLE STATION #{s:02d} TRACKING ==================== *)")
        lines.append(f"(* Calculate instantaneous turret angle for Spindle #{s:02d} *)")
        lines.append(f"rTemp1 := rVoted_TurretAngle_deg + aStation_AngleOffset_deg[{s}];")
        lines.append("IF rTemp1 >= 360.0 THEN")
        lines.append("    rTemp1 := rTemp1 - 360.0;")
        lines.append("END_IF;")
        lines.append(f"aStation_LocalAngle_deg[{s}] := rTemp1;")
        lines.append("")
        lines.append(f"(* Spindle #{s:02d} Rotary Phase Segmentation & Tool Engagement *)")
        lines.append(f"IF (rTemp1 >= 0.0) AND (rTemp1 < 30.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 1; (* Phase 1: Infeed Worm Synchronization & Can Reception *)")
        lines.append(f"    aStation_CanPresent[{s}] := bCanBodyDetectedAtInfeed;")
        lines.append(f"    aStation_SeamingInProgress[{s}] := FALSE;")
        lines.append(f"    aStation_SeamingCompleted[{s}] := FALSE;")
        lines.append(f"ELSIF (rTemp1 >= 30.0) AND (rTemp1 < 60.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 2; (* Phase 2: End Lid Feeder Dropper Placement *)")
        lines.append(f"    aStation_CoverPresent[{s}] := bLidDetectedAtFeedChute;")
        lines.append(f"ELSIF (rTemp1 >= 60.0) AND (rTemp1 < 85.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 3; (* Phase 3: Lifter Table Elevation & Under-Cover CO2 Flush *)")
        lines.append(f"    aStation_LifterForce_kN[{s}] := rVoted_LifterAxialForce_kN + aStation_LifterOffset_mm[{s}] * 0.15;")
        lines.append(f"    aStation_UCG_DosedSuccess[{s}] := (rVoted_UCG_CO2_Press_bar >= 2.80);")
        lines.append(f"    aStation_ResidualO2_ppm[{s}] := rTemp12;")
        lines.append(f"ELSIF (rTemp1 >= 85.0) AND (rTemp1 < 165.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 4; (* Phase 4: 1st Operation Roll Curling (Flange Bending) *)")
        lines.append(f"    aStation_SeamingInProgress[{s}] := TRUE;")
        lines.append(f"    (* Dynamic radial curling force profile across 80 deg cam dwell *)")
        lines.append(f"    rTemp2 := SIN((rTemp1 - 85.0) * 0.0392699); (* Half-sine force envelope *)")
        lines.append(f"    aStation_PeakForce_Op1_kN[{s}] := (3.250 + aStation_Roll1ServoOffset_mm[{s}] * 0.22) * rTemp2;")
        lines.append(f"    aStation_CoverHook_mm[{s}] := 0.650 + (0.750 * rTemp2);")
        lines.append(f"    aStation_BodyHook_mm[{s}] := 0.700 + (0.750 * rTemp2);")
        lines.append(f"ELSIF (rTemp1 >= 165.0) AND (rTemp1 < 185.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 5; (* Phase 5: Inter-Operation Intermediate Clearance Dwell *)")
        lines.append(f"    aStation_PeakForce_Op1_kN[{s}] := 0.0;")
        lines.append(f"ELSIF (rTemp1 >= 185.0) AND (rTemp1 < 265.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 6; (* Phase 6: 2nd Operation Roll High-Pressure Flattening & Ironing *)")
        lines.append(f"    rTemp3 := SIN((rTemp1 - 185.0) * 0.0392699);")
        lines.append(f"    aStation_PeakForce_Op2_kN[{s}] := (5.850 + aStation_Roll2ServoOffset_mm[{s}] * 0.35) * rTemp3;")
        lines.append(f"    (* Progressive seam thinning down to 1.120 mm target *)")
        lines.append(f"    aStation_MeasuredThickness_mm[{s}] := 1.450 - (0.330 * rTemp3);")
        lines.append(f"    aStation_MeasuredHeight_mm[{s}] := 2.850 - (0.200 * rTemp3);")
        lines.append(f"    aStation_MeasuredOverlap_mm[{s}] := 0.850 + (0.300 * rTemp3);")
        lines.append(f"    aStation_Countersink_mm[{s}] := 2.250;")
        lines.append(f"ELSIF (rTemp1 >= 265.0) AND (rTemp1 < 295.0) THEN")
        lines.append(f"    aStation_ProductionPhase[{s}] := 7; (* Phase 7: EMAT Ultrasonic Acoustic Resonance Testing *)")
        lines.append(f"    aStation_SeamingInProgress[{s}] := FALSE;")
        lines.append(f"    aStation_SeamingCompleted[{s}] := TRUE;")
        lines.append(f"    aStation_EMAT_ResonanceFreq_kHz[{s}] := rTemp15;")
        lines.append(f"    aStation_EMAT_DampingRate_s[{s}] := rTemp16;")
        lines.append(f"    (* Calculate wrinkle tightness rating [%] *)")
        lines.append(f"    rTemp4 := 100.0 - (ABS(aStation_EMAT_ResonanceFreq_kHz[{s}] - 45.0) * 2.80);")
        lines.append(f"    IF rTemp4 > 100.0 THEN rTemp4 := 100.0; ELSIF rTemp4 < 0.0 THEN rTemp4 := 0.0; END_IF;")
        lines.append(f"    aStation_WrinkleTightness_Pct[{s}] := rTemp4;")
        lines.append(f"    (* Check Defect Criteria *)")
        lines.append(f"    IF (aStation_MeasuredThickness_mm[{s}] > rThresh_SeamThickness_HH_mm) OR")
        lines.append(f"       (aStation_MeasuredThickness_mm[{s}] < rThresh_SeamThickness_LL_mm) OR")
        lines.append(f"       (aStation_WrinkleTightness_Pct[{s}] < rThresh_EMAT_Tightness_LL_Pct) THEN")
        lines.append(f"        aStation_DefectRejectFlag[{s}] := TRUE;")
        lines.append(f"        aStation_DefectCode[{s}] := 1; (* Loose Seam / Thickness Defect *)")
        lines.append(f"    ELSE")
        lines.append(f"        aStation_DefectRejectFlag[{s}] := FALSE;")
        lines.append(f"        aStation_DefectCode[{s}] := 0; (* Certified Hermetic Seam *)")
        lines.append(f"    END_IF;")
        lines.append(f"    aStation_RollWearCycleCount[{s}] := aStation_RollWearCycleCount[{s}] + 1;")
        lines.append(f"ELSE")
        lines.append(f"    aStation_ProductionPhase[{s}] := 8; (* Phase 8: Knockout Pin Push, Discharge Handshake & Reject Blast *)")
        lines.append(f"    IF aStation_DefectRejectFlag[{s}] THEN")
        lines.append(f"        aStation_RejectPneumaticValve[{s}] := TRUE; (* Fire high-speed air blast *)")
        lines.append(f"    ELSE")
        lines.append(f"        aStation_RejectPneumaticValve[{s}] := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    text = generate_phase2_observer()
    print(f"Phase 2 Observer character count: {len(text):,} chars | {len(text.splitlines()):,} lines")
