# scratch/lrf_180ton_arc/assemble_and_validate.py
"""
Master Assembler & Validator for FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance
Target Range: 350,000 to 480,000 characters.
"""

import sys
import os
import json
import uuid
import subprocess

# Ensure scratch directory is in path
sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))

import gen_p0_declarations
import gen_p1_tmr_voting
import gen_p2_state_space
import gen_p3_mpc
import gen_p4_packml_fsm
import gen_p5_alarms
import gen_p6_safety_sif
import gen_p7_telemetry_spc

def assemble_all():
    print("Generating Phase 0 (Header & Declarations)...")
    p0 = gen_p0_declarations.generate_phase0()
    print(f"  Phase 0: {len(p0):,} characters")

    print("Generating Phase 1 (2oo3 TMR Voting)...")
    p1 = gen_p1_tmr_voting.generate_phase1()
    print(f"  Phase 1: {len(p1):,} characters")

    print("Generating Phase 2 (State-Space Observer & Metallurgy Kinetics)...")
    p2 = gen_p2_state_space.generate_phase2()
    print(f"  Phase 2: {len(p2):,} characters")

    print("Generating Phase 3 (Receding Horizon MPC)...")
    p3 = gen_p3_mpc.generate_phase3()
    print(f"  Phase 3: {len(p3):,} characters")

    print("Generating Phase 4 (PackML FSM & Refining Sequence)...")
    p4 = gen_p4_packml_fsm.generate_phase4()
    print(f"  Phase 4: {len(p4):,} characters")

    print("Generating Phase 5 (ANSI/ISA-18.2 Process Alarms)...")
    p5 = gen_p5_alarms.generate_phase5()
    print(f"  Phase 5: {len(p5):,} characters")

    print("Generating Phase 6 (Safety SIF Cat 4 PL e Interlocks)...")
    p6 = gen_p6_safety_sif.generate_phase6()
    print(f"  Phase 6: {len(p6):,} characters")

    print("Generating Phase 7 (Telemetry & 50-Heat SPC)...")
    p7 = gen_p7_telemetry_spc.generate_phase7()
    print(f"  Phase 7: {len(p7):,} characters")

    all_phases = [p0, p1, p2, p3, p4, p5, p6, p7]
    full_st_code = "\n".join(all_phases)
    total_chars = len(full_st_code)
    total_lines = len(full_st_code.splitlines())

    print("=" * 80)
    print(f"ASSEMBLED FUNCTION BLOCK: FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance")
    print(f"  Total Characters: {total_chars:,} characters")
    print(f"  Total Lines:      {total_lines:,} lines")
    print("=" * 80)

    # Save standalone .st file for local inspection and direct validation
    st_path = os.path.abspath(os.path.join(os.path.dirname(__file__), "FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance.st"))
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(full_st_code)
    print(f"Saved standalone ST to: {st_path}")

    # Build prompt
    prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and secondary steel metallurgy electric arc automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Heavy Metallurgy & Steel Manufacturing (180-Ton Ladle Refining Furnace)
- **Target Asset**: 180-Ton Ladle Refining Furnace (LRF) Secondary Metallurgy Station (3-Phase AC Electric Arc Dynamic Impedance Regulation, Hydraulic Electrode Hoist Servo Cylinder Positioning, Dynamic Synthetic Slag Basicity & Deoxidation Kinetics Observer, Bottom Porous Plug Argon Bubbling Flow/Pressure Control, Ladle Roof Water-Cooled Panel Heat Flux Monitoring, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- **Target Function Block**: `FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```iec-st
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Metallurgy_LadleRefiningFurnace_180Ton_SlagArcImpedance`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[V]`, `[kA]`, `[mOhm]`, `[MW]`, `[MVAR]`, `[bar]`, `[Nm3/h]`, `[deg C]`, `[mm]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-heat SPC $C_{pk}$ buffers."""

    assistant_code = f"```iec-st\n{full_st_code}\n```"

    record = {
        "instruction": "Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Heavy Metallurgy & Steel Manufacturing: 180-Ton Ladle Refining Furnace (LRF) Secondary Metallurgy Station with 3-Phase AC Electric Arc Dynamic Impedance Regulation, Hydraulic Electrode Hoist Servo Cylinder Positioning, Dynamic Synthetic Slag Basicity & Deoxidation Kinetics Observer, Bottom Porous Plug Argon Bubbling Flow/Pressure Control, Ladle Roof Water-Cooled Panel Heat Flux Monitoring, and ISO 13849-1 Cat 4 PL e Safety Interlocks.",
        "input": "",
        "output": assistant_code,
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    # Generate unique UUID filename in data/swarm_raw/
    agent_id = uuid.uuid4().hex[:8]
    json_path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "data", "swarm_raw", f"agent_{agent_id}.json"))

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved complete dataset to: {json_path}")
    print(f"File size on disk: {os.path.getsize(json_path):,} bytes")

    # Run validator
    validator_path = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "validate_iec.py"))
    cmd = [sys.executable, validator_path, json_path, "--min-chars", "350000", "--max-chars", "480000"]
    print(f"Running validation: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator STDOUT:")
    print(res.stdout)
    if res.stderr:
        print("Validator STDERR:")
        print(res.stderr)

    if res.returncode == 0:
        print(">>> SUCCESS! VALIDATION PASSED WITH 0 ERRORS! <<<")
        return agent_id, json_path, total_chars, total_lines
    else:
        print(">>> VALIDATION FAILED! <<<")
        sys.exit(1)

if __name__ == "__main__":
    assemble_all()
