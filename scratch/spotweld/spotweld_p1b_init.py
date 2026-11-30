#!/usr/bin/env python3
"""
scratch/spotweld/spotweld_p1b_init.py
Generates the Cold-Start Initialization logic:
- Discrete State-Space Matrices: matA_SS (8x8), matB_SS (8x2), matC_SS (4x8), matD_SS (4x2), matL_Kalman (8x4)
- MPC Weighting Matrices: matQ_StateWeights (8x8), matR_InputWeights (2x2), matP_TerminalWeights (8x8)
- Dynamic Resistance Reference UIR Profile: arrMasterUIR_RefProfile_uOhm (64 entries)
- Dynamic Gun Force Reference Profile: arrMasterForce_RefProfile_kN (64 entries)
- SPC History Buffers and Cap Wear Model Initialization
"""

def generate_cold_start_init() -> str:
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1B: CYBER-PHYSICAL MODEL MATRICES & DYNAMIC UIR REFERENCE PROFILE INITIALIZATION             *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("IF NOT bInitialized THEN")
    lines.append("    (* --- Discrete State-Space Transition Matrix matA_SS (8x8) [Sampling Time Ts = 1.0 ms] --- *)")
    lines.append("    (* State Vector x = [T_nugget, T_cap, d_nugget, s_disp, R_contact, R_bulk, R_dynamic, F_piezo]^T *)")
    
    # 8x8 matA_SS entries
    # Physical dynamics:
    # Row 1: T_nugget thermal accumulation: decay 0.985 (cooling into sheet/cap), coupling to T_cap 0.012, coupling to bulk res 0.045
    # Row 2: T_cap copper electrode tip thermal accumulation: decay 0.910 (intense water cooling), coupling to T_nugget 0.065
    # Row 3: d_nugget molten pool expansion: decay 0.998, driven by T_nugget (above melt) 0.0035, hindered by force -0.0012
    # Row 4: s_disp thermal expansion displacement: coupling to T_nugget 0.018, decay 0.965, force compliance -0.008
    # Row 5: R_contact interface contact resistance: rapid breakdown decay 0.820, force breakdown -0.055
    # Row 6: R_bulk solid/liquid steel resistance: temp coefficient coupling 0.075, decay 0.970
    # Row 7: R_dynamic total resistance: sum coupling from contact (0.45) and bulk (0.52), decay 0.990
    # Row 8: F_piezo dynamic force mechanical compliance: spring-damper decay 0.940, thermal expansion back-reaction 0.060
    
    a_values = [
        [0.9852, 0.0125, 0.0000, 0.0000, 0.0000, 0.0450, 0.0000, -0.0020], # Row 1: T_nugget
        [0.0650, 0.9100, 0.0000, 0.0000, 0.0000, 0.0085, 0.0000,  0.0000], # Row 2: T_cap
        [0.0035, 0.0000, 0.9980, 0.0000, 0.0000, 0.0000, 0.0000, -0.0012], # Row 3: d_nugget
        [0.0185, 0.0020, 0.0150, 0.9650, 0.0000, 0.0000, 0.0000, -0.0085], # Row 4: s_disp
        [0.0000, 0.0000, 0.0000, 0.0000, 0.8200, 0.0000, 0.0000, -0.0550], # Row 5: R_contact
        [0.0750, 0.0000, 0.0120, 0.0000, 0.0000, 0.9700, 0.0000,  0.0000], # Row 6: R_bulk
        [0.0000, 0.0000, 0.0000, 0.0000, 0.4500, 0.5200, 0.0200, -0.0150], # Row 7: R_dynamic
        [0.0000, 0.0000, 0.0000, 0.0600, 0.0000, 0.0000, 0.0000,  0.9400]  # Row 8: F_piezo
    ]
    
    for r in range(8):
        for c in range(8):
            val = a_values[r][c]
            lines.append(f"    matA_SS[{r+1}, {c+1}] := {val:.4f}; (* Row {r+1}, Col {c+1}: Transition element *)")
            
    lines.append("")
    lines.append("    (* --- Discrete Input Gain Matrix matB_SS (8x2) --- *)")
    lines.append("    (* Input u = [I_weld_squared (kA^2), F_servo_demand (kN)]^T *)")
    b_values = [
        [0.0850,  0.0000], # Row 1: T_nugget heating from I^2 * R
        [0.0150,  0.0000], # Row 2: T_cap heating from I^2 * R_tip
        [0.0042, -0.0015], # Row 3: d_nugget growth from Joulean heat vs mechanical squeeze
        [0.0080, -0.0120], # Row 4: s_disp thermal expansion vs servo mechanical squash
        [-0.0450, -0.0850],# Row 5: R_contact rapid collapse under current asperity melt and clamp force
        [0.0220,  0.0000], # Row 6: R_bulk positive resistance heating from current
        [0.0120, -0.0650], # Row 7: R_dynamic net response
        [0.0000,  0.0600]  # Row 8: F_piezo direct electric actuator servo force feed
    ]
    for r in range(8):
        for c in range(2):
            val = b_values[r][c]
            lines.append(f"    matB_SS[{r+1}, {c+1}] := {val:.4f}; (* Input gain state {r+1}, input {c+1} *)")

    lines.append("")
    lines.append("    (* --- Discrete Output Measurement Matrix matC_SS (4x8) --- *)")
    lines.append("    (* Output y = [U_tip (V), F_measured (kN), s_measured (um), R_dynamic (uOhm)]^T *)")
    c_values = [
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0115, 0.0000], # Output 1: U_tip proportional to R_dynamic * I_nom
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000], # Output 2: F_measured directly from F_piezo
        [0.0000, 0.0000, 0.0000, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000], # Output 3: s_measured directly from s_disp
        [0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, 1.0000, 0.0000]  # Output 4: R_dynamic directly from R_dynamic state
    ]
    for r in range(4):
        for c in range(8):
            val = c_values[r][c]
            lines.append(f"    matC_SS[{r+1}, {c+1}] := {val:.4f}; (* Measurement map output {r+1}, state {c+1} *)")

    lines.append("")
    lines.append("    (* --- Discrete Feedthrough Matrix matD_SS (4x2) --- *)")
    d_values = [
        [0.0000, 0.0000],
        [0.0000, 0.0000],
        [0.0000, 0.0000],
        [0.0000, 0.0000]
    ]
    for r in range(4):
        for c in range(2):
            val = d_values[r][c]
            lines.append(f"    matD_SS[{r+1}, {c+1}] := {val:.4f}; (* Direct feedthrough {r+1}, {c+1} *)")

    lines.append("")
    lines.append("    (* --- Kalman / Luenberger Observer Filter Gain Matrix matL_Kalman (8x4) --- *)")
    l_values = [
        [0.1250, 0.0050, 0.0850, 0.1450], # State 1: T_nugget
        [0.0850, 0.0020, 0.0250, 0.0650], # State 2: T_cap
        [0.0150, 0.0080, 0.1100, 0.0350], # State 3: d_nugget
        [0.0050, 0.0120, 0.2500, 0.0200], # State 4: s_disp
        [0.0450, 0.0180, 0.0100, 0.3200], # State 5: R_contact
        [0.0650, 0.0100, 0.0150, 0.2800], # State 6: R_bulk
        [0.0800, 0.0150, 0.0200, 0.4500], # State 7: R_dynamic
        [0.0020, 0.3500, 0.0450, 0.0100]  # State 8: F_piezo
    ]
    for r in range(8):
        for c in range(4):
            val = l_values[r][c]
            lines.append(f"    matL_Kalman[{r+1}, {c+1}] := {val:.4f}; (* Observer correction gain state {r+1}, meas {c+1} *)")

    lines.append("")
    lines.append("    (* --- MPC State Weighting Matrix matQ_StateWeights (8x8) --- *)")
    for r in range(8):
        for c in range(8):
            if r == c:
                # Diagonal weights: penalize nugget temp error (5.0), cap temp (1.0), nugget diam (25.0), dynamic res (10.0), gun force (8.0)
                diag_w = [5.0, 1.0, 25.0, 4.0, 2.0, 3.0, 10.0, 8.0][r]
                lines.append(f"    matQ_StateWeights[{r+1}, {c+1}] := {diag_w:.2f}; (* Diagonal state tracking penalty x{r+1} *)")
            else:
                lines.append(f"    matQ_StateWeights[{r+1}, {c+1}] := 0.00; (* Off-diagonal decouple *)")

    lines.append("")
    lines.append("    (* --- MPC Actuator Effort Weighting Matrix matR_InputWeights (2x2) --- *)")
    lines.append("    matR_InputWeights[1, 1] := 0.15; (* Penalty on MFDC primary current slew rate / energy [kA^-2] *)")
    lines.append("    matR_InputWeights[1, 2] := 0.00; (* Cross-term decouple *)")
    lines.append("    matR_InputWeights[2, 1] := 0.00; (* Cross-term decouple *)")
    lines.append("    matR_InputWeights[2, 2] := 0.45; (* Penalty on servo gun electric actuator force slew [kN^-2] *)")

    lines.append("")
    lines.append("    (* --- MPC Terminal Cost Matrix matP_TerminalWeights (8x8, Riccati Algebraic Solution) --- *)")
    for r in range(8):
        for c in range(8):
            if r == c:
                diag_p = [12.5, 2.5, 65.0, 9.5, 4.0, 6.0, 28.0, 18.0][r]
                lines.append(f"    matP_TerminalWeights[{r+1}, {c+1}] := {diag_p:.2f}; (* Terminal cost Riccati weight x{r+1} *)")
            else:
                lines.append(f"    matP_TerminalWeights[{r+1}, {c+1}] := 0.00; (* Terminal off-diagonal decouple *)")

    lines.append("")
    lines.append("    (* --- Master Golden Dynamic Resistance Profile arrMasterUIR_RefProfile_uOhm (64 Points) --- *)")
    lines.append("    (* Stages: Cold contact breakdown (0..7), bulk heating peak (8..24), nugget melt drop (25..45), temper (46..55), hold (56..63) *)")
    
    # 64 points of dynamic resistance
    uir_profile = [
        # 0..7: Cold contact collapse: 145 down to 96 uOhm
        145.0, 138.5, 128.0, 118.5, 110.0, 103.5, 98.0, 95.5,
        # 8..24: Solid-state Joulean heating, positive temp coefficient dR/dT > 0: 96 up to 164 uOhm peak
        97.0, 101.5, 107.0, 113.5, 120.0, 127.5, 135.0, 142.5,
        149.0, 154.5, 159.0, 162.0, 164.0, 164.5, 163.5, 161.0, 157.0,
        # 25..45: Nugget nucleation & molten pool enlargement (dR/dt < 0): 157 down to 104 uOhm
        152.0, 146.5, 141.0, 136.0, 131.5, 127.0, 123.0, 119.5,
        116.5, 114.0, 112.0, 110.5, 109.0, 107.8, 106.8, 105.9,
        105.1, 104.5, 104.0, 103.6, 103.3,
        # 46..55: Post-heat temper pulse plateau: 105 to 110 uOhm
        104.0, 105.5, 107.0, 108.5, 109.5, 110.0, 109.5, 108.0, 106.0, 103.5,
        # 56..63: Hold solidification cooling phase: 100 down to 65 uOhm
        98.0, 92.5, 86.0, 80.0, 74.5, 70.0, 66.5, 64.0
    ]
    
    for idx, r_val in enumerate(uir_profile):
        lines.append(f"    arrMasterUIR_RefProfile_uOhm[{idx}] := {r_val:.1f}; (* Step {idx:02d}: Target UIR dynamic resistance [uOhm] *)")

    lines.append("")
    lines.append("    (* --- Master Golden Dynamic Servo Gun Force Profile arrMasterForce_RefProfile_kN (64 Points) --- *)")
    lines.append("    (* Stages: Squeeze pre-force (0..7), main weld expansion compensation (8..45), temper (46..55), hold forge (56..63) *)")
    force_profile = [
        # 0..7: Squeeze ramp from 3.2 to 4.2 kN
        3.20, 3.45, 3.70, 3.90, 4.05, 4.15, 4.20, 4.20,
        # 8..24: Main weld thermal expansion tracking: 4.20 rising to 4.65 kN
        4.22, 4.25, 4.30, 4.35, 4.40, 4.45, 4.50, 4.55,
        4.58, 4.61, 4.63, 4.65, 4.65, 4.64, 4.62, 4.60, 4.58,
        # 25..45: Molten pool expansion plateau & stabilization: 4.58 down to 4.45 kN
        4.55, 4.53, 4.50, 4.48, 4.46, 4.45, 4.45, 4.45,
        4.45, 4.45, 4.45, 4.45, 4.46, 4.47, 4.48, 4.49,
        4.50, 4.51, 4.52, 4.53, 4.54,
        # 46..55: Temper pulse force: 4.55 to 4.75 kN
        4.56, 4.58, 4.60, 4.65, 4.70, 4.72, 4.74, 4.75, 4.75, 4.75,
        # 56..63: Solidification forge force boost: 4.80 to 5.20 kN
        4.85, 4.95, 5.05, 5.15, 5.20, 5.20, 5.20, 5.20
    ]
    for idx, f_val in enumerate(force_profile):
        lines.append(f"    arrMasterForce_RefProfile_kN[{idx}] := {f_val:.2f}; (* Step {idx:02d}: Target servo gun clamping force [kN] *)")

    lines.append("")
    lines.append("    (* --- Sliding Window SPC Quality History Initial Buffers (32 Samples) --- *)")
    for s in range(1, 33):
        lines.append(f"    arrWeldEnergyHistory_Joules[{s}] := 2850.0; (* Seed sample {s:02d}: Nominal Joulean energy [J] *)")
        lines.append(f"    arrDynamicResPeakHistory_uOhm[{s}] := 164.5; (* Seed sample {s:02d}: Nominal dynamic peak resistance [uOhm] *)")

    lines.append("")
    lines.append("    (* --- Estimated Initial State Vectors for Robots 1 to 4 --- *)")
    for r_num in range(1, 5):
        lines.append(f"    vecX_StateEst_R{r_num}[1] := 25.0;  (* T_nugget initial room temperature [deg C] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[2] := 20.0;  (* T_cap initial electrode copper temperature [deg C] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[3] := 0.0;   (* d_nugget initial diameter [mm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[4] := 0.0;   (* s_disp initial thermal expansion displacement [um] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[5] := 145.0; (* R_contact initial interface resistance [uOhm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[6] := 65.0;  (* R_bulk initial solid sheet resistance [uOhm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[7] := 145.0; (* R_dynamic initial composite resistance [uOhm] *)")
        lines.append(f"    vecX_StateEst_R{r_num}[8] := 0.0;   (* F_piezo initial open gun force [kN] *)")

    lines.append("")
    lines.append("    bInitialized := TRUE; (* Initialization completed successfully *)")
    lines.append("END_IF;")
    lines.append("")
    
    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_cold_start_init()
    print(f"Generated Cold-Start Init Block: {len(content):,} characters")
