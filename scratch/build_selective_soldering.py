# scratch/build_selective_soldering.py
# -*- coding: utf-8 -*-
"""
Master Builder and Validator for:
FB_Electronics_SMT_SelectiveSoldering_DualPotNitrogenWave
Target Sector: Electronics & Semiconductor Packaging
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch to sys.path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from soldering_p1_vars import generate_vars
from soldering_p2_tmr import generate_tmr
from soldering_p3_observer import generate_observer
from soldering_p4_mpc import generate_mpc
from soldering_p5_fsm import generate_fsm
from soldering_p6_alarms import generate_alarms
from soldering_p7_safety import generate_safety
from soldering_p8_telemetry import generate_telemetry

def build_full_st():
    print("Building Phase 1: Header, Specifications & VAR Declarations...")
    p1 = generate_vars()
    
    print("Building Phase 2: 2oo3 TMR Voting & Degradation Timers across 6 Triads...")
    p2 = generate_tmr()
    
    print("Building Phase 3: First-Principles State-Space & Capillary Wetting Observer...")
    p3 = generate_observer()
    
    print("Building Phase 4: Receding-Horizon MPC with Horizon N=8 and Unrolled PGD...")
    p4 = generate_mpc(num_iterations=2)
    
    print("Building Phase 5: 16-Stage Deterministic PackML Production FSM...")
    p5 = generate_fsm()
    
    print("Building Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms Engine...")
    p6 = generate_alarms()
    
    print("Building Phase 7: ISO 13849-1 Category 4 PL e Dual-Channel Safety SIS...")
    p7 = generate_safety()
    
    print("Building Phase 8: 32-Bit Telemetry, Diagnostics & Online Welford SPC Engine...")
    p8 = generate_telemetry()
    
    full_st = "\n".join([p1, p2, p3, p4, p5, p6, p7, p8])
    return full_st

def main():
    print("=" * 80)
    print("LUMINA SYNTHETIC IEC 61131-3 DATASET GENERATOR - SELECTIVE SOLDERING")
    print("=" * 80)
    
    st_code = build_full_st()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    
    print("=" * 80)
    print(f"Total Structured Text Size: {char_count:,} characters ({line_count:,} lines)")
    print("=" * 80)
    
    # Check bounds strictly: between 250,000 and 450,000
    if char_count < 250000:
        print(f"FATAL: Code length ({char_count:,} chars) is below required minimum of 250,000!")
        sys.exit(1)
    if char_count > 450000:
        print(f"FATAL: Code length ({char_count:,} chars) exceeds maximum allowable 450,000!")
        sys.exit(1)
        
    print("Character length check: PASS (Strictly within 250,000 to 450,000 range).")
    
    # Save temporary .st file for validation
    temp_st_path = Path("scratch/test_selective_soldering.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Wrote temporary ST file: {temp_st_path}")
    
    # Run validate_iec.py
    val_cmd = ["python", "validate_iec.py", str(temp_st_path), "--min-chars", "200000"]
    print(f"Running validation command: {' '.join(val_cmd)}")
    val_proc = subprocess.run(val_cmd, capture_output=True, text=True)
    print("Validation Output:\n" + val_proc.stdout)
    if val_proc.stderr:
        print("Validation Stderr:\n" + val_proc.stderr)
        
    if val_proc.returncode != 0:
        print("FATAL: Validation failed on temporary .st file!")
        sys.exit(1)
    print("Validation Check on ST code: PASS!")
    
    # Prepare JSON dataset record
    user_prompt = """# MISSION: GENERATE ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE IEC 61131-3 SYNTHETIC DATASET (V7 MAX-PERSONA)

## Target Industrial Cyber-Physical System:
- Domain: Electronics & Semiconductor Packaging (SMT & Through-Hole Selective Soldering)
- System: Multi-Zone Automated Selective Soldering System with Dynamic Solder Wave Height Closed-Loop Laser Sensor, 6-Axis Robotic Dual-Solder Pot Nitrogen Inerting Bath (300 deg C, < 20 ppm O2), Real-Time High-Precision Drop-Jet Micro-Fluxer (30..150 um drop diameter), PCB Pre-Heating Bottom/Top Quartz Infrared Pyrometer Control, and Automated Solder Dross De-Oxidation Skimmer.
- Function Block: `FB_Electronics_SMT_SelectiveSoldering_DualPotNitrogenWave`
- Requirements: Complete IEC 61131-3 Structured Text implementation with minimum 25 physical inputs with bracketed units, minimum 20 outputs, 2oo3 TMR voting across 5+ sensor triads, first-principles 8x8 discrete state-space model, unrolled N=8 receding-horizon MPC with Projected Gradient Descent, 16-stage PackML state machine, ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL), ISO 13849-1 Cat 4 / PL e safety interlocks with motorized failsafe pot drop, and 32-bit packed industrial telemetry with real-time Cpk capability engine. Zero truncation comments, 100% exact syntax parity."""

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
    print(f"Successfully saved JSON dataset to: {output_filename}")
    
    # Run validation on the saved JSON dataset
    val_json_cmd = ["python", "validate_iec.py", output_filename, "--min-chars", "200000"]
    print(f"Running validation on saved JSON file: {' '.join(val_json_cmd)}")
    val_json_proc = subprocess.run(val_json_cmd, capture_output=True, text=True)
    print("JSON Validation Output:\n" + val_json_proc.stdout)
    if val_json_proc.stderr:
        print("JSON Validation Stderr:\n" + val_json_proc.stderr)
        
    if val_json_proc.returncode != 0:
        print("FATAL: Validation failed on saved JSON file!")
        sys.exit(1)
        
    print("=" * 80)
    print(f"DATASET GENERATION & VALIDATION COMPLETED SUCCESSFULLY!")
    print(f"Agent Output File: {output_filename}")
    print(f"Structured Text Characters: {char_count:,}")
    print(f"Structured Text Lines: {line_count:,}")
    print(f"Validation Status: 100% PASS with 0 errors")
    print("=" * 80)

if __name__ == "__main__":
    main()
