# scratch/build_forging_press.py
# -*- coding: utf-8 -*-
"""
scratch/build_forging_press.py
Assembles FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance,
validates syntax and parity with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add current directory to path
sys.path.insert(0, str(Path(__file__).parent))

from forge_p1_vars import generate_header_and_vars
from forge_p1b_init import generate_cold_start_init
from forge_p2_tmr import generate_phase1_tmr
from forge_p3_observer import generate_phase2_observer
from forge_p4_mpc import generate_phase3_mpc
from forge_p5_fsm import generate_phase4_packml
from forge_p6_alarms import generate_phase5_alarms
from forge_p7_safety import generate_phase6_safety
from forge_p8_telemetry import generate_phase7_telemetry

def assemble():
    parts = []
    print("Assembling Header and VAR declarations...")
    parts.append(generate_header_and_vars())
    
    print("Assembling Cold Start Matrix and Parameter Initialization...")
    parts.append(generate_cold_start_init())
    
    print("Assembling Phase 1: 2oo3 TMR Voting Logic & Discrepancy Timers...")
    parts.append(generate_phase1_tmr())
    
    print("Assembling Phase 2: Cyber-Physical Observer & Metallurgical Dynamics...")
    parts.append(generate_phase2_observer())
    
    print("Assembling Phase 3: Receding-Horizon MPC N=8 Optimization...")
    parts.append(generate_phase3_mpc())
    
    print("Assembling Phase 4: 16-Stage Deterministic PackML FSM...")
    parts.append(generate_phase4_packml())
    
    print("Assembling Phase 5: ANSI/ISA-18.2 Process Alarms & Deadbands...")
    parts.append(generate_phase5_alarms())
    
    print("Assembling Phase 6: Safety SIS ISO 13849-1 Cat 4 PL e Interlocks...")
    parts.append(generate_phase6_safety())
    
    print("Assembling Phase 7: 32-Bit Telemetry, Status Registers & SPC Cpk...")
    parts.append(generate_phase7_telemetry())
    
    full_code = "\n".join(parts)
    return full_code

def main():
    code = assemble()
    char_count = len(code)
    line_count = len(code.splitlines())
    print("=" * 70)
    print("ASSEMBLED FUNCTION BLOCK STATISTICS:")
    print(f"Function Block Name: FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance")
    print(f"Total Character Count: {char_count:,} characters")
    print(f"Total Line Count:      {line_count:,} lines")
    print("=" * 70)

    # Verify character threshold
    if char_count < 250000:
        print(f"ERROR: Character count {char_count:,} is below required minimum 250,000!")
        sys.exit(1)
    elif char_count > 450000:
        print(f"ERROR: Character count {char_count:,} exceeds maximum threshold 450,000!")
        sys.exit(1)

    # Save intermediate ST file for standalone verification
    st_path = Path("scratch/FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance.st")
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Saved raw ST code to {st_path}")

    # Run validate_iec.py on the raw ST file
    print("Running validate_iec.py on ST file...")
    cmd_st = [
        sys.executable,
        "validate_iec.py",
        str(st_path),
        "--min-chars", "250000",
        "--max-chars", "450000"
    ]
    res_st = subprocess.run(cmd_st, capture_output=True, text=True)
    print(res_st.stdout)
    if res_st.returncode != 0:
        print("VALIDATION ERROR ON RAW ST:")
        print(res_st.stderr)
        sys.exit(1)

    # Construct the training dataset prompt
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for heavy industrial hydraulic forging presses.

Target System:
- Domain: Mechanical Engineering & Heavy Metallurgy (Heavy Open-Die Hydraulic Forging)
- System: 5,000-Ton (50 MN) Open-Die High-Speed Hydraulic Forging Press (Heavy Nuclear & Aerospace Rotor Shaft Forgings, 80 strokes/min cogging speed) with High-Response Proportional Cartridge Servo Valve Flow Regulation, 4-Corner Ram Dynamic Tilt & Eccentric Load Balancing (LVDT Encoders < 0.2 mm tilt error), Fast Hydro-Pneumatic Accumulator Decompression Envelope (< 20 ms), and Integrated 120-Ton Rail-Bound Forging Manipulator Synchronous Pacing.
- Function Block: `FB_Metallurgy_ForgingPress_5000Ton_HydraulicTiltBalance`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. Incorporate:
   - Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units [bar], [MN], [kN], [mm], [um], [m/s], [mm/s], [deg C], [l/min], [kW], [ms], [%], etc.
   - Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Main Hydraulic Cylinder Pressures 1..3, 4-Corner Ram Position LVDTs, Manipulator Grip Force Load Cells, Hydraulic Fluid Temperature RTDs, High-Pressure Accumulator Header Pressure Transducers) with discrepancy timers and bumpless degradation.
   - First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), hot metal plastic flow stress model (k_f = A*eps^n * eps_dot^m * exp(Q/RT)), eccentric forging load tilt torque (M_tilt = F_forge * e), 4-corner hydraulic cylinder oil compressibility (V/E_oil), and non-linear decompression shockwave mitigation envelope.
   - Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with 4-corner proportional cartridge valve spool positions and decompression valve rate clamping.
   - 16-stage deterministic PackML production state machine.
   - ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on ram tilt exceedance (> 0.5 mm), main cylinder overpressure (> 350 bar), eccentric load moment warning, hydraulic fluid overtemp (> 60 C), accumulator pressure deficit, manipulator desynchronization.
   - ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel ram anti-drop mechanical safety wedge locks (< 30 ms), fast safety dump cartridge valves, forge pit perimeter safety radar / light curtains, operator cab armored shield interlocks.
   - 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across forged dimension thickness and ram leveling parallelism.
3. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    json_path = Path(f"data/swarm_raw/agent_{agent_uuid}.json")

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    print(f"Dataset successfully serialized and saved to {json_path}")

    # Run validate_iec.py on the JSON dataset file
    print(f"Running validate_iec.py on JSON file {json_path}...")
    cmd_json = [
        sys.executable,
        "validate_iec.py",
        str(json_path),
        "--min-chars", "250000",
        "--max-chars", "450000"
    ]
    res_json = subprocess.run(cmd_json, capture_output=True, text=True)
    print(res_json.stdout)
    if res_json.returncode != 0:
        print("VALIDATION ERROR ON JSON DATASET:")
        print(res_json.stderr)
        sys.exit(1)

    print("=" * 70)
    print("SUCCESS: ALL IEC 61131-3 SYNTAX & PARITY CHECKS PASSED WITH 0 ERRORS!")
    print(f"Dataset File: {json_path}")
    print(f"Character Count: {char_count:,}")
    print(f"Lines of Structured Text: {line_count:,}")
    print("=" * 70)

if __name__ == "__main__":
    main()
