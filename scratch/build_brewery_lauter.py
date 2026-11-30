#!/usr/bin/env python3
"""
scratch/build_brewery_lauter.py
Assembles all phases of FB_FoodBev_Brewery_MashLauterTun_WortClarification,
validates syntax and parity with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch to sys.path
sys.path.insert(0, str(Path(__file__).parent))

from brew_p1_vars import generate_header_and_vars
from brew_p1b_init import generate_cold_start_init
from brew_p2_tmr import generate_phase1_tmr
from brew_p3_observer import generate_phase2_observer
from brew_p4_mpc import generate_phase3_mpc
from brew_p5_fsm import generate_phase4_packml
from brew_p6_alarms import generate_phase5_alarms
from brew_p7_safety import generate_phase6_safety
from brew_p8_telemetry import generate_phase7_telemetry

def assemble_full_function_block():
    parts = [
        generate_header_and_vars(),
        generate_cold_start_init(),
        generate_phase1_tmr(),
        generate_phase2_observer(),
        generate_phase3_mpc(),
        generate_phase4_packml(),
        generate_phase5_alarms(),
        generate_phase6_safety(),
        generate_phase7_telemetry()
    ]
    return "\n\n".join(parts)

def main():
    code = assemble_full_function_block()
    char_count = len(code)
    line_count = len(code.splitlines())

    print("=" * 70)
    print("ASSEMBLED BREWERY LAUTER TUN FUNCTION BLOCK STATISTICS:")
    print(f"Character Count : {char_count:,} characters")
    print(f"Line Count      : {line_count:,} lines")
    print("=" * 70)

    # Check boundaries (250,000 to 450,000 characters)
    if char_count < 250_000:
        print(f"ERROR: Character count {char_count:,} is below mandatory 250,000 minimum!")
        sys.exit(1)
    elif char_count > 450_000:
        print(f"ERROR: Character count {char_count:,} exceeds mandatory 450,000 maximum!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is strictly within target range [250,000, 450,000].")

    # Save temporary raw ST file for parity validation
    temp_st_path = Path("scratch/test_brewery.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)

    print(f"\nRunning validate_iec.py on {temp_st_path}...")
    result = subprocess.run([sys.executable, "validate_iec.py", str(temp_st_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("Validator stdout:\n", result.stdout)
    if result.stderr:
        print("Validator stderr:\n", result.stderr)

    if result.returncode != 0:
        print("ERROR: Parity validation failed on raw ST file!")
        sys.exit(result.returncode)

    print("SUCCESS: Raw ST parity and syntax checks passed with 0 errors!")

    # Format JSON dataset record
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial brewery brewhouse automation.

Target System:
- Domain: Food & Beverage Processing (Industrial Brewing & Beverage Processing)
- System: Automated Industrial Brewery Brewhouse Multi-Vessel Mash Conversion & Lauter Tun Wort Clarification Cell (500 hectoliters/brew, 12 brews/day) with Dynamic Lauter Tun Differential Pressure (dP_bed) False Bottom Rake Knife Height & Speed Regulation, Dynamic Turbidity Optical Absorption Wort Run-off Spectrophotometer (EBC turbidity units), 4-Stage Lauter Wort Gravity Sparging Temperature Closed-Loop Regulation (+/- 0.2 C), Mash Pump Soft-Start Torque Inverter Control, and Rapid Spent Grain Discharge Scraper.
- Function Block: `FB_FoodBev_Brewery_MashLauterTun_WortClarification`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/brew_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[mbar]`, `[bar]`, `[deg C]`, `[hl/h]`, `[EBC]`, `[rpm]`, `[mm]`, `[Plato]`, `[ms]`, `[%]`, etc.
   - `scratch/brew_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Lauter Tun Bed Differential Pressure Transducers, Wort Flow Turbidity Optical Photometers, Sparging Water Temperature RTDs, Mash Flow Magnetic Inductive Flowmeters, Rake Knife Height LVDT Position Encoders) with discrepancy timers and bumpless degradation.
   - `scratch/brew_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), Darcy law porous bed fluid permeability filtration dynamics ($Q = \\frac{K A \\Delta P}{\\mu L}$), spent grain bed cake compressibility and compaction resistance observer, Plato extract gravity dilution mass balance, and enzyme thermal deactivation kinetics during mash-out.
   - `scratch/brew_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with lauter rake height servo position, rake rotational speed, and wort runoff control valve throttling.
   - `scratch/brew_p5_fsm.py`: 16-stage deterministic PackML production state machine (Lauter Tun False Bottom Foundation Water Fill, Mash Infeed Pump Transfer 500 hl, Grain Bed Settling Dwell 10 min, Vorlauf Turbidity Clarification Recirculation, First Wort Run-Off to Kettle, Bed Compaction Rake Cutting Pass 1..4, Sparging Water Spray Distribution 78 C, Second Wort Sweet Run-Off, Gravity Plato Cutoff Trigger (2.0 Plato), Spent Grain Sluicing Door Open, Scraper Blade Ejection Cycle, Underlet High-Pressure Water Jet False Bottom Clean, CIP Caustic Wash Cycle, Differential Pressure Bed Collapse Emergency PL e Trip, etc.).
   - `scratch/brew_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on lauter differential pressure spike (> 45 mbar), wort turbidity breakthrough (> 50 EBC), sparge water overtemp (> 80 C), mash pump cavitation, spent grain door seal leak.
   - `scratch/brew_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: lauter tun access manway dual safety switches (< 20 ms), rake machine anti-torque mechanical shear pin monitor, spent grain gate pinch point light curtains, emergency stop rake drive trip.
   - `scratch/brew_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across wort clarity (EBC) and extract yield recovery.
3. Write an assembly script `scratch/build_brewery_lauter.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    raw_dir = Path("data/swarm_raw")
    raw_dir.mkdir(parents=True, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_path = raw_dir / f"agent_{agent_id}.json"

    print(f"\nWriting dataset record to {json_path}...")
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, indent=2, ensure_ascii=False)

    file_size_bytes = os.path.getsize(json_path)
    print(f"Saved {file_size_bytes:,} bytes to {json_path}")

    # Validate JSON with validate_iec.py
    print(f"\nRunning validate_iec.py on {json_path}...")
    json_result = subprocess.run([sys.executable, "validate_iec.py", str(json_path), "--min-chars", "250000"], capture_output=True, text=True)
    print("JSON Validator stdout:\n", json_result.stdout)
    if json_result.stderr:
        print("JSON Validator stderr:\n", json_result.stderr)

    if json_result.returncode != 0:
        print("ERROR: JSON validation failed!")
        sys.exit(json_result.returncode)

    print("\n" + "=" * 70)
    print("EVOLUTION COMPLETE: FB_FoodBev_Brewery_MashLauterTun_WortClarification")
    print(f"Output File:     {json_path}")
    print(f"Character Count: {char_count:,} characters")
    print(f"Estimated Tokens: ~{char_count // 4:,} tokens")
    print("Parity Audit:    PASS (100% exact parity, 0 errors, 0 warnings)")
    print("=" * 70)

if __name__ == "__main__":
    main()
