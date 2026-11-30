# scratch/selective_soldering_multi/build_master.py
# -*- coding: utf-8 -*-
"""
Master Builder and Validator for:
FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2
Target Domain: Electronics & SMT Packaging (Multi-Nozzle In-Line Selective Soldering)
Target Character Count: 350,000 to 480,000 characters
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add directory to sys.path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from vars_builder import generate_vars
from tmr_builder import generate_tmr
from observer_builder import generate_observer
from mpc_builder import generate_mpc
from fsm_builder import generate_fsm
from alarms_builder import generate_alarms
from safety_builder import generate_safety
from telemetry_builder import generate_telemetry

def build_full_st():
    print("Building Phase 1: Header, Technical Overview & VAR Declarations...")
    p1 = generate_vars()
    
    print("Building Phase 2: 2oo3 TMR Voting & Degradation Timers across 7 Triads...")
    p2 = generate_tmr()
    
    print("Building Phase 3: First-Principles State-Space & Hydrodynamic Wetting Observer...")
    p3 = generate_observer()
    
    print("Building Phase 4: Receding-Horizon MPC Optimization with Horizon N=8 & Unrolled PGD...")
    p4 = generate_mpc(num_iterations=2)
    
    print("Building Phase 5: 17-Stage Deterministic Production PackML Finite State Machine...")
    p5 = generate_fsm()
    
    print("Building Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms Engine (24 Channels)...")
    p6 = generate_alarms()
    
    print("Building Phase 7: ISO 13849-1 Category 4 PL e Dual-Channel Safety SIS...")
    p7 = generate_safety()
    
    print("Building Phase 8: 32-Bit Telemetry, Diagnostics & 50-Board Rolling SPC Engine...")
    p8 = generate_telemetry()
    
    full_st = "\n".join([p1, p2, p3, p4, p5, p6, p7, p8])
    return full_st

def main():
    print("=" * 80)
    print("LUMINA SYNTHETIC IEC 61131-3 DATASET GENERATOR - MULTI-NOZZLE SELECTIVE SOLDERING")
    print("Target Function Block: FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2")
    print("=" * 80)
    
    st_code = build_full_st()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    
    print("=" * 80)
    print(f"Total Structured Text Size: {char_count:,} characters ({line_count:,} lines)")
    print("=" * 80)
    
    # Strict validation bounds: 350,000 to 480,000 characters
    min_chars = 350_000
    max_chars = 480_000
    
    if char_count < min_chars:
        print(f"FATAL: Character count ({char_count:,}) is below required minimum threshold ({min_chars:,})!")
        sys.exit(1)
    if char_count > max_chars:
        print(f"FATAL: Character count ({char_count:,}) exceeds required maximum threshold ({max_chars:,})!")
        sys.exit(1)
        
    print(f"Character length check: PASS (Strictly within {min_chars:,} to {max_chars:,} characters).")
    
    # Save temporary .st file for validation
    temp_st_path = Path("scratch/selective_soldering_multi/FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Saved temporary ST file to: {temp_st_path}")
    
    # Run validate_iec.py on the raw ST file
    val_cmd = ["python", "validate_iec.py", str(temp_st_path), "--min-chars", str(min_chars), "--max-chars", str(max_chars)]
    print(f"Executing syntax & parity validation: {' '.join(val_cmd)}")
    val_proc = subprocess.run(val_cmd, capture_output=True, text=True)
    print("Validation Output:\n" + val_proc.stdout)
    if val_proc.stderr:
        print("Validation Stderr:\n" + val_proc.stderr)
        
    if val_proc.returncode != 0:
        print("FATAL: Validation failed on temporary .st file!")
        sys.exit(1)
    print("Raw IEC ST Validation: 100% PASS with 0 errors!")
    
    # Prepare JSON dataset record
    user_prompt = """# MISSION: GENERATE ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE IEC 61131-3 SYNTHETIC DATASET (V7 MAX-PERSONA)

## Target Industrial Cyber-Physical System:
- Domain: Electronics & SMT Packaging (Multi-Nozzle In-Line Selective Soldering)
- Target Asset: In-Line Multi-Nozzle Mini-Wave Selective Soldering Machine (Dual-Pot Electromagnetic Pump Solder Wave Dynamics, High-Purity Heated Nitrogen Inerting Tunnel O2 < 20 ppm, Multi-Axis Servo Gantry Micro-Fluxing Drop-Jet, Bottom-Side IR PCB Pre-Heating Closed-Loop Thermal Balancing, Dynamic Solder Wave Height Laser Triangulation, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- Function Block: `FB_Electronics_SMT_SelectiveSoldering_MultiNozzleN2`
- Mandatory Requirements: Complete, un-truncated IEC 61131-3 Structured Text implementation with minimum 25 physical inputs with bracketed SI units, minimum 20 outputs, 2oo3 TMR voting across 7 sensor triads with discrepancy timers and bumpless degradation, first-principles 8x8 discrete state-space model with Luenberger observer, unrolled N=8 receding-horizon MPC with Projected Gradient Descent and slew rate limits, 17-stage PackML production finite state machine, ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) across 24 channels, ISO 13849-1 Cat 4 / PL e safety interlocks with motorized failsafe pot drop, and 32-bit packed industrial telemetry with real-time 50-board rolling Cpk SPC capability engine. Zero summaries, zero placeholders, zero ellipsis comments, 100% exact syntax parity."""

    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    os.makedirs("data/swarm_raw", exist_ok=True)
    
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    print(f"Saved complete JSON dataset to: {output_filename}")
    
    # Run validation on the saved JSON dataset
    val_json_cmd = ["python", "validate_iec.py", output_filename, "--min-chars", str(min_chars), "--max-chars", str(max_chars)]
    print(f"Executing validation on saved JSON file: {' '.join(val_json_cmd)}")
    val_json_proc = subprocess.run(val_json_cmd, capture_output=True, text=True)
    print("JSON Validation Output:\n" + val_json_proc.stdout)
    if val_json_proc.stderr:
        print("JSON Validation Stderr:\n" + val_json_proc.stderr)
        
    if val_json_proc.returncode != 0:
        print("FATAL: Validation failed on saved JSON file!")
        sys.exit(1)
        
    print("=" * 80)
    print("DATASET GENERATION & VALIDATION COMPLETED SUCCESSFULLY!")
    print(f"Agent Dataset File: {output_filename}")
    print(f"Structured Text Characters: {char_count:,}")
    print(f"Structured Text Lines: {line_count:,}")
    print("Validation Status: 100% PASS with 0 errors")
    print("=" * 80)

if __name__ == "__main__":
    main()
