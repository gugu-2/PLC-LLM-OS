"""
gen_assemble.py — Master Assembler & Validator for
FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding
Synthesizes all modular phases, audits parity and character gates, packages
into data/swarm_raw/agent_<uuid>.json, and executes validate_iec.py.
"""

import sys
import os
import re
import json
import uuid
import subprocess
from pathlib import Path

# Add current directory to path
curr_dir = Path(__file__).parent.resolve()
sys.path.insert(0, str(curr_dir))

from gen_p0_declarations import generate_p0_declarations
from gen_p1_tmr import generate_p1_tmr
from gen_p2_statespace import generate_p2_statespace
from gen_p3_mpc import generate_p3_mpc
from gen_p4_fsm import generate_p4_fsm
from gen_p5_alarms import generate_p5_alarms

def main():
    print("=" * 80)
    print("SYNTHESIZING IEC 61131-3 ST FOR EV TRACTION MOTOR HAIRPIN STATOR CELL")
    print("=" * 80)

    phases = [
        ("P0: Declarations & Init",  generate_p0_declarations()),
        ("P1: 2oo3 TMR Voting",      generate_p1_tmr()),
        ("P2: Cyber-Physical SS",    generate_p2_statespace()),
        ("P3: Receding MPC (N=8)",   generate_p3_mpc()),
        ("P4: PackML FSM & SubStep", generate_p4_fsm()),
        ("P5: ISA18.2, Safety & SPC",generate_p5_alarms()),
    ]

    total_chars = 0
    for name, code in phases:
        c_len = len(code)
        l_len = len(code.splitlines())
        total_chars += c_len
        print(f"  {name:26s} : {c_len:>8,} chars | {l_len:>5,} lines")

    full_st = "\n".join(code for _, code in phases)
    exact_chars = len(full_st)
    exact_lines = len(full_st.splitlines())
    print("-" * 80)
    print(f"  TOTAL ASSEMBLED ST         : {exact_chars:>8,} chars | {exact_lines:>5,} lines")
    print("-" * 80)

    # Validate target character gate: 350,000 to 480,000 chars
    MIN_CHARS = 350000
    MAX_CHARS = 480000
    if exact_chars < MIN_CHARS:
        raise ValueError(f"Character count {exact_chars:,} below minimum gate {MIN_CHARS:,}!")
    if exact_chars > MAX_CHARS:
        raise ValueError(f"Character count {exact_chars:,} above maximum gate {MAX_CHARS:,}!")
    print(f"[OK] Character count {exact_chars:,} is strictly within [{MIN_CHARS:,}, {MAX_CHARS:,}]!")

    # Check first and last lines
    st_lines = [l.strip() for l in full_st.strip().splitlines() if l.strip()]
    first_line = st_lines[0]
    last_line = st_lines[-1]
    expected_first = "FUNCTION_BLOCK FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding"
    expected_last = "END_FUNCTION_BLOCK"

    if first_line != expected_first:
        raise ValueError(f"First line mismatch:\nExpected: {expected_first}\nGot     : {first_line}")
    if last_line != expected_last:
        raise ValueError(f"Last line mismatch:\nExpected: {expected_last}\nGot     : {last_line}")
    print(f"[OK] First line: '{first_line}'")
    print(f"[OK] Last line : '{last_line}'")

    # Clean code from comments and strings for parity checking
    no_comments = re.sub(r'\(\*[\s\S]*?\*\)', ' ', full_st)
    clean_code = re.sub(r'\'[^\']*\'', "''", no_comments)

    ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.IGNORECASE))
    end_ifs = len(re.findall(r'\bEND_IF\b', clean_code, re.IGNORECASE))
    cases = len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.IGNORECASE))
    end_cases = len(re.findall(r'\bEND_CASE\b', clean_code, re.IGNORECASE))
    fors = len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.IGNORECASE))
    end_fors = len(re.findall(r'\bEND_FOR\b', clean_code, re.IGNORECASE))

    print(f"Parity Check: IF={ifs}, END_IF={end_ifs} | CASE={cases}, END_CASE={end_cases} | FOR={fors}, END_FOR={end_fors}")
    if ifs != end_ifs:
        raise ValueError(f"IF / END_IF mismatch: {ifs} != {end_ifs}")
    if cases != end_cases:
        raise ValueError(f"CASE / END_CASE mismatch: {cases} != {end_cases}")
    if fors != end_fors:
        raise ValueError(f"FOR / END_FOR mismatch: {fors} != {end_fors}")
    print("[OK] Exact parity checks 100% balanced!")

    # Write raw ST file to scratch directory
    st_path = curr_dir / "FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Saved raw ST to: {st_path}")

    # Build JSON package
    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and electric vehicle traction motor automated manufacturing.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & Commercial Vehicles (EV Traction Motor Hairpin Stator Automated Assembly)
- **Target Asset**: High-Speed Automotive EV Traction Motor Hairpin Stator Automated Assembly Cell (Multi-Axis Fiber Laser Wire Enamel Stripping of Flat Copper Conductors, Precision CNC Hairpin 3D Bending & Insertion into 48/72-Slot Laminated Core, Dual-Directional Crown Twist Ring Hydraulic/Servo Expansion, 3D Vision Laser Profilometry End-Winding Quality Inspection, CNC High-Energy Fiber Laser Busbar Welding with Galvanometer Beam Shaping, and Cat 4 PL e Safety Interlocks).
- **Target Function Block**: `FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding`
- **Output Requirements**:
  1. Work in dedicated scratch directory `scratch/hairpin_stator_cell/`.
  2. Write modular Python builder scripts (e.g., `gen_p0_declarations.py`, `gen_p1_tmr.py`, `gen_p2_statespace.py`, `gen_p3_mpc.py`, `gen_p4_fsm.py`, `gen_p5_alarms.py`, `gen_assemble.py`).
  3. Synthesize the complete IEC 61131-3 Structured Text Function Block.
  4. CRITICAL TOKEN TARGET: Final ST code character count MUST be strictly between **350,000 and 480,000 characters** (representing 80,000 to 100,000 tokens). Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).
  5. Exact Parity Rules: First line `FUNCTION_BLOCK FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding`, last line `END_FUNCTION_BLOCK`. Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
  6. Package into `data/swarm_raw/agent_<uuid>.json` containing `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
  7. Validate the output file using `python validate_iec.py data/swarm_raw/agent_<uuid>.json --min-chars 350000 --max-chars 480000`.
  8. Report back with the generated JSON file path, exact ST character count, line count, parity check, and validation results."""

    assistant_code = f"```iec-st\n{full_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    raw_dir = Path("data/swarm_raw")
    raw_dir.mkdir(parents=True, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_path = raw_dir / f"agent_{agent_id}.json"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)
    print(f"Saved dataset JSON to: {json_path}")
    print(f"JSON file size: {json_path.stat().st_size:,} bytes")

    # Run validate_iec.py
    cmd = [sys.executable, "validate_iec.py", str(json_path), "--min-chars", str(MIN_CHARS), "--max-chars", str(MAX_CHARS)]
    print(f"Running validation: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print(res.stdout)
    if res.stderr:
        print("STDERR:", res.stderr)

    if res.returncode != 0:
        raise RuntimeError("Validation failed!")
    print(f"[SUCCESS] Validation passed with return code 0!")

if __name__ == "__main__":
    main()
