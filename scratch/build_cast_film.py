# scratch/build_cast_film.py
"""
Master Build & Verification Script for Cast Film 7-Layer Co-Extrusion Function Block
Block: FB_Plastics_CastFilm_7LayerCoExtrusion_ThermalDieLip
Target: 250,000 to 450,000 characters
"""

import os
import sys
import json
import uuid
import subprocess

# Ensure scratch directory is on path
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

import castfilm_p1_vars
import castfilm_p2_tmr
import castfilm_p3_observer
import castfilm_p4_mpc
import castfilm_p5_fsm
import castfilm_p6_alarms
import castfilm_p7_safety
import castfilm_p8_telemetry

def build():
    print("Generating Phase 1 (Vars)...")
    p1 = castfilm_p1_vars.generate_phase1_vars()
    print(f"  Phase 1: {len(p1):,} chars")

    print("Generating Phase 2 (TMR 2oo3)...")
    p2 = castfilm_p2_tmr.generate_phase2_tmr()
    print(f"  Phase 2: {len(p2):,} chars")

    print("Generating Phase 3 (State-Space Observer & Hydrodynamics)...")
    p3 = castfilm_p3_observer.generate_phase3_observer()
    print(f"  Phase 3: {len(p3):,} chars")

    print("Generating Phase 4 (Receding MPC & 64-Zone CD APC)...")
    p4 = castfilm_p4_mpc.generate_phase4_mpc()
    print(f"  Phase 4: {len(p4):,} chars")

    print("Generating Phase 5 (16-Stage PackML FSM)...")
    p5 = castfilm_p5_fsm.generate_phase5_fsm()
    print(f"  Phase 5: {len(p5):,} chars")

    print("Generating Phase 6 (ANSI/ISA-18.2 Process Alarms)...")
    p6 = castfilm_p6_alarms.generate_phase6_alarms()
    print(f"  Phase 6: {len(p6):,} chars")

    print("Generating Phase 7 (Safety Interlocks Cat 4 PL e)...")
    p7 = castfilm_p7_safety.generate_phase7_safety()
    print(f"  Phase 7: {len(p7):,} chars")

    print("Generating Phase 8 (Telemetry & Real-Time SPC)...")
    p8 = castfilm_p8_telemetry.generate_phase8_telemetry()
    print(f"  Phase 8: {len(p8):,} chars")

    all_phases = [p1, p2, p3, p4, p5, p6, p7, p8]
    full_st_code = "\n".join(all_phases)
    total_chars = len(full_st_code)
    total_lines = full_st_code.count("\n") + 1

    print("=" * 80)
    print(f"FULL FUNCTION BLOCK ASSEMBLED:")
    print(f"  Total Characters: {total_chars:,} chars (Target: 250,000 - 450,000)")
    print(f"  Total Lines:      {total_lines:,} lines")
    print("=" * 80)

    if not (250_000 <= total_chars <= 450_000):
        print(f"ERROR: Character count {total_chars:,} is OUTSIDE required bounds [250,000, 450,000]!")
        return False

    # Save raw ST code for direct inspection
    st_path = os.path.join(current_dir, "test_cast_film.st")
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(full_st_code)
    print(f"Saved raw ST to {st_path}")

    # Validate ST directly with validate_iec.py
    root_dir = os.path.abspath(os.path.join(current_dir, ".."))
    val_script = os.path.join(root_dir, "validate_iec.py")
    cmd = [sys.executable, val_script, st_path, "--min-chars", "250000", "--max-chars", "450000"]
    print(f"Running syntax check: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("--- ST Validation STDOUT ---")
    print(res.stdout)
    if res.stderr:
        print("--- ST Validation STDERR ---")
        print(res.stderr)

    if res.returncode != 0:
        print(f"Validation failed on raw ST file with code {res.returncode}")
        return False

    # Create dataset record
    user_prompt = """# MISSION: GENERATE ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SYSTEM SPECIFICATION
- **Domain**: Plastics & Polymer Processing (Flexible Barrier Film Extrusion)
- **Target System**: High-Speed 7-Layer Barrier Cast Film Co-Extrusion Line (2,500 mm web width, 600 m/min, Optical EVOH/PA/PP packaging film) with 64-Zone Automatic Thermal Bolt Die Lip Gap Regulation (Dynamic Beta-Gauge Thickness Feedback), Multi-Chamber Vacuum Box Air Knife Pinning, Dual Internal-Chilled Mirror Chrome Cast Rolls, and Surface Winder Tension Control.
- **Function Block**: `FB_Plastics_CastFilm_7LayerCoExtrusion_ThermalDieLip`
- **MANDATORY VOLUME**: **STRICTLY between 250,000 and 450,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: Over 250 strongly typed inputs, outputs, and internal state variables with bracketed SI units `[um]`, `[mm]`, `[m/min]`, `[bar]`, `[deg C]`, `[W]`, `[N]`, `[N/m]`, `[ms]`, `[%]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 sensor triads (Radiometric Beta-Gauge Web Thickness Gauges, Cast Roll Surface Temperature RTDs, Feedblock Melt Pressure Sensors, Vacuum Box Static Pressure Manometers, Chill Roll Exit Web Tension Load Cells) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Kalman innovation state correction, 64-zone cross-direction (CD) thermal expansion die bolt model ($\Delta g_i = \alpha L \Delta T_i$), polymer melt draw resonance & neck-in hydrodynamic instability equations, cast roll convective cooling heat transfer, and web tension Poisson contraction model.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical actuator saturation and slew rate clamping, and 64-zone cross-direction (CD) thermal bolt cartridge heater closed-loop APC regulation.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Extruder 7-Layer Co-Extrusion Heat Soak, Die Lip Gap Baseline Auto-Tare, Cast Roll Chiller Thermal Stabilization, Feedblock Melt Pressurization, Vacuum Box Pinning Start, Film Threading Web Lead-In, Beta-Gauge Scanner Traversing Calibration, Supersonic Air Knife Pinning, Ramp to Production Speed (600 m/min), Closed-Loop APC Thickness Control, Edge Trim Slitters Engagement, Steady State Production, Surface Winder Auto-Roll Turret Indexing & Flying Splice, Controlled Line Rampdown, Emergency Cooldown Purge, and Category 4 PL e Safety Abort.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on film thickness profile error (> +/- 1.5 um), 64 thermal bolt overtemp, cast roll chill water failure, air knife pinning loss, web break detect, and feedblock melt pressure surge.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel cast roll nip safety light curtains, winder perimeter guard interlocks, die lip heater high-limit thermal fuses, dual-channel E-Stop circuit with dynamic pulse testing, and force-guided contactor EDM monitoring.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry & Real-Time SPC**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and online statistical process control metrics ($C_p, C_{pk}, 2\sigma, 3\sigma$) across 64 cross-direction measurement zones."""

    assistant_code = f"```iec-st\n{full_st_code}\n```"

    record = {
        "instruction": "Synthesize an ultra-massive, mathematically exhaustive, production-grade IEC 61131-3 Function Block dataset for Plastics & Polymer Processing: High-Speed 7-Layer Barrier Cast Film Co-Extrusion Line with 64-Zone Automatic Thermal Bolt Die Lip Gap Regulation, Multi-Chamber Vacuum Box Air Knife Pinning, Dual Internal-Chilled Mirror Chrome Cast Rolls, and Surface Winder Tension Control.",
        "input": "",
        "output": assistant_code,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    swarm_raw_dir = os.path.join(root_dir, "data", "swarm_raw")
    os.makedirs(swarm_raw_dir, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_path = os.path.join(swarm_raw_dir, f"agent_{agent_id}.json")

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset JSON to {json_path}")

    # Validate JSON file with validate_iec.py
    cmd_json = [sys.executable, val_script, json_path, "--min-chars", "250000", "--max-chars", "450000"]
    print(f"Running JSON validation: {' '.join(cmd_json)}")
    res_json = subprocess.run(cmd_json, capture_output=True, text=True)
    print("--- JSON Validation STDOUT ---")
    print(res_json.stdout)
    if res_json.stderr:
        print("--- JSON Validation STDERR ---")
        print(res_json.stderr)

    if res_json.returncode == 0:
        print(f"SUCCESS: {json_path} passed all parity, syntax, and character gates!")
        return json_path, total_chars, True
    else:
        print(f"FAILED: Returncode {res_json.returncode}")
        return json_path, total_chars, False

if __name__ == "__main__":
    build()
