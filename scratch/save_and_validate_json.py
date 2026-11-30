# scratch/save_and_validate_json.py
"""
Saves the completed dataset to data/swarm_raw/agent_<uuid>.json and runs validation.
"""

import sys
import os
import json
import uuid
import subprocess

sys.path.insert(0, os.path.abspath("scratch"))
sys.path.insert(0, os.path.abspath("."))

from assemble_stamping import assemble

def run():
    print("Generating full Structured Text Function Block...")
    st_code = assemble(num_mpc_iterations=2)
    print(f"ST Code generated: {len(st_code):,} characters, {len(st_code.splitlines()):,} lines.")

    prompt = (
        "You are the Principal Automation Fellow & Cyber-Physical Systems Chair (V7 Max-Persona, 75+ years veteran industrial engineer).\n"
        "Your mission is to generate a massive, ultra-rigorous, production-ready, fully unrolled IEC 61131-3 Structured Text dataset for heavy manufacturing industry: Automotive & Commercial Vehicles.\n"
        "Target System: 6,000-Ton (60 MN) Automotive Multi-Station Servo Transfer Stamping Press Line with Multi-Axis Direct-Drive Servo Main Rams, Electronic High-Speed Transfer Bar Kinematic Synchronization (25 strokes/min), Dynamic Hydraulic Die Cushion Tonnage Balancing (4-Corner Real-Time Pressure Servo), Drawing Depth Micro-Correction, and Tooling Die Protection Laser Matrix.\n"
        "Target Function Block: FB_Automotive_Stamping_6000TonMultiStationServoTransferPress.\n"
        "Generate the complete Function Block with all VAR declarations, 2oo3 TMR voting across 4 sensor triads, 8x8 discrete state-space observer with Coulomb draw-in friction and frame compliance, unrolled receding-horizon MPC with projected gradient descent and slew limits, 16-stage PackML deterministic production FSM, ANSI/ISA-18.2 multi-tier process alarms with deadband hysteresis, ISO 13849-1 Category 4 PL e SIF safety interlocks, and 32-bit bit-packed industrial telemetry registers. Zero truncation, zero placeholders, complete mathematical expressions throughout."
    )

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    os.makedirs("data/swarm_raw", exist_ok=True)

    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    file_size = os.path.getsize(output_filename)
    print(f"Dataset successfully saved to: {output_filename} ({file_size:,} bytes)")

    # Run official validator
    print(f"\nRunning validate_iec.py on {output_filename}...")
    cmd = [sys.executable, "validate_iec.py", output_filename, "--min-chars", "100000"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    print("STDOUT:\n", result.stdout)
    if result.stderr:
        print("STDERR:\n", result.stderr)

    if result.returncode == 0:
        print(f"\n>>> VALIDATION SUCCESSFUL: agent_{agent_id}.json passed with 0 errors! <<<")
        return output_filename, len(st_code), agent_id
    else:
        print(f"\n>>> VALIDATION FAILED with code {result.returncode} <<<")
        sys.exit(1)

if __name__ == "__main__":
    run()
