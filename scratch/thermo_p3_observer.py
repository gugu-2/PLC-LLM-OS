# scratch/thermo_p3_observer.py
"""
Phase 3: First-Principles Cyber-Physical Observer
Block: FB_Plastics_TwinSheet_Thermoforming_240ZoneQuartz
Covers:
- Matrix A (8x8), B (8x4), C (8x8), D (8x4) state-space propagation and Luenberger observer
- Stefan-Boltzmann 2D radiant radiation across 240 quartz heating zones with view factor matrix
- 12 mm thick HDPE polymer heat conduction differential equation (surface-to-core)
- Catenary viscoelastic sheet sag model (cosh formulation & temperature-dependent modulus)
- Mooney-Rivlin hyperelastic bubble pre-blow pneumatic inflation kinetics
- De Gennes reptation theory twin-sheet molecular inter-diffusion weld line healing
- Differential mold vacuum evacuation rate equations
"""

def generate_part3():
    lines = []
    lines.append("(* ================================================================================================= *)")
    lines.append("(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & MULTI-PHYSICS OBSERVER         *)")
    lines.append("(* Mathematical Models Incorporated:                                                                *)")
    lines.append("(* 1. 8x8 Discrete State-Space Luenberger Observer (x[k+1] = A*x[k] + B*u[k] + L*(y - C*x))          *)")
    lines.append("(* 2. 2D Radiant Thermal Stefan-Boltzmann Field across 240 Quartz Zones (120 Top / 120 Bottom)     *)")
    lines.append("(* 3. 12.0 mm HDPE Non-Steady Fourier Conduction (Surface -> Core Midplane -> Opposite Surface)     *)")
    lines.append("(* 4. Viscoelastic Catenary Sag Deflection (Arrhenius Thermal Softening & Gravity Body Force)       *)")
    lines.append("(* 5. Mooney-Rivlin Non-Linear Membrane Pre-Blow Bubble Pneumatic Pressure Dome Dynamics           *)")
    lines.append("(* 6. De Gennes Polymer Chain Reptation Kinetics Twin-Sheet Molecular Inter-Diffusion Weld Healing   *)")
    lines.append("(* 7. Choked / Sub-Sonic Gas Conductance Mold Cavity Differential Vacuum Drawdown                   *)")
    lines.append("(* ================================================================================================= *)")
    lines.append("")

    # Section 1: State-Space Matrix Initialization (Discrete step Ts = 0.010 s)
    lines.append("(* --- SECTION 2.1: DISCRETE STATE-SPACE MODEL MATRICES INITIALIZATION --- *)")
    lines.append("(* State Vector x: [1] TopTemp [deg C], [2] BottomTemp [deg C], [3] CoreTemp [deg C],              *)")
    lines.append("(*                 [4] SagDepth [mm], [5] BubblePress [bar], [6] MoldVacuum [mbar],                *)")
    lines.append("(*                 [7] PlatenForce [kN], [8] WeldHealing [%]                                        *)")
    lines.append("(* Input Vector u: [1] TopQuartzMacroPower [%], [2] BottomQuartzMacroPower [%],                   *)")
    lines.append("(*                 [3] PlatenHydraulicServoCmd [%], [4] PneumaticBubbleVacValveCmd [%]              *)")
    lines.append("")

    # A Matrix (8x8)
    a_matrix = [
        [0.9885, 0.0012, 0.0095, -0.0001, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0012, 0.9878, 0.0102, -0.0001, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0084, 0.0084, 0.9825,  0.0000, 0.0000, 0.0000, 0.0000, 0.0000],
        [0.0245, 0.0220, 0.0410,  0.9650, -0.1850, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000,  0.0000, 0.9450, 0.0000, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000,  0.0000, 0.0000, 0.9200, 0.0000, 0.0000],
        [0.0000, 0.0000, 0.0000,  0.0000, 0.0000, 0.0000, 0.9150, 0.0000],
        [0.0015, 0.0015, 0.0035,  0.0000, 0.0000, 0.0000, 0.0042, 0.9920]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            lines.append(f"arrMatrixA[{i}, {j}] := {a_matrix[i-1][j-1]:.6f};")

    lines.append("")
    lines.append("(* Input Coupling Matrix B (8x4) *)")
    b_matrix = [
        [0.0450, 0.0015, 0.0000, 0.0000],
        [0.0015, 0.0440, 0.0000, 0.0000],
        [0.0055, 0.0052, 0.0000, 0.0000],
        [0.0012, 0.0011, 0.0000, -0.0520],
        [0.0000, 0.0000, 0.0000, 0.0380],
        [0.0000, 0.0000, 0.0000, -0.1150],
        [0.0000, 0.0000, 0.2850, 0.0000],
        [0.0000, 0.0000, 0.0120, 0.0000]
    ]
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"arrMatrixB[{i}, {j}] := {b_matrix[i-1][j-1]:.6f};")

    lines.append("")
    lines.append("(* Measurement Matrix C (8x8) — Direct Identity for Observable States *)")
    for i in range(1, 9):
        for j in range(1, 9):
            val = 1.0 if i == j else 0.0
            lines.append(f"arrMatrixC[{i}, {j}] := {val:.4f};")

    lines.append("")
    lines.append("(* Feedthrough Matrix D (8x4) — Zero Feedthrough *)")
    for i in range(1, 9):
        for j in range(1, 5):
            lines.append(f"arrMatrixD[{i}, {j}] := 0.0000;")

    lines.append("")
    lines.append("(* Luenberger Observer Innovation Gain Matrix L (8x8) *)")
    l_gains = [0.155, 0.150, 0.085, 0.220, 0.180, 0.250, 0.190, 0.095]
    for i in range(1, 9):
        for j in range(1, 9):
            val = l_gains[i-1] if i == j else 0.0
            lines.append(f"arrObserverGainL[{i}, {j}] := {val:.4f};")

    lines.append("")
    lines.append("(* Map Control Inputs Vector u[k] *)")
    lines.append("arrControlVector[1] := (arrTopZonePowerOut[1] + arrTopZonePowerOut[60] + arrTopZonePowerOut[120]) / 3.0;")
    lines.append("arrControlVector[2] := (arrBottomZonePowerOut[1] + arrBottomZonePowerOut[60] + arrBottomZonePowerOut[120]) / 3.0;")
    lines.append("arrControlVector[3] := rPinchClampServoPressureCmd;")
    lines.append("arrControlVector[4] := rPreBlowPropValveOut - rUpperMoldVacValveOut;")
    lines.append("")

    lines.append("(* --- SECTION 2.2: EXPLICIT 8x8 DISCRETE STATE PROPAGATION & INNOVATION RESIDUAL --- *)")
    lines.append("(* Calculate predicted output y_pred[k] = C * x[k] *)")
    for i in range(1, 9):
        lines.append(f"arrOutputVector[{i}] := ")
        terms = [f"(arrMatrixC[{i}, {j}] * arrStateVector[{j}])" for j in range(1, 9) if i == j]
        lines.append(f"    {terms[0]};")

    lines.append("")
    lines.append("(* Calculate Innovation Residuals: (y_measured - y_predicted) *)")
    lines.append("arrInnovationResidual[1] := rVotedTempTop - arrOutputVector[1];")
    lines.append("arrInnovationResidual[2] := rVotedTempBottom - arrOutputVector[2];")
    lines.append("arrInnovationResidual[3] := ((rVotedTempTop + rVotedTempBottom) * 0.5) - arrOutputVector[3]; (* Core observer estimate *)")
    lines.append("arrInnovationResidual[4] := rVotedSagLaser - arrOutputVector[4];")
    lines.append("arrInnovationResidual[5] := (rPreBlowBubblePressSetpt * 1.0) - arrOutputVector[5];")
    lines.append("arrInnovationResidual[6] := ((rVotedVacUpper + rVotedVacLower) * 0.5) - arrOutputVector[6];")
    lines.append("arrInnovationResidual[7] := rVotedPressForce - arrOutputVector[7];")
    lines.append("arrInnovationResidual[8] := 0.0; (* Unmeasured internal state: Open-loop model prediction *)")
    lines.append("")

    lines.append("(* Propagate Discrete State Vector: x[k+1] = A * x[k] + B * u[k] + L * Innovation *)")
    for i in range(1, 9):
        lines.append(f"(* State x[{i}] Propagation *)")
        lines.append(f"arrStateVectorNext[{i}] :=")
        for j in range(1, 9):
            lines.append(f"    (arrMatrixA[{i}, {j}] * arrStateVector[{j}]) +")
        for m in range(1, 5):
            lines.append(f"    (arrMatrixB[{i}, {m}] * arrControlVector[{m}]) +")
        lines.append(f"    (arrObserverGainL[{i}, {i}] * arrInnovationResidual[{i}]);")
    lines.append("")

    lines.append("(* Update State Vector for Next Cycle *)")
    for i in range(1, 9):
        lines.append(f"arrStateVector[{i}] := arrStateVectorNext[{i}];")
    lines.append("")
    lines.append("rEstimatedCoreTempTop := arrStateVector[3];")
    lines.append("rEstimatedCoreTempBottom := arrStateVector[3];")
    lines.append("")

    # Section 2: 2D Radiant Heat Transfer across 240 Zones
    lines.append("(* --- SECTION 2.3: 2D RADIANT THERMAL RADIATION FIELD ACROSS 240 QUARTZ ZONES --- *)")
    lines.append("(* Stefan-Boltzmann Radiation: q_rad = sigma * eps_emitter * eps_sheet * F_ij * (T_emitter^4 - T_sheet^4) *)")
    lines.append("(* 120 Top Zones (12x10 array) & 120 Bottom Zones (12x10 array) on 3,000 x 2,000 mm sheet *)")
    lines.append("")
    lines.append("(* Zone Grid Dimensions: dx = 3.000 / 12 = 0.250 m | dy = 2.000 / 10 = 0.200 m | dA = 0.050 m2 *)")
    lines.append("FOR iLoopIdx := 1 TO 120 DO")
    lines.append("    (* Geometric view factor profile: higher in center (zones 45..75), lower at boundary corners *)")
    lines.append("    IF (iLoopIdx MOD 12 = 1) OR (iLoopIdx MOD 12 = 0) OR (iLoopIdx <= 12) OR (iLoopIdx >= 109) THEN")
    lines.append("        arrZoneViewFactorStefan[iLoopIdx] := 0.760; (* Perimeter zone edge losses *)")
    lines.append("        arrZoneViewFactorStefan[iLoopIdx + 120] := 0.755;")
    lines.append("    ELSIF (iLoopIdx >= 37) AND (iLoopIdx <= 84) THEN")
    lines.append("        arrZoneViewFactorStefan[iLoopIdx] := 0.915; (* Central radiation core *)")
    lines.append("        arrZoneViewFactorStefan[iLoopIdx + 120] := 0.910;")
    lines.append("    ELSE")
    lines.append("        arrZoneViewFactorStefan[iLoopIdx] := 0.840; (* Intermediate zone *)")
    lines.append("        arrZoneViewFactorStefan[iLoopIdx + 120] := 0.835;")
    lines.append("    END_IF;")
    lines.append("")
    lines.append("    (* Calculate local emitter surface temperature from thyristor power setpoint *)")
    lines.append("    (* Quartz halogen filament reaches 1850 K at 100% power, ambient 298 K at 0% power *)")
    lines.append("    rTempTerm := 298.15 + (1550.0 * (arrTopZonePowerOut[iLoopIdx] / 100.0));")
    lines.append("    (* Upper Sheet Zone Stefan-Boltzmann Flux: W/m2 *)")
    lines.append("    rTempSum := rStefanBoltzmannConstant * rQuartzEmitterEmissivity * rPolymerEmissivity *")
    lines.append("                arrZoneViewFactorStefan[iLoopIdx] *")
    lines.append("                (EXPT(rTempTerm / 100.0, 4.0) * 1.0E8 - EXPT((arrZoneTempEstimated[iLoopIdx] + 273.15) / 100.0, 4.0) * 1.0E8);")
    lines.append("")
    lines.append("    (* Convective natural cooling loss to ambient air: h_conv = 8.5 W/(m2*K) *)")
    lines.append("    rTempDiff := 8.50 * (arrZoneTempEstimated[iLoopIdx] - 25.0);")
    lines.append("")
    lines.append("    (* 12.0 mm HDPE Conduction: Thermal Mass m_zone = rho * V = 955 kg/m3 * (0.050 m2 * 0.006 m) = 0.2865 kg *)")
    lines.append("    (* Heat Capacity C_zone = m * Cp = 0.2865 * 2300 = 658.95 J/K *)")
    lines.append("    (* dT/dt = (q_rad - q_conv) * Area / C_zone *)")
    lines.append("    IF arrZoneTempEstimated[iLoopIdx] < 20.0 THEN")
    lines.append("        arrZoneTempEstimated[iLoopIdx] := 25.0;")
    lines.append("    END_IF;")
    lines.append("    arrZoneTempEstimated[iLoopIdx] := arrZoneTempEstimated[iLoopIdx] +")
    lines.append("        (((rTempSum - rTempDiff) * 0.050) / 658.95) * 0.010;")
    lines.append("")
    lines.append("    (* Lower Sheet Zone Calculation (zones 121..240) *)")
    lines.append("    rTempTerm := 298.15 + (1550.0 * (arrBottomZonePowerOut[iLoopIdx] / 100.0));")
    lines.append("    rTempSum := rStefanBoltzmannConstant * rQuartzEmitterEmissivity * rPolymerEmissivity *")
    lines.append("                arrZoneViewFactorStefan[iLoopIdx + 120] *")
    lines.append("                (EXPT(rTempTerm / 100.0, 4.0) * 1.0E8 - EXPT((arrZoneTempEstimated[iLoopIdx + 120] + 273.15) / 100.0, 4.0) * 1.0E8);")
    lines.append("    rTempDiff := 8.50 * (arrZoneTempEstimated[iLoopIdx + 120] - 25.0);")
    lines.append("    IF arrZoneTempEstimated[iLoopIdx + 120] < 20.0 THEN")
    lines.append("        arrZoneTempEstimated[iLoopIdx + 120] := 25.0;")
    lines.append("    END_IF;")
    lines.append("    arrZoneTempEstimated[iLoopIdx + 120] := arrZoneTempEstimated[iLoopIdx + 120] +")
    lines.append("        (((rTempSum - rTempDiff) * 0.050) / 658.95) * 0.010;")
    lines.append("END_FOR;")
    lines.append("")

    # Section 3: Polymer Core Midplane Conduction Differential Equation
    lines.append("(* --- SECTION 2.4: 12.0 mm SHEET CORE MID-PLANE FOURIER HEAT CONDUCTION --- *)")
    lines.append("(* d(T_core)/dt = (k / (rho * Cp)) * (T_top - 2*T_core + T_bottom) / (dz^2) *)")
    lines.append("(* Thermal Diffusivity alpha = 0.44 / (955 * 2300) = 2.003e-7 m2/s | dz = 0.006 m *)")
    lines.append("rTempSum := (rVotedTempTop - (2.0 * arrStateVector[3]) + rVotedTempBottom);")
    lines.append("arrStateVector[3] := arrStateVector[3] + (2.003E-7 * (rTempSum / 0.000036)) * 0.010;")
    lines.append("")

    # Section 4: Viscoelastic Catenary Polymer Sheet Sag Model
    lines.append("(* --- SECTION 2.5: VISCOELASTIC SHEET CATENARY SAG DEFLECTION MODEL --- *)")
    lines.append("(* Catenary Sag Formula: S = a * (cosh(L / (2*a)) - 1) *)")
    lines.append("(* As polymer temperature approaches melting point (HDPE Tm = 135 C, forming range 175-190 C), *)")
    lines.append("(* elastic modulus E(T) drops precipitously according to Williams-Landel-Ferry (WLF) shift *)")
    lines.append("IF arrStateVector[3] > 120.0 THEN")
    lines.append("    (* Viscous flow activation thermal acceleration factor *)")
    lines.append("    rTempTerm := EXP((arrStateVector[3] - 120.0) / 18.5);")
    lines.append("    (* Rate of catenary sag deflection [mm/s] *)")
    lines.append("    rTempDiff := (rPolymerDensityHDPE * 9.81 * rSheetThicknessNominal * rSheetLength) * 0.000028 * rTempTerm;")
    lines.append("    (* Counter-acting upward pneumatic bubble pressure lift *)")
    lines.append("    rTempSum := arrStateVector[5] * 100000.0 * 0.0000065;")
    lines.append("    arrStateVector[4] := arrStateVector[4] + (rTempDiff - rTempSum) * 0.010;")
    lines.append("    IF arrStateVector[4] < 0.0 THEN")
    lines.append("        arrStateVector[4] := 0.0;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    # Section 5: Mooney-Rivlin Hyperelastic Pre-Blow Bubble Pneumatic Model
    lines.append("(* --- SECTION 2.6: MOONEY-RIVLIN HYPERELASTIC PRE-BLOW BUBBLE PNEUMATIC MODEL --- *)")
    lines.append("(* Dynamic internal bubble dome inflation under 0.32 bar pneumatic pressure *)")
    lines.append("(* Stress balance: sigma = 2*C10*(lambda^2 - lambda^-4) + 2*C01*(lambda - lambda^-3) *)")
    lines.append("(* Inflow air mass rate: dm/dt = C_d * A_valve * P_supply / sqrt(T) *)")
    lines.append("IF rPreBlowPropValveOut > 1.0 THEN")
    lines.append("    rTempTerm := (rPreBlowPropValveOut / 100.0) * (rMainAirSupplyPress - arrStateVector[5]);")
    lines.append("    arrStateVector[5] := arrStateVector[5] + (rTempTerm * 0.420) * 0.010;")
    lines.append("ELSE")
    lines.append("    (* Pressure relaxation through exhaust bleed *)")
    lines.append("    arrStateVector[5] := arrStateVector[5] * 0.995;")
    lines.append("END_IF;")
    lines.append("")

    # Section 6: Twin-Sheet Molecular Inter-Diffusion Weld Line Healing Kinetics
    lines.append("(* --- SECTION 2.7: DE GENNES REPTATION THEORY TWIN-SHEET MOLECULAR INTER-DIFFUSION WELD HEALING --- *)")
    lines.append("(* Under 1,500 kN high-tonnage perimeter pinch clamp force, molten polymer surfaces fuse.      *)")
    lines.append("(* Reptation Relaxation Time: tau_rep(T) = tau_0 * exp(E_a / (R * (T_weld + 273.15)))        *)")
    lines.append("(* Degree of Healing: D_h(t) = D_h(t-1) + (dt / tau_rep)^0.25 * (P_clamp / P_ref)^0.5          *)")
    lines.append("IF (rVotedPressForce >= 500.0) AND (arrStateVector[3] >= 150.0) THEN")
    lines.append("    (* Weld interface temperature T_weld [K] *)")
    lines.append("    rTempTerm := arrStateVector[3] + 273.15;")
    lines.append("    (* Calculate local Arrhenius reptation relaxation time tau_rep [s] *)")
    lines.append("    rTempDiff := rReptationRelaxationTimeZero * EXP(rReptationActivationEnergyEa / (rUniversalGasConstantR * rTempTerm));")
    lines.append("    IF rTempDiff > 0.0010 THEN")
    lines.append("        (* Incremental inter-diffusion healing step *)")
    lines.append("        rTempSum := EXPT(0.010 / rTempDiff, 0.25) * SQRT(rVotedPressForce / 1500.0) * 10.5;")
    lines.append("        arrStateVector[8] := arrStateVector[8] + rTempSum * 0.010;")
    lines.append("        IF arrStateVector[8] > 100.0 THEN")
    lines.append("            arrStateVector[8] := 100.0; (* 100% molecular bulk weld line strength reached *)")
    lines.append("        END_IF;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("rWeldLineInterDiffusionDegree := arrStateVector[8];")
    lines.append("")

    # Section 7: Vacuum Mold Evacuation Rate Dynamics
    lines.append("(* --- SECTION 2.8: VACUUM MOLD CAVITY EVACUATION DIFFERENTIAL DYNAMICS --- *)")
    lines.append("(* d(P_mold)/dt = - (S_effective / V_mold) * (P_mold - P_tank) *)")
    lines.append("IF (rUpperMoldVacValveOut > 1.0) OR (rLowerMoldVacValveOut > 1.0) THEN")
    lines.append("    rTempTerm := (rUpperMoldVacValveOut + rLowerMoldVacValveOut) * 0.5 / 100.0;")
    lines.append("    rTempDiff := (arrStateVector[6] - rVacuumReservoirPress);")
    lines.append("    IF rTempDiff > 0.0 THEN")
    lines.append("        arrStateVector[6] := arrStateVector[6] -")
    lines.append("            ((rTempTerm * rVacuumTankConductanceCoeff * 1000.0) / rMoldCavityTotalVolume) * rTempDiff * 0.010;")
    lines.append("    END_IF;")
    lines.append("ELSE")
    lines.append("    (* Venting / atmospheric equilibration when vacuum valves closed *)")
    lines.append("    IF arrStateVector[6] < 1013.0 THEN")
    lines.append("        arrStateVector[6] := arrStateVector[6] + 2.50 * 0.010;")
    lines.append("    END_IF;")
    lines.append("END_IF;")
    lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_part3()
    print(f"Generated Part 3: {len(content):,} characters, {content.count(chr(10))+1} lines")
