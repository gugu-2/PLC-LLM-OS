# scratch/build_thermoforming.py
"""
Master Builder & Syntax/Parity Validator for
FB_Plastics_TwinSheet_Thermoforming_240ZoneQuartz
Assembles all phases, verifies character counts and parity,
saves to data/swarm_raw/agent_<uuid>.json, and executes validate_iec.py.
"""

import os
import sys
import json
import uuid
import subprocess

# Add scratch to sys.path
sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))

import thermo_p1_vars
import thermo_p2_tmr
import thermo_p3_observer
import thermo_p4_mpc
import thermo_p5_fsm
import thermo_p6_alarms
import thermo_p7_safety
import thermo_p8_telemetry

def build_dataset():
    print("=" * 80)
    print("ASSEMBLING FB_Plastics_TwinSheet_Thermoforming_240ZoneQuartz...")
    print("=" * 80)

    p1 = thermo_p1_vars.generate_part1()
    print(f"  Part 1 (Header & VAR Declarations):  {len(p1):,} characters")

    p2 = thermo_p2_tmr.generate_part2()
    print(f"  Part 2 (Phase 1: 2oo3 TMR Voting):   {len(p2):,} characters")

    p3 = thermo_p3_observer.generate_part3()
    print(f"  Part 3 (Phase 2: First-Principles):  {len(p3):,} characters")

    p4 = thermo_p4_mpc.generate_part4()
    print(f"  Part 4 (Phase 3: Receding MPC):      {len(p4):,} characters")

    p5 = thermo_p5_fsm.generate_part5()
    print(f"  Part 5 (Phase 4: 16-Stage PackML):   {len(p5):,} characters")

    p6 = thermo_p6_alarms.generate_part6()
    print(f"  Part 6 (Phase 5: ISA-18.2 Alarms):   {len(p6):,} characters")

    p7 = thermo_p7_safety.generate_part7()
    print(f"  Part 7 (Phase 6: Cat 4 PL e Safety): {len(p7):,} characters")

    p8 = thermo_p8_telemetry.generate_part8()
    print(f"  Part 8 (Phase 7: Telemetry & SPC):   {len(p8):,} characters")

    all_parts = [p1, p2, p3, p4, p5, p6, p7, p8]
    full_st_code = "\n".join(all_parts)
    total_chars = len(full_st_code)
    total_lines = full_st_code.count("\n") + 1

    print("-" * 80)
    print(f"FULL FUNCTION BLOCK ASSEMBLED:")
    print(f"  Total Characters: {total_chars:,}")
    print(f"  Total Lines:      {total_lines:,}")
    print(f"  Target Range:     [250,000, 450,000] characters")
    print("-" * 80)

    assert 250_000 <= total_chars <= 450_000, f"Character count {total_chars} outside [250,000, 450,000] range!"

    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial plastics twin-sheet thermoforming.

Target System:
- Domain: Plastics & Polymer Processing (Industrial Heavy-Gauge Thermoforming)
- System: Automated Heavy-Gauge Twin-Sheet Rotary Vacuum Thermoforming Machine (Automotive Pallets & Dual-Wall Fuel Tank Shells, 3,000 x 2,000 mm sheet size, 12 mm HDPE/ABS sheet) with 240-Zone Dynamic Quartz Halogen Heating Element Array (Top/Bottom Closed-Loop Infrared Pyrometer Feedback), Dynamic Sag Bubble Photoelectric Laser Array, Dual-Platen High-Tonnage Hydraulic Clamp Press (1,500 kN), and High-Pressure Internal Twin-Sheet Weld Pinch Blow.
- Function Block: `FB_Plastics_TwinSheet_Thermoforming_240ZoneQuartz`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. Incorporate:
   - Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units [deg C], [mm], [bar], [mbar], [kN], [kW], [%], [ms], etc.
   - Multi-channel 2oo3 TMR voting logic for 5+ sensor triads with discrepancy timers and bumpless degradation.
   - First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), 2D radiant thermal radiation transfer across 240 quartz zones (Stefan-Boltzmann view factor matrix), viscoelastic polymer sheet catenary sag and balloon bubble inflation differential equations, twin-sheet molecular inter-diffusion weld line strength kinetics, and vacuum mold air evacuation rate dynamics.
   - Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with 240 thyristor heating zone power levels and hydraulic platen proportional servo valve clamping.
   - 16-stage deterministic PackML production state machine (Sheet Loading Pneumatic Clamping, Rotary Indexing to Oven Station, 240-Zone Dynamic Quartz Radiation Ramp, Sheet Sag Laser Monitoring, Pre-Blow Bubble Inflation 0.3 bar, Rotary Indexing to Forming Press, Upper/Lower Mold Fast Approach, High-Tonnage Twin-Sheet Perimeter Pinch 1500 kN, Dynamic Deep Vacuum Draw (-0.92 bar), High-Pressure Internal Twin-Sheet Weld Air Injection 6 bar, Demold Air Ejection Puff, Upper/Lower Platen Retract, Rotary Indexing to Unload, Part Robot Extraction, Sheet Over-Sag Emergency Drop PL e Trip, etc.).
   - ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on sheet over-temperature (> 210 C), heating zone heater element burnout, sheet excessive sag (> 180 mm), twin-sheet weld pinch force deficit, mold vacuum loss, platen parallelism tilt error.
   - ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel rotary table pinch light curtains (< 25 ms), hydraulic platen mechanical safety anti-fall catch ratchets, oven thermal runaway high-limit fusible links, emergency mold open dump valve.
   - 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across sheet heating uniformity and final part wall thickness."""

    assistant_content = f"```iec-st\n{full_st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_uuid}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset JSON to {filename}")

    # Validate with validate_iec.py
    print(f"\nValidating with validate_iec.py on {filename}...")
    cmd = [sys.executable, "validate_iec.py", filename, "--min-chars", "250000"]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("--- Validation Output ---")
    print(res.stdout)
    if res.stderr:
        print("--- Validation Error ---")
        print(res.stderr)

    if res.returncode == 0:
        print(f"\n>>> VERIFICATION SUCCESSFUL! <<<")
        print(f"File: {filename}")
        print(f"Characters: {total_chars:,}")
        return filename, total_chars, True
    else:
        print(f"\n>>> VERIFICATION FAILED! Return code: {res.returncode} <<<")
        return filename, total_chars, False

if __name__ == "__main__":
    build_dataset()
