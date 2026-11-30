# scratch/build_ev_dual_inverter.py
"""
Lumina Cyber-Physical Synthetic Data Architect (V7 Max-Persona)
Target: Heavy Commercial EV Powertrain Dual-Inverter 800V SiC e-Axle Traction Drive
Block: FB_Automotive_EV_HeavyTruck_DualInverterTractionControl
Length Target: 200,000 to 350,000+ characters of strictly compliant IEC 61131-3 Structured Text.
"""

import os
import sys
import json
import uuid
import subprocess

sys.path.insert(0, os.path.abspath("."))

import scratch.ev_builder.mod_vars as v
import scratch.ev_builder.mod_phase1_tmr as p1
import scratch.ev_builder.mod_phase2_observer as p2
import scratch.ev_builder.mod_phase3_mpc as p3
import scratch.ev_builder.mod_phase4_fsm as p4
import scratch.ev_builder.mod_phase5_alarms as p5
import scratch.ev_builder.mod_phase6_sif as p6
import scratch.ev_builder.mod_phase7_telemetry as p7

def generate_header():
    lines = []
    lines.append("FUNCTION_BLOCK FB_Automotive_EV_HeavyTruck_DualInverterTractionControl")
    lines.append("(*")
    lines.append(" * ====================================================================================================================")
    lines.append(" * LUMINA CYBER-PHYSICAL AUTOMATION ENGINE - SYNTHETIC DATASET V7 MAX-PERSONA")
    lines.append(" * COMMERCIAL AUTOMOTIVE & COMMERCIAL VEHICLE DIVISION: HEAVY TRUCK EV POWERTRAIN")
    lines.append(" * DUAL-INVERTER 800V SILICON CARBIDE (SiC) e-AXLE TRACTION DRIVE (650 kW PEAK, 4,500 Nm AXLE TORQUE)")
    lines.append(" * HIGH-FREQUENCY FIELD-ORIENTED CONTROL (FOC, 20 kHz), MTPA & DEEP FLUX WEAKENING OBSERVERS,")
    lines.append(" * DYNAMIC ELECTRONIC DIFFERENTIAL TORQUE VECTORING, REGENERATIVE BRAKING BLENDING,")
    lines.append(" * AND ACTIVE DC-LINK CAPACITOR RIPPLE VOLTAGE ACTIVE DAMPING")
    lines.append(" * ====================================================================================================================")
    lines.append(" * SYSTEM ARCHITECTURAL & MATHEMATICAL SPECIFICATIONS:")
    lines.append(" *   1. POWERTRAIN ARCHITECTURE & PHYSICAL PARAMETERS:")
    lines.append(" *      - Gross Vehicle Weight Rating (GVWR) / Gross Combination Weight (GCW): M_v = 40,000.0 [kg] (Class 8 Commercial Semi).")
    lines.append(" *      - Dual high-speed Interior Permanent Magnet Synchronous Motors (IPMSM) integrated into heavy rigid e-axle housing.")
    lines.append(" *      - Motor Left (L) & Motor Right (R): Peak Mechanical Power P_peak = 325.0 [kW] each (650.0 [kW] total axle peak).")
    lines.append(" *      - Maximum Rotor Angular Velocity: omega_max = 12,000.0 [rpm] (1256.64 [rad/s] electrical / mechanical ratio).")
    lines.append(" *      - Peak Motor Shaft Electromagnetic Torque: T_motor_peak = 180.0 [Nm] each, driving high-reduction planetary e-axle.")
    lines.append(" *      - Planetary Reduction Ratio: i_gear = 12.50 : 1, yielding Peak Wheel Axle Output Torque T_axle_peak = 4,500.0 [Nm].")
    lines.append(" *      - Commercial Heavy Truck Wheel Effective Rolling Radius: r_wheel = 0.515 [m] (315/80 R22.5 commercial casing).")
    lines.append(" *      - Nominal High-Voltage Traction Battery Bus: V_dc_nom = 800.0 [V], Operating Range 600.0 to 920.0 [V].")
    lines.append(" *      - Inverter Power Modules: Dual 1200V / 800A Silicon Carbide (SiC) MOSFET half-bridge phase legs (ultra-fast switching).")
    lines.append(" *      - Switching Frequency: f_sw = 20.0 [kHz] (current loop execution period T_current = 50.0 [us]).")
    lines.append(" *      - Space Vector PWM (SVPWM) with 3rd Harmonic Injection and Dead-Time Pre-Compensation (t_dead = 350.0 [ns]).")
    lines.append(" *      - DC-Link Low-Inductance Film Capacitor Bank: C_dc = 850.0 [uF], Equivalent Series Resistance ESR_dc = 1.20 [mOhm].")
    lines.append(" *      - Heavy-Duty Steel Half-Shaft Torsional Stiffness: K_shaft = 95,000.0 [Nm/rad], Damping C_shaft = 380.0 [Nm*s/rad].")
    lines.append(" *")
    lines.append(" *   2. MULTI-CHANNEL 2oo3 TRIPLE MODULAR REDUNDANCY (TMR) ARCHITECTURE:")
    lines.append(" *      - Triad 1: Inverter Left Phase Current Hall Effect Transducers (Ia_L_A, Ia_L_B, Ia_L_C) [A], range -1200.0..+1200.0 [A].")
    lines.append(" *      - Triad 2: High-Voltage DC-Link Precision Resistor Voltage Dividers (Vdc_A, Vdc_B, Vdc_C) [V], range 0.0..1050.0 [V].")
    lines.append(" *      - Triad 3: Left Motor Dual-Winding High-Speed Angular Resolver (Theta_L_A, Theta_L_B, Theta_L_C) [deg], 0.0..360.0 [deg].")
    lines.append(" *      - Triad 4: SiC Power Module Direct Copper Bonded (DCB) NTC Thermistors (T_SiC_L_A, T_SiC_L_B, T_SiC_L_C) [deg C].")
    lines.append(" *      - Triad 5: Inverter Right Phase Current Hall Effect Transducers (Ia_R_A, Ia_R_B, Ia_R_C) [A].")
    lines.append(" *      - Triad 6: Right Motor Dual-Winding High-Speed Angular Resolver (Theta_R_A, Theta_R_B, Theta_R_C) [deg].")
    lines.append(" *      - Triad 7: Right SiC Power Module Substrate NTC Thermistors (T_SiC_R_A, T_SiC_R_B, T_SiC_R_C) [deg C].")
    lines.append(" *      - Triad 8: Liquid Coolant Inverter Cold Plate Differential Pressure Transducers (DeltaP_A, DeltaP_B, DeltaP_C) [bar].")
    lines.append(" *      - Discrepancy debouncing window: 50.0 [ms] persistent tolerance excursion before channel degradation.")
    lines.append(" *      - Dynamic Degradation Strategy: 2oo3 Median Voting -> 1oo2 Average Voting -> 1oo1 Last Valid -> Cyber-Physical Fallback.")
    lines.append(" *")
    lines.append(" *   3. FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE OBSERVER:")
    lines.append(" *      - 8x8 Continuous-to-Discrete State-Space Model at scan cycle Ts = 0.001 [s] (1.0 [ms] task period):")
    lines.append(" *        x[k+1] = A * x[k] + B * u[k] + L * (y_meas[k] - y_pred[k])")
    lines.append(" *        y[k]   = C * x[k] + D * u[k]")
    lines.append(" *      - State Vector x (8x1):")
    lines.append(" *        x1: Left Motor Rotor Electrical Angular Velocity omega_e_L [rad/s]")
    lines.append(" *        x2: Right Motor Rotor Electrical Angular Velocity omega_e_R [rad/s]")
    lines.append(" *        x3: Left Motor Direct-Axis Demagnetizing Stator Current i_d_L [A]")
    lines.append(" *        x4: Left Motor Quadrature-Axis Torque Stator Current i_q_L [A]")
    lines.append(" *        x5: Right Motor Direct-Axis Demagnetizing Stator Current i_d_R [A]")
    lines.append(" *        x6: Right Motor Quadrature-Axis Torque Stator Current i_q_R [A]")
    lines.append(" *        x7: e-Axle Half-Shaft Torsional Windup Twist Angle DeltaTheta_shaft [rad]")
    lines.append(" *        x8: DC-Link Film Capacitor High-Frequency Ripple Dynamic State v_dc_ripple [V]")
    lines.append(" *      - Control Input Vector u (4x1):")
    lines.append(" *        u1: Left Inverter Stator Voltage Direct-Axis Setpoint v_d_L [V]")
    lines.append(" *        u2: Left Inverter Stator Voltage Quadrature-Axis Setpoint v_q_L [V]")
    lines.append(" *        u3: Right Inverter Stator Voltage Direct-Axis Setpoint v_d_R [V]")
    lines.append(" *        u4: Right Inverter Stator Voltage Quadrature-Axis Setpoint v_q_R [V]")
    lines.append(" *      - Non-Linear dq-Axis Cross-Coupling Magnetic Saturation Inductance Observer:")
    lines.append(" *        L_d(i_d, i_q) = L_d0 - alpha_d * |i_d| - beta_dq * (i_q)^2 - gamma_d * |i_d| * (i_q)^2")
    lines.append(" *        L_q(i_d, i_q) = L_q0 - alpha_q * |i_q| - beta_qd * (i_d)^2 - gamma_q * |i_q| * (i_d)^2")
    lines.append(" *      - NdFeB Permanent Magnet Flux Reversible Thermal Demagnetization Observer:")
    lines.append(" *        psi_pm(T) = psi_pm0 * [1.0 + alpha_pm * (T_rotor - 25.0) + beta_pm * (T_rotor - 25.0)^2],")
    lines.append(" *        with alpha_pm = -0.0012 [1/deg C], beta_pm = -1.5e-6 [1/deg C^2].")
    lines.append(" *      - Active DC-Link Capacitor Ripple Damping: Carrier interleaving (180 deg phase shift) + high-speed q-axis damping.")
    lines.append(" *")
    lines.append(" *   4. RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC):")
    lines.append(" *      - Unrolled Horizon N = 8 time steps (8.0 [ms] preview horizon).")
    lines.append(" *      - Quadratic Cost Functional: J = Sum(k=0..7) [0.5 * (x_k - x_ref)^T * Q * (x_k - x_ref) + 0.5 * u_k^T * R * u_k]")
    lines.append(" *                                       + 0.5 * (x_8 - x_ref)^T * P * (x_8 - x_ref)")
    lines.append(" *      - Backward Adjoint Costate Recursion: lambda_8 = P * (x_8 - x_ref), lambda_k = Q * (x_k - x_ref) + A^T * lambda_k+1")
    lines.append(" *      - Projected Gradient Descent (PGD) with 6 unrolled iterations:")
    lines.append(" *        Grad_u = R * u_k + B^T * lambda_k+1; u_k := u_k - gamma * Grad_u")
    lines.append(" *      - Space Vector Voltage Hexagon Boundary Projection: SQRT(v_d^2 + v_q^2) <= V_dc / SQRT(3.0)")
    lines.append(" *      - Battery Pack Real-Time Power & Slew Rate Envelope Enforcement.")
    lines.append(" *")
    lines.append(" *   5. 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE:")
    lines.append(" *      - State 0:  STATE_00_HV_PRECHARGE_RELAY_SYNC (DC-link precharge contactor timing, dV/dt audit)")
    lines.append(" *      - State 1:  STATE_01_SIC_GATEDRIVER_DESAT_SELFTEST (Hardware desaturation detection < 2 us pulse verify)")
    lines.append(" *      - State 2:  STATE_02_RESOLVER_ANGLE_AUTOCALIBRATION (High-frequency zero-speed carrier demod offset align)")
    lines.append(" *      - State 3:  STATE_03_ID_IQ_CURRENT_OFFSET_ZEROING (Dual-inverter analog Hall current null drift calibration)")
    lines.append(" *      - State 4:  STATE_04_STANDBY_CREEP_IDLE_MODE (Low-speed hill-hold creep 0..150 Nm torque regulation)")
    lines.append(" *      - State 5:  STATE_05_MTPA_ACCELERATION_DRIVE (Maximum Torque Per Ampere IPMSM launch up to base speed)")
    lines.append(" *      - State 6:  STATE_06_DEEP_FLUX_WEAKENING_HIGHWAY_CRUISE (Demagnetizing negative Id injection up to 12,000 rpm)")
    lines.append(" *      - State 7:  STATE_07_ACTIVE_TORQUE_VECTORING_CORNERING (Electronic differential dynamic yaw moment stabilization)")
    lines.append(" *      - State 8:  STATE_08_DUAL_MOTOR_LOAD_SHARING_OPTIMIZATION (Single vs dual e-motor partial load efficiency split)")
    lines.append(" *      - State 9:  STATE_09_BRAKE_PEDAL_DECOUPLED_REGEN_BLENDING (Decoupled EBS regenerative energy harvest up to 350 kW)")
    lines.append(" *      - State 10: STATE_10_ANTI_SLIP_TRACTION_CONTROL_ASR (Wheel slip speed lambda > 0.12 fast microsecond torque cut)")
    lines.append(" *      - State 11: STATE_11_DRIVELINE_ANTI_JERKING_ACTIVE_DAMPING (Half-shaft 8..12 Hz torsional oscillation active null)")
    lines.append(" *      - State 12: STATE_12_THERMAL_DERATING_HIGH_TEMP_LIMP_HOME (SiC junction > 145 C & stator > 160 C derating curves)")
    lines.append(" *      - State 13: STATE_13_ACTIVE_SHORT_CIRCUIT_ASC_SAFETY (Zero-vector low-side SiC conduction safe braking)")
    lines.append(" *      - State 14: STATE_14_HV_DC_CONTACTOR_SAFE_DISCHARGE (Main contactor open, active bleeder + stator discharge)")
    lines.append(" *      - State 15: STATE_15_CAT4_PLE_OVERVOLTAGE_DESAT_FAULT_ABORT (Immediate hardware STO trip & gate inhibit)")
    lines.append(" *")
    lines.append(" *   6. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE:")
    lines.append(" *      - 12 Process variables monitored across High-High (HH), High (H), Low (L), Low-Low (LL) trip boundaries.")
    lines.append(" *      - Symmetrical and asymmetrical deadband hysteresis to eliminate signal flutter.")
    lines.append(" *      - Persistence on-delay (debounce) and off-delay recovery qualification timers.")
    lines.append(" *      - Priority escalation and first-out fault latching mechanisms.")
    lines.append(" *")
    lines.append(" *   7. SAFETY INSTRUMENTED SYSTEM (SIS) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS:")
    lines.append(" *      - Dual-channel High Voltage Interlock Loop (HVIL Channel A & B cross-discrepancy < 10 ms).")
    lines.append(" *      - Dual-channel Safe Torque Off (STO_A & STO_B with dynamic self-test pulse verification).")
    lines.append(" *      - Pyrofuse trigger and continuity integrity monitoring.")
    lines.append(" *      - Active Short-Circuit (ASC) vs Free-Wheeling Diode (FWD) fail-safe mode arbiter.")
    lines.append(" * ====================================================================================================================")
    lines.append(" *)")
    return lines

def assemble_full_function_block():
    all_lines = []
    all_lines.extend(generate_header())
    all_lines.extend(v.generate_vars())
    all_lines.extend(p1.generate_phase1())
    all_lines.extend(p2.generate_phase2())
    all_lines.extend(p3.generate_phase3())
    all_lines.extend(p4.generate_phase4())
    all_lines.extend(p5.generate_phase5())
    all_lines.extend(p6.generate_phase6())
    all_lines.extend(p7.generate_phase7())
    return "\n".join(all_lines)

def build_dataset_and_save():
    iec_st = assemble_full_function_block()
    char_count = len(iec_st)
    print(f"Generated IEC 61131-3 Structured Text: {char_count:,} characters")

    user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

Your mission is to generate an ultra-complex, mathematically exhaustive, production-grade IEC 61131-3 Structured Text dataset for a commercial heavy-duty electric vehicle powertrain.

Domain: Automotive & Commercial Vehicles (Heavy Truck Commercial EV Powertrain)
Target System: Commercial Heavy-Duty EV Truck Dual-Inverter 800V Silicon Carbide (SiC) e-Axle Traction Drive (650 kW peak, 4,500 Nm output torque) with High-Frequency Field-Oriented Control (FOC, 20 kHz current loop), Maximum Torque Per Ampere (MTPA) & Deep Flux Weakening Observers, Dynamic Electronic Differential Torque Vectoring, Regenerative Braking Blending, and Active DC-Link Capacitor Ripple Voltage Active Damping
Target Function Block: FB_Automotive_EV_HeavyTruck_DualInverterTractionControl
Mandatory Volume: 200,000 to 350,000+ characters of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

CRITICAL ARCHITECTURAL PHASES TO INCLUDE:
1. VAR Declarations: Minimum 25 strongly typed inputs with bracketed physical units [V], [A], [Nm], [rpm], [kW], [deg C], [rad/s], [uH], [mOhm], [ms]; minimum 20 typed outputs with status words, alarms, and actuator commands; internal discrete state-space matrices A, B, C, D (8x8), MPC quadratic cost approximation matrices Q, R, P (unrolled N=8 horizon), 2oo3 TMR voting structures and discrepancy timers across 4 sensor triads, ISA-18.2 alarm trip points, 16-stage PackML FSM variables, SIF Cat 4 / PL e dual-channel interlocks.
2. Phase 1: Multi-Channel 2oo3 TMR Sensor Voting across 4 sensor triads (Phase Current Hall Effect Transducers, DC-Link Bus Voltage Dividers, High-Speed Dual-Resolver Rotor Angle Encoders, SiC Power Module NTC Thermistors) with discrepancy timers and bumpless degradation.
3. Phase 2: First-Principles Cyber-Physical Observer: 8x8 discrete state-space matrix multiplication (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]), dq-axis non-linear magnetic saturation cross-coupling inductance observer (L_d(i_d, i_q), L_q(i_d, i_q)), permanent magnet flux thermal demagnetization estimator (psi_pm(T)), and two-mass driveline torsional resonance dynamic observer.
4. Phase 3: Receding-Horizon Model Predictive Control (MPC): Horizon N=8 unrolled forward state trajectories, quadratic state/input weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with physical SiC inverter space vector voltage modulation (SVPWM) hexagon voltage limit clamping and battery pack current discharge slew rate limiting.
5. Phase 4: 16-Stage Deterministic Production PackML FSM: High-Voltage Pre-Charge Relay Sync, SiC Gate Driver Self-Test, Resolver Angle Auto-Calibration, Id/Iq Current Offset Zeroing, Standby Creep Idle Mode, MTPA Acceleration Drive, Deep Flux Weakening Highway Cruise, Active Torque Vectoring Curve Cornering, Dual-Motor Load Sharing Optimization, Brake Pedal Decoupled Regen Blending, Anti-Slip Traction Control (ASR), Driveline Anti-Jerking Active Damping, Thermal Derating High-Temperature Limp-Home, Active Short-Circuit (ASC) Safety Protection, HV DC Contactor Safe Discharge, and Category 4 PL e Inverter Overvoltage / Desaturation Fault Abort (< 2 us).
6. Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms: HH, H, L, LL trips with deadband hysteresis on DC overvoltage (> 920 V), phase overcurrent (> 950 A peak), SiC junction thermal limit (> 165 deg C), resolver loss of signal (LOS), and cooling pump pressure loss.
7. Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks: Dual-channel high-voltage interlock loop (HVIL), active discharge pyrofuse monitoring, and emergency safe torque off (STO).
8. Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Status Registers: dwStatusWord1..4, dwAlarmWord1..8."""

    assistant_content = f"```iec-st\n{iec_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_id}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully saved to {filename}")
    return filename, char_count

if __name__ == "__main__":
    fname, chars = build_dataset_and_save()
    cmd = [sys.executable, "validate_iec.py", fname]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validation Output:")
    print(res.stdout)
    if res.stderr:
        print("Validation Error Output:")
        print(res.stderr)
    if res.returncode == 0:
        print(f"VERIFICATION SUCCESSFUL for {fname}")
    else:
        print(f"VERIFICATION FAILED with code {res.returncode}")
        sys.exit(1)
