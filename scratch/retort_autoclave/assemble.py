#!/usr/bin/env python3
"""
assemble.py — Assembles all modular ST phases, verifies variable declaration completeness,
              writes .st file, packages into data/swarm_raw/agent_<uuid>.json, and runs validate_iec.py
"""

import json
import re
import subprocess
import sys
import uuid
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(Path(__file__).resolve().parent))

import p1_vars
import p2_tmr_thermo
import p3_statespace_fo
import p4_mpc
import p5_packml
import p6_alarms
import p7_safety_sif
import p8_telemetry_spc

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and food & beverage thermal sterilization automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Food & Beverage Processing (Continuous Rotary Retort Autoclave Sterilizer)
- **Target Asset**: Continuous Rotary Retort Autoclave Sterilization & Cooling System (1,200 Cans/min Rotary Spiral Reel & Carrier Track, Multi-Vessel Steam Pre-Heating, High-Pressure Saturated Steam Sterilizing Cooker at 135 °C, Real-Time Ball's Formula & General Method Fo Microbiological Lethality Integration Fo >= 6.0 min, Dynamic Compressed Air Overpressure Regulation to Prevent Can Buckling or Paneling < 50 mbar, Pressurized Water Cooling Shell, and ISO 13849-1 Cat 4 PL e Interlocked Rotary Transfer Valves).
- **Target Function Block**: `FB_FoodBev_ContinuousRotaryRetort_OverpressureComp`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_FoodBev_ContinuousRotaryRetort_OverpressureComp`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[mbar]`, `[deg C]`, `[min]`, `[rpm]`, `[cans/min]`, `[kJ/kg]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-batch SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/retort_autoclave/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""


def audit_declarations(p1: str, body: str) -> list:
    p1_nc = re.sub(r'\(\*[\s\S]*?\*\)', ' ', p1)
    body_nc = re.sub(r'\(\*[\s\S]*?\*\)', ' ', body)
    decl = set()
    for line in p1_nc.splitlines():
        m = re.match(r'^\s*([A-Za-z_][A-Za-z0-9_,\s]*?)\s*:', line)
        if m:
            for v in m.group(1).split(','):
                if v.strip():
                    decl.add(v.strip())
    used = set(re.findall(r'\b([A-Za-z_][A-Za-z0-9_]*)\b', body_nc))
    kw = {
        'IF', 'THEN', 'ELSIF', 'ELSE', 'END_IF', 'CASE', 'OF', 'END_CASE',
        'FOR', 'TO', 'BY', 'DO', 'END_FOR', 'AND', 'OR', 'XOR', 'NOT',
        'TRUE', 'FALSE', 'FUNCTION_BLOCK', 'END_FUNCTION_BLOCK',
        'EXP', 'LN', 'SQRT', 'ABS', 'MIN', 'MAX', 'LIMIT', 'SEL', 'SHL', 'SHR',
        'UINT_TO_REAL', 'INT_TO_REAL', 'BOOL_TO_UINT', 'UINT_TO_DWORD',
        'UINT_TO_UDINT', 'REAL_TO_UDINT', 'DWORD_TO_UDINT', 'INT_TO_INT', 'UINT_TO_INT'
    }
    return sorted([u for u in used if u not in decl and u not in kw and not re.match(r'^[0-9A-Fa-f]+$', u)])


def main():
    p1 = p1_vars.generate_p1_vars()
    parts = [
        p2_tmr_thermo.generate_p2_tmr_thermo(),
        p3_statespace_fo.generate_p3_statespace_fo(),
        p4_mpc.generate_p4_mpc(),
        p5_packml.generate_p5_packml(),
        p6_alarms.generate_p6_alarms(),
        p7_safety_sif.generate_p7_safety_sif(),
        p8_telemetry_spc.generate_p8_telemetry_spc(),
    ]
    body = "\n".join(parts)
    missing = audit_declarations(p1, body)
    if missing:
        print("ERROR: Undeclared variables detected:", missing)
        sys.exit(1)

    full_st = p1 + "\n" + body
    st_path = Path(__file__).resolve().parent / "FB_FoodBev_ContinuousRotaryRetort_OverpressureComp.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Assembled ST file: {st_path} ({len(full_st):,} chars)")

    # Validate .st file
    res_st = subprocess.run(
        [sys.executable, str(ROOT / "validate_iec.py"), str(st_path), "--min-chars", "350000", "--max-chars", "480000"],
        capture_output=True, text=True
    )
    print(res_st.stdout)
    if res_st.returncode != 0:
        print(res_st.stderr)
        sys.exit(res_st.returncode)

    # Package into data/swarm_raw/agent_<uuid>.json
    out_dir = ROOT / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    json_path = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"

    assistant_content = f"```iec-st\n{full_st}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    json_path.write_text(json.dumps(record, ensure_ascii=False), encoding="utf-8")
    print(f"Saved JSON dataset: {json_path} ({json_path.stat().st_size:,} bytes)")

    # Validate JSON file
    res_json = subprocess.run(
        [sys.executable, str(ROOT / "validate_iec.py"), str(json_path), "--min-chars", "350000", "--max-chars", "480000"],
        capture_output=True, text=True
    )
    print(res_json.stdout)
    if res_json.returncode != 0:
        print(res_json.stderr)
        sys.exit(res_json.returncode)


if __name__ == "__main__":
    main()
