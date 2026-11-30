# scratch/cnc_p2_vars.py
# VAR ... END_VAR declarations for FB_Machining_5AxisCNC_GantrySpindleThermalLaserToolSettler

def get_var_block():
    lines = []
    def add(t=""): lines.append(t)

    add("VAR")
    add("    (* ========================================================================= *)")
    add("    (* 1. DISCRETE STATE-SPACE SYSTEM MATRICES (8x8 State-Space System)          *)")
    add("    (* States: x1=e_x1 [um], x2=e_skew [um], x3=e_y [um], x4=e_z [um],           *)")
    add("    (*         x5=Delta_z_th [um], x6=delta_rad [um], x7=Delta_h_film [um],     *)")
    add("    (*         x8=A_vib_chatter [um]                                            *)")
    add("    (* Controls: u1=v_x [m/min], u2=Delta_v_x2 [m/min], u3=v_y [m/min],          *)")
    add("    (*           u4=v_z [m/min], u5=Delta_Omega [rpm], u6=P_rail_valve [bar]    *)")
    add("    (* ========================================================================= *)")

    # A Matrix (8x8)
    A_mat = [
        [0.982400, 0.001250, 0.000180, 0.000045, -0.000120, 0.000030, 0.000050, -0.000150],
        [-0.045000, 0.965000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000120, 0.000000],
        [0.000210, 0.000000, 0.984500, 0.000150, -0.000085, 0.000042, 0.000045, -0.000120],
        [0.000050, 0.000000, 0.000120, 0.978200, -0.000450, 0.000065, 0.000080, -0.000210],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.998500, 0.000000, 0.000000, 0.000000],
        [0.000150, 0.000000, 0.000180, 0.000250, 0.000120, 0.945000, 0.000000, 0.085000],
        [0.000080, 0.000050, 0.000060, 0.000090, 0.000000, 0.000000, 0.962000, -0.001500],
        [-0.000500, 0.000000, -0.000650, -0.000950, 0.000000, 0.045000, -0.002000, 0.925000]
    ]
    for i in range(1, 9):
        for j in range(1, 9):
            add(f"    r_A{i}{j}                          : REAL := {A_mat[i-1][j-1]:.6f};")

    add("")
    add("    (* B Matrix (8x6) *)")
    B_mat = [
        [0.016500, 0.000850, 0.000000, 0.000000, 0.000000, 0.000025],
        [-0.001200, 0.018500, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.017200, 0.000000, 0.000000, 0.000030],
        [0.000000, 0.000000, 0.000000, 0.015800, 0.000000, 0.000045],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000002, 0.000000],
        [0.000450, 0.000000, 0.000520, 0.000680, 0.000045, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.008500],
        [-0.001500, 0.000000, -0.001850, -0.002400, -0.000120, -0.000500]
    ]
    for i in range(1, 9):
        for m in range(1, 7):
            add(f"    r_B{i}{m}                          : REAL := {B_mat[i-1][m-1]:.6f};")

    add("")
    add("    (* C Matrix (6x8) *)")
    C_mat = [
        [1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 1.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 1.000000, 1.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.085000, 0.000000, 0.450000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.520000, 0.000000]
    ]
    for p in range(1, 7):
        for j in range(1, 9):
            add(f"    r_C{p}{j}                          : REAL := {C_mat[p-1][j-1]:.6f};")

    add("")
    add("    (* D Matrix (6x6) *)")
    for p in range(1, 7):
        for m in range(1, 7):
            add(f"    r_D{p}{m}                          : REAL := 0.000000;")

    add("")
    add("    (* L Observer Kalman Gain Matrix (8x6) *)")
    L_mat = [
        [0.245000, 0.001500, 0.000000, 0.000000, 0.000050, 0.000120],
        [-0.012000, 0.285000, 0.000000, 0.000000, 0.000000, 0.000000],
        [0.000000, 0.000000, 0.238000, 0.000000, 0.000060, 0.000095],
        [0.000000, 0.000000, 0.000000, 0.225000, 0.000085, 0.000150],
        [0.000000, 0.000000, 0.000000, 0.045000, 0.000000, 0.000000],
        [0.000150, 0.000000, 0.000200, 0.000350, 0.315000, 0.000000],
        [0.000000, 0.000000, 0.000000, 0.000000, 0.000000, 0.265000],
        [-0.000800, 0.000000, -0.001100, -0.001500, 0.385000, -0.002500]
    ]
    for i in range(1, 9):
        for p in range(1, 7):
            add(f"    r_L{i}{p}                          : REAL := {L_mat[i-1][p-1]:.6f};")

    add("")
    add("    (* State-Space Vectors & Residuals *)")
    for i in range(1, 9):
        add(f"    r_x{i}_hat                         : REAL := 0.0; (* Estimated state {i} *)")
        add(f"    r_x{i}_pred                        : REAL := 0.0; (* Predicted state {i} *)")
        add(f"    r_x{i}_ref                         : REAL := 0.0; (* Target setpoint state {i} *)")
    for p in range(1, 7):
        add(f"    r_y{p}_meas                        : REAL := 0.0; (* Measured output {p} *)")
        add(f"    r_y{p}_est                         : REAL := 0.0; (* Model estimated output {p} *)")
        add(f"    r_ey{p}                            : REAL := 0.0; (* Output estimation residual {p} *)")
    for m in range(1, 7):
        add(f"    r_u{m}_cmd                         : REAL := 0.0; (* Computed control effort {m} *)")
        add(f"    r_u{m}_prev                        : REAL := 0.0; (* Prior step control effort {m} *)")
        add(f"    r_u{m}_prev2                       : REAL := 0.0; (* Two-step prior control effort {m} *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 2. UNROLLED RECEDING-HORIZON MPC PARAMETERS & TRAJECTORIES (N=8)           *)")
    add("    (* ========================================================================= *)")
    # Diagonal weights Q, R, P
    q_weights = [15.0, 35.0, 12.0, 18.0, 8.5, 4.2, 6.0, 25.0]
    for i in range(1, 9):
        add(f"    rMPC_Q{i}{i}                         : REAL := {q_weights[i-1]:.2f}; (* State penalty Q({i},{i}) *)")
    r_weights = [0.45, 0.85, 0.42, 0.48, 0.0015, 0.12]
    for m in range(1, 7):
        add(f"    rMPC_R{m}{m}                         : REAL := {r_weights[m-1]:.4f}; (* Control penalty R({m},{m}) *)")
    p_weights = [28.0, 65.0, 22.0, 32.0, 16.0, 8.0, 12.0, 48.0]
    for i in range(1, 9):
        add(f"    rMPC_P{i}{i}                         : REAL := {p_weights[i-1]:.2f}; (* Terminal cost P({i},{i}) *)")

    add("    rMPC_Alpha_PGD                     : REAL := 0.0125; (* Projected Gradient Descent step size *)")
    add("    rMPC_TotalCost_J                   : REAL := 0.0;    (* Evaluated cost function magnitude *)")
    add("    rMax_Jerk_Limit                    : REAL := 50.0;   (* Axis feed jerk slew rate limit [m/s3] *)")

    # MPC Unrolled Forward Trajectory Variables k=0..8
    add("")
    add("    (* MPC Forward State Trajectories x_i(k), Tracking Errors e_i(k), and Costates lambda_i(k) *)")
    for k in range(0, 9):
        for i in range(1, 9):
            add(f"    rMPC_x{i}_k{k}                       : REAL := 0.0; (* State x{i} at horizon step {k} *)")
            add(f"    rMPC_e{i}_k{k}                       : REAL := 0.0; (* Tracking error e{i} at horizon step {k} *)")
            add(f"    rMPC_lam{i}_k{k}                     : REAL := 0.0; (* Costate lambda{i} at horizon step {k} *)")

    # MPC Control Trajectories u_m(k) and Gradients for k=0..7
    add("")
    add("    (* MPC Control Trajectories u_m(k) and Gradient Vectors grad_J_u_m(k) *)")
    for k in range(0, 8):
        for m in range(1, 7):
            add(f"    rMPC_u{m}_k{k}                       : REAL := 0.0; (* Control u{m} at horizon step {k} *)")
            add(f"    rMPC_grad_u{m}_k{k}                  : REAL := 0.0; (* Gradient dJ/du{m} at step {k} *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 3. 16-ZONE ACTIVE STRUCTURAL THERMO-MECHANICAL EXPANSION MODEL PARAMETERS *)")
    add("    (* ========================================================================= *)")
    for i in range(1, 17):
        add(f"    rTh_Zone_{i:02d}_Cth                   : REAL := {1450.0 + (i*65.0):.1f}; (* Thermal capacitance zone {i:02d} [J/K] *)")
        add(f"    rTh_Zone_{i:02d}_Ramb                  : REAL := {0.085 + (i*0.004):.4f}; (* Thermal resistance to ambient [K/W] *)")
        add(f"    rTh_Zone_{i:02d}_Tbase                 : REAL := 20.00; (* Calibrated reference baseline temp [deg C] *)")
        add(f"    rTh_Zone_{i:02d}_DeltaT                : REAL := 0.00;  (* Online temperature elevation above baseline [K] *)")
        add(f"    rTh_Zone_{i:02d}_Qsource               : REAL := 0.00;  (* Online internal heat dissipation source [W] *)")
        add(f"    rTh_Zone_{i:02d}_T_filt                : REAL := 20.00; (* First-order filtered zone temperature [deg C] *)")

    # Sensitivity coefficients K_th for 16 zones
    for i in range(1, 17):
        add(f"    rK_th_X_{i:02d}                        : REAL := {(0.15 + (i%4)*0.08):.4f}; (* X-expansion sensitivity zone {i:02d} [um/K] *)")
        add(f"    rK_th_Y_{i:02d}                        : REAL := {(0.12 + ((i+1)%4)*0.07):.4f}; (* Y-expansion sensitivity zone {i:02d} [um/K] *)")
        add(f"    rK_th_Z_{i:02d}                        : REAL := {(0.25 + ((i+2)%4)*0.12):.4f}; (* Z-expansion sensitivity zone {i:02d} [um/K] *)")
        add(f"    rK_th_A_{i:02d}                        : REAL := {(0.05 + (i%3)*0.04):.4f}; (* A-tilt sensitivity zone {i:02d} [urad/K] *)")
        add(f"    rK_th_C_{i:02d}                        : REAL := {(0.04 + ((i+1)%3)*0.03):.4f}; (* C-yaw sensitivity zone {i:02d} [urad/K] *)")

    add("    rAlpha_Steel                       : REAL := 1.18E-5; (* Structural steel expansion coeff [1/K] *)")
    add("    rAlpha_Spindle                     : REAL := 1.05E-5; (* High-precision alloy spindle expansion [1/K] *)")
    add("    rSpan_Gantry_Width                 : REAL := 4500.0;  (* Gantry span between dual X1/X2 columns [mm] *)")
    add("    rColHeight_Z                       : REAL := 3200.0;  (* Effective vertical thermal column height [mm] *)")
    add("    rDeltaZ_LeftCol                    : REAL := 0.0;     (* Integrated left column elongation [um] *)")
    add("    rDeltaZ_RightCol                   : REAL := 0.0;     (* Integrated right column elongation [um] *)")
    add("    rDeltaY_Crossbeam                  : REAL := 0.0;     (* Integrated crossbeam thermal stretch [um] *)")
    add("    rDeltaZ_RamSpindle                 : REAL := 0.0;     (* Integrated vertical ram and spindle growth [um] *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 4. ALTINTAS-BUDAK CHATTER MODEL & DYNAMIC CUTTING FORCE OBSERVER           *)")
    add("    (* ========================================================================= *)")
    add("    rK_tc                              : REAL := 1850.0; (* Tangential cutting force coefficient [N/mm2] *)")
    add("    rK_rc                              : REAL := 620.0;  (* Radial cutting force coefficient [N/mm2] *)")
    add("    rK_ac                              : REAL := 280.0;  (* Axial cutting force coefficient [N/mm2] *)")
    add("    rK_te                              : REAL := 24.0;   (* Tangential edge rubbing coefficient [N/mm] *)")
    add("    rK_re                              : REAL := 32.0;   (* Radial edge rubbing coefficient [N/mm] *)")
    add("    rK_ae                              : REAL := 12.0;   (* Axial edge rubbing coefficient [N/mm] *)")
    add("    nNumFlutes                         : INT  := 4;      (* Number of endmill helical flutes *)")
    add("    rHelixAngle_rad                    : REAL := 0.5236; (* Tool helix angle (30 degrees) [rad] *)")
    add("    rAxialDepth_b_mm                   : REAL := 5.0;    (* In-cut axial depth of cut b [mm] *)")
    add("    rFeedPerTooth_fz_mm                : REAL := 0.15;   (* Programmed feed per tooth fz [mm] *)")
    add("    rToolDiameter_mm                   : REAL := 25.0;   (* Nominal cutting tool diameter [mm] *)")
    add("    rSpindleAngle_Theta                : REAL := 0.0;    (* Master spindle rotational angle [rad] *)")
    add("    rModalMass_X                       : REAL := 450.0;  (* Tool tip equivalent modal mass X [kg] *)")
    add("    rModalMass_Y                       : REAL := 420.0;  (* Tool tip equivalent modal mass Y [kg] *)")
    add("    rModalStiffness_X                  : REAL := 2.45E7; (* Tool tip equivalent modal stiffness X [N/m] *)")
    add("    rModalStiffness_Y                  : REAL := 2.20E7; (* Tool tip equivalent modal stiffness Y [N/m] *)")
    add("    rModalDamping_X                    : REAL := 1850.0; (* Tool tip equivalent modal damping X [N.s/m] *)")
    add("    rModalDamping_Y                    : REAL := 1720.0; (* Tool tip equivalent modal damping Y [N.s/m] *)")
    add("    rDisp_Modal_X                      : REAL := 0.0;    (* Modal displacement X [um] *)")
    add("    rVel_Modal_X                       : REAL := 0.0;    (* Modal velocity X [mm/s] *)")
    add("    rDisp_Modal_Y                      : REAL := 0.0;    (* Modal displacement Y [um] *)")
    add("    rVel_Modal_Y                       : REAL := 0.0;    (* Modal velocity Y [mm/s] *)")
    add("    rDisp_Prev_Tooth_X                 : REAL := 0.0;    (* Surface wave displacement from prior tooth X [um] *)")
    add("    rDisp_Prev_Tooth_Y                 : REAL := 0.0;    (* Surface wave displacement from prior tooth Y [um] *)")
    add("    rSSV_Amplitude_Ratio               : REAL := 0.12;   (* Spindle speed variation amplitude ratio (+/- 12%) *)")
    add("    rSSV_Frequency_Hz                  : REAL := 2.50;   (* Spindle speed variation modulation frequency [Hz] *)")
    add("    rSSV_Phase_rad                     : REAL := 0.0;    (* SSV internal sinusoidal phase angle [rad] *)")
    add("    rToothPassFreq_Hz                  : REAL := 0.0;    (* Fundamental tooth passing frequency fz [Hz] *)")
    add("    rChatterFFT_BandPeak               : REAL := 0.0;    (* High-frequency chatter spectral peak [mm/s] *)")

    # Tooth forces for 4 flutes
    for j in range(0, 4):
        add(f"    rTooth_{j}_Angle_rad                 : REAL := 0.0;    (* Tooth {j} instantaneous immersion angle [rad] *)")
        add(f"    bTooth_{j}_InCut                     : BOOL := FALSE;  (* Tooth {j} engagement window flag *)")
        add(f"    rTooth_{j}_ChipThick_mm              : REAL := 0.0;    (* Tooth {j} dynamic regenerative chip thickness [mm] *)")
        add(f"    rTooth_{j}_Ft_N                      : REAL := 0.0;    (* Tooth {j} tangential cutting force [N] *)")
        add(f"    rTooth_{j}_Fr_N                      : REAL := 0.0;    (* Tooth {j} radial cutting force [N] *)")
        add(f"    rTooth_{j}_Fa_N                      : REAL := 0.0;    (* Tooth {j} axial cutting force [N] *)")
        add(f"    rTooth_{j}_Fx_N                      : REAL := 0.0;    (* Tooth {j} Cartesian cutting force X [N] *)")
        add(f"    rTooth_{j}_Fy_N                      : REAL := 0.0;    (* Tooth {j} Cartesian cutting force Y [N] *)")

    add("    rCuttingForce_Total_X_N            : REAL := 0.0;    (* Net instantaneous cutting force X [N] *)")
    add("    rCuttingForce_Total_Y_N            : REAL := 0.0;    (* Net instantaneous cutting force Y [N] *)")
    add("    rCuttingForce_Total_Z_N            : REAL := 0.0;    (* Net instantaneous cutting force Z [N] *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 5. CLOSED-LOOP HYDROSTATIC GUIDEWAY DYNAMICS & VISCOSITY REGULATION        *)")
    add("    (* ========================================================================= *)")
    add("    rMu_Reference_40C                  : REAL := 0.0460; (* Dynamic oil viscosity at 40C (ISO VG 46) [Pa.s] *)")
    add("    rVogel_b                           : REAL := 720.5;  (* Vogel-Cameron exponential temperature coefficient [K] *)")
    add("    rVogel_theta                       : REAL := 95.0;   (* Vogel-Cameron asymptotic temperature parameter [C] *)")
    add("    rDynamicViscosity_Act              : REAL := 0.0460; (* Calculated instantaneous dynamic viscosity [Pa.s] *)")
    add("    rHydro_Pad_Area                    : REAL := 0.0320; (* Hydrostatic bearing pocket projected area [m2] *)")
    add("    rHydro_Sill_Length                 : REAL := 0.0150; (* Bearing pocket land/sill sealing length [m] *)")
    add("    rHydro_Sill_Perimeter              : REAL := 0.4500; (* Bearing pocket land sealing perimeter [m] *)")
    add("    rHydro_NominalFilm_h0              : REAL := 35.0;   (* Design nominal oil film thickness [um] *)")
    add("    rHydro_PocketPress_Target          : REAL := 50.0;   (* Closed-loop target pocket pressure [bar] *)")
    add("    rHydro_SqueezeDamping_Coeff        : REAL := 2.85E5; (* Hydrodynamic squeeze film damping [N.s/m] *)")
    add("    rHydro_PI_Kp                       : REAL := 12.5;   (* Hydrostatic pressure loop proportional gain *)")
    add("    rHydro_PI_Ki                       : REAL := 4.2;    (* Hydrostatic pressure loop integral gain *)")
    add("    rHydro_PI_Integral                 : REAL := 0.0;    (* Pressure loop integrator accumulator *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 6. CONTACTLESS LASER TOOL SETTER 64-BIN RUNOUT & WEAR BUFFERS              *)")
    add("    (* ========================================================================= *)")
    add("    arrLaserRunoutBins                 : ARRAY[0..63] OF REAL; (* 64-bin angular runout profile buffer [um] *)")
    add("    arrLaserSmoothedBins               : ARRAY[0..63] OF REAL; (* Gaussian smoothed profile buffer [um] *)")
    add("    nLaserBinIndex                     : INT  := 0;      (* Current angular bin index 0..63 *)")
    add("    rLaserToolLength_Ref               : REAL := 180.000;(* Nominal reference tool assembly length [mm] *)")
    add("    rLaserToolRadius_Ref               : REAL := 12.500; (* Nominal reference tool cutting radius [mm] *)")
    add("    rLaserBeamThreshold_V              : REAL := 4.25;   (* Optical receiver 50% occlusion voltage [V] *)")
    add("    bLaserTriggerEdge_Rising           : BOOL := FALSE;  (* Single-shot optical transit edge flag *)")
    add("    rLaserZ_TouchPos                   : REAL := 0.0;    (* Latched Z axis coordinate at optical break [mm] *)")
    add("    rLaserRadial_MaxPeak               : REAL := 0.0;    (* Measured peak radial tip runout maximum [um] *)")
    add("    rLaserRadial_MinPeak               : REAL := 0.0;    (* Measured peak radial tip runout minimum [um] *)")
    add("    nLaserCalStep                      : INT  := 0;      (* Multi-point laser scan sequencer step *)")
    add("    tLaserDwellTimer                   : TIME := T#0MS;  (* Settling dwell timer for laser scan *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 7. 2oo3 TMR VOTING STRUCTURES, DISCREPANCY TIMERS & BUMPLESS SLEW FILTERS   *)")
    add("    (* ========================================================================= *)")
    # 12 Sensor Triads
    triad_names = [
        ("X1_Enc", "[um]", 0.5, 5.0),
        ("X2_Enc", "[um]", 0.5, 5.0),
        ("Y_Enc",  "[um]", 0.5, 5.0),
        ("Z_Enc",  "[um]", 0.5, 5.0),
        ("Temp_FrontBrg", "[deg C]", 0.2, 3.0),
        ("Temp_RearBrg",  "[deg C]", 0.2, 3.0),
        ("Temp_Stator",   "[deg C]", 0.5, 5.0),
        ("Press_RailX",   "[bar]", 0.5, 4.0),
        ("Press_RailY",   "[bar]", 0.5, 4.0),
        ("Press_RailZ",   "[bar]", 0.5, 4.0),
        ("Laser_Intens",  "[%]", 1.0, 10.0),
        ("Laser_Trip",    "[BOOL]", 0.0, 0.0)
    ]
    for name, unit, slew, tol in triad_names:
        add(f"    rTMR_{name}_Voted                    : REAL := 0.0; (* 2oo3 Voted output {unit} *)")
        add(f"    rTMR_{name}_Filt                     : REAL := 0.0; (* Bumpless slew-rate filtered {unit} *)")
        add(f"    rTMR_{name}_DiffAB                   : REAL := 0.0; (* Channel A-B discrepancy delta {unit} *)")
        add(f"    rTMR_{name}_DiffBC                   : REAL := 0.0; (* Channel B-C discrepancy delta {unit} *)")
        add(f"    rTMR_{name}_DiffCA                   : REAL := 0.0; (* Channel C-A discrepancy delta {unit} *)")
        add(f"    tTMR_{name}_TimerAB                  : TIME := T#0MS; (* Discrepancy accumulation timer AB *)")
        add(f"    tTMR_{name}_TimerBC                  : TIME := T#0MS; (* Discrepancy accumulation timer BC *)")
        add(f"    tTMR_{name}_TimerCA                  : TIME := T#0MS; (* Discrepancy accumulation timer CA *)")
        add(f"    bTMR_{name}_HealthA                  : BOOL := TRUE;  (* Channel A operational health bit *)")
        add(f"    bTMR_{name}_HealthB                  : BOOL := TRUE;  (* Channel B operational health bit *)")
        add(f"    bTMR_{name}_HealthC                  : BOOL := TRUE;  (* Channel C operational health bit *)")
        add(f"    nTMR_{name}_Mode                     : INT  := 3;     (* 3=2oo3 Healthy, 2=1oo2 Degraded, 1=1oo1, 0=Fault *)")
        add(f"    rTMR_{name}_MaxSlew                  : REAL := {slew:.2f}; (* Slew rate clamp limit per scan *)")
        add(f"    rTMR_{name}_DiscrepTol               : REAL := {tol:.2f};  (* Maximum permissible discrepancy tolerance *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 8. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & DEBOUNCE TIMERS   *)")
    add("    (* ========================================================================= *)")
    # 12 Alarm variables
    alarm_defs = [
        ("VibRMS_Front", 4.5, 2.8, 0.0, 0.0, 0.3, "Spindle front bearing RMS vibration [mm/s]"),
        ("VibRMS_Rear",  4.5, 2.8, 0.0, 0.0, 0.3, "Spindle rear bearing RMS vibration [mm/s]"),
        ("Temp_FrontBrg", 68.0, 55.0, 0.0, 0.0, 2.0, "Spindle front bearing temperature [deg C]"),
        ("Temp_RearBrg",  65.0, 52.0, 0.0, 0.0, 2.0, "Spindle rear bearing temperature [deg C]"),
        ("Temp_Stator",   110.0, 90.0, 0.0, 0.0, 5.0, "Spindle synchronous stator temperature [deg C]"),
        ("ThermalDrift_Z", 25.0, 18.0, 0.0, 0.0, 2.0, "Z-axis thermal elongation drift [um]"),
        ("GantrySkew_X1X2", 15.0, 8.0, 0.0, 0.0, 1.0, "Dual-drive gantry cross skew error [um]"),
        ("HydroPress_Supply", 85.0, 75.0, 46.0, 38.0, 1.5, "Hydrostatic main supply rail pressure [bar]"),
        ("HydroTemp_Supply", 48.0, 42.0, 18.0, 12.0, 1.0, "Hydrostatic oil reservoir fluid temp [deg C]"),
        ("FilterDiffPress", 2.2, 1.6, 0.0, 0.0, 0.15, "High-pressure oil filter differential pressure [bar]"),
        ("LaserAtten", 0.0, 0.0, 35.0, 20.0, 3.0, "Laser setter optical beam transmittance [%]"),
        ("AirPurgePress", 0.0, 0.0, 1.8, 1.2, 0.2, "Spindle labyrinth seal pneumatic purge pressure [bar]")
    ]
    for tag, hh, h, l, ll, hyst, desc in alarm_defs:
        add(f"    rAlarm_{tag}_HH_Lim                 : REAL := {hh:.2f}; (* Urgent High-High limit: {desc} *)")
        add(f"    rAlarm_{tag}_H_Lim                  : REAL := {h:.2f};  (* High warning limit: {desc} *)")
        add(f"    rAlarm_{tag}_L_Lim                  : REAL := {l:.2f};  (* Low warning limit: {desc} *)")
        add(f"    rAlarm_{tag}_LL_Lim                 : REAL := {ll:.2f}; (* Urgent Low-Low limit: {desc} *)")
        add(f"    rAlarm_{tag}_Hyst                   : REAL := {hyst:.2f}; (* Deadband hysteresis band *)")
        add(f"    tAlarm_{tag}_HH_Timer               : TIME := T#0MS;  (* Debounce timer for HH trip *)")
        add(f"    tAlarm_{tag}_H_Timer                : TIME := T#0MS;  (* Debounce timer for H warning *)")
        add(f"    tAlarm_{tag}_L_Timer                : TIME := T#0MS;  (* Debounce timer for L advisory *)")
        add(f"    tAlarm_{tag}_LL_Timer               : TIME := T#0MS;  (* Debounce timer for LL trip *)")
        add(f"    bAlarm_{tag}_HH_Active              : BOOL := FALSE;  (* Latched alarm state HH *)")
        add(f"    bAlarm_{tag}_H_Active               : BOOL := FALSE;  (* Latched alarm state H *)")
        add(f"    bAlarm_{tag}_L_Active               : BOOL := FALSE;  (* Latched alarm state L *)")
        add(f"    bAlarm_{tag}_LL_Active              : BOOL := FALSE;  (* Latched alarm state LL *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 9. DETERMINISTIC 16-STAGE PRODUCTION PACKML STATE MACHINE REGISTERS       *)")
    add("    (* ========================================================================= *)")
    add("    nPackML_State                      : INT  := 15;     (* Active PackML state (starts at 15 IDLE) *)")
    add("    nPackML_PrevState                  : INT  := 15;     (* PackML state in previous scan *)")
    add("    nPackML_TargetState                : INT  := 15;     (* Target PackML state requested *)")
    add("    tPackML_StateDwellTimer            : TIME := T#0MS;  (* State dwell / elapsed timer *)")
    add("    tPackML_TotalCycleTimer            : TIME := T#0MS;  (* Complete machining cycle elapsed timer *)")
    add("    nPartCycleCounter                  : DINT := 0;      (* Total aero structural parts completed *)")
    add("    bPackML_HoldRequest                : BOOL := FALSE;  (* Feed hold suspension request *)")
    add("    bPackML_AbortRequest               : BOOL := FALSE;  (* Critical abort request *)")
    add("    bPackML_CompleteFlag               : BOOL := FALSE;  (* Machining pass completion pulse *)")

    add("")
    add("    (* ========================================================================= *)")
    add("    (* 10. SAFETY SIF / SIS ISO 13849-1 CATEGORY 4 PL e INTERNAL REGISTERS       *)")
    add("    (* ========================================================================= *)")
    add("    bSafetyGate_Locked                 : BOOL := FALSE;  (* Electromagnetic guard lock solenoid feedback *)")
    add("    bSafetyDualCh_Door_Fault           : BOOL := FALSE;  (* Door dual-channel discrepancy trip *)")
    add("    bSafetyDualCh_EStop_Fault          : BOOL := FALSE;  (* E-Stop dual-channel discrepancy trip *)")
    add("    tSafetyDoor_DiscrepTimer           : TIME := T#0MS;  (* Door channel discrepancy timer *)")
    add("    tSafetyEStop_DiscrepTimer          : TIME := T#0MS;  (* E-Stop channel discrepancy timer *)")
    add("    bSafeTorqueOff_Relay1              : BOOL := FALSE;  (* Redundant STO coil 1 hardware output *)")
    add("    bSafeTorqueOff_Relay2              : BOOL := FALSE;  (* Redundant STO coil 2 hardware output *)")
    add("    rSLS_VelocityLimit_m_min           : REAL := 2.0;    (* Safe Limited Speed envelope [m/min] *)")
    add("    bSLS_ViolationDetected             : BOOL := FALSE;  (* SLS speed threshold overspeed trip *)")
    add("    bHydrostaticEmergencyDrop          : BOOL := FALSE;  (* Ultra-fast sub-8ms hydrostatic drop trip *)")

    add("")
    add("    (* Miscellaneous Scan & Diagnostic Counters *)")
    add("    nScanCounter                       : UDINT := 0;     (* Diagnostic scan cycle counter *)")
    add("    rCycleDeltaTime_s                  : REAL  := 0.001; (* Fixed task execution period dt = 1 [ms] *)")
    add("    rMathTemp1                         : REAL  := 0.0;   (* Intermediate arithmetic working register 1 *)")
    add("    rMathTemp2                         : REAL  := 0.0;   (* Intermediate arithmetic working register 2 *)")
    add("    rMathTemp3                         : REAL  := 0.0;   (* Intermediate arithmetic working register 3 *)")
    add("    rMathTemp4                         : REAL  := 0.0;   (* Intermediate arithmetic working register 4 *)")
    add("END_VAR")
    return "\n".join(lines)
