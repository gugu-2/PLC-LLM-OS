#!/usr/bin/env python3
"""
scratch/build_twin_screw_extruder.py
Assembles all phases of FB_Plastics_TwinScrew_ReactiveCompoundingExtrusion,
verifies exact parity and character count constraints (250,000 to 450,000 chars),
validates with validate_iec.py, and saves the final dataset record into data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch to path
scratch_dir = Path(__file__).resolve().parent
sys.path.insert(0, str(scratch_dir))

import extruder_p1_vars
import extruder_p2_tmr
import extruder_p3_observer
import extruder_p4_mpc
import extruder_p5_fsm
import extruder_p6_alarms
import extruder_p7_safety
import extruder_p8_telemetry

def build_dataset():
    print("=" * 80)
    print("STARTING BUILD: FB_Plastics_TwinScrew_ReactiveCompoundingExtrusion")
    print("=" * 80)

    p1 = extruder_p1_vars.generate_p1_vars()
    p2 = extruder_p2_tmr.generate_p2_tmr()
    p3 = extruder_p3_observer.generate_p3_observer()
    p4 = extruder_p4_mpc.generate_p4_mpc()
    p5 = extruder_p5_fsm.generate_p5_fsm()
    p6 = extruder_p6_alarms.generate_p6_alarms()
    p7 = extruder_p7_safety.generate_p7_safety()
    p8 = extruder_p8_telemetry.generate_p8_telemetry()

    phases = [p1, p2, p3, p4, p5, p6, p7, p8]
    full_st_code = "\n".join(phases)
    raw_char_count = len(full_st_code)
    line_count = len(full_st_code.splitlines())

    print(f"Phase 1 (Vars):        {len(p1):,} characters")
    print(f"Phase 2 (TMR Voting):   {len(p2):,} characters")
    print(f"Phase 3 (Observer):     {len(p3):,} characters")
    print(f"Phase 4 (Receding MPC): {len(p4):,} characters")
    print(f"Phase 5 (PackML FSM):   {len(p5):,} characters")
    print(f"Phase 6 (Alarms):       {len(p6):,} characters")
    print(f"Phase 7 (Safety SIF):   {len(p7):,} characters")
    print(f"Phase 8 (Telemetry):    {len(p8):,} characters")
    print("-" * 80)
    print(f"Total Raw Structured Text: {raw_char_count:,} characters, {line_count:,} lines")

    MIN_CHARS = 250_000
    MAX_CHARS = 450_000

    if not (MIN_CHARS <= raw_char_count <= MAX_CHARS):
        raise ValueError(
            f"FATAL: Character count {raw_char_count:,} is outside strict bounds [{MIN_CHARS:,}, {MAX_CHARS:,}]!"
        )

    # Format user prompt and assistant response
    user_prompt = (
        "Generate an ultra-massive, mathematically exhaustive, production-grade IEC 61131-3 "
        "Structured Text FUNCTION_BLOCK for a commercial Twin-Screw Co-Rotating Reactive Polymer "
        "Compounding Extrusion Line (133 mm screw diameter, L/D = 48:1, 1,200 rpm, 1,800 kW drive) "
        "with 10 Gravimetric Loss-in-Weight Multi-Component Feeders (PP resin, glass fiber, flame retardant, "
        "talc, elastomer), 12 Liquid Injection Ports, 12 Barrel Heating/Cooling Zones, Dynamic Melt Gear "
        "Pump Pressure Regulation (Pin = 45 bar, Pdie = 220 bar), High-Vacuum Devolatilization Degassing "
        "Vents (-0.98 bar), and Strand Water Bath Underwater Pelletizer with Centrifugal Pellet Dryer."
    )

    assistant_content = f"```iec-st\n{full_st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Save to data/swarm_raw/agent_<uuid>.json
    agent_id = uuid.uuid4().hex[:8]
    output_dir = Path("data/swarm_raw")
    output_dir.mkdir(parents=True, exist_ok=True)
    output_file = output_dir / f"agent_{agent_id}.json"

    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset record to: {output_file}")
    file_size_bytes = output_file.stat().st_size
    print(f"File Size: {file_size_bytes:,} bytes")

    # Validate with validate_iec.py
    print("=" * 80)
    print("RUNNING VALIDATE_IEC.PY ON GENERATED JSON DATASET...")
    print("=" * 80)
    cmd = [
        sys.executable,
        "validate_iec.py",
        str(output_file),
        "--min-chars",
        str(MIN_CHARS),
        "--max-chars",
        str(MAX_CHARS)
    ]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator Output:\n" + res.stdout)
    if res.stderr:
        print("Validator STDERR:\n" + res.stderr)

    if res.returncode != 0:
        raise RuntimeError(f"validate_iec.py failed with return code {res.returncode}")

    print("=" * 80)
    print(f"VALIDATION PASSED PERFECTLY! JSON: {output_file}")
    print("=" * 80)
    return str(output_file), raw_char_count, agent_id

if __name__ == "__main__":
    build_dataset()
