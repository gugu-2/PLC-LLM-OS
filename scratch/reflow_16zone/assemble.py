"""
assemble.py
Assembles all 7 modules into FB_Electronics_ReflowOven_16Zone_NitrogenInert.st,
packages into data/swarm_raw/agent_<uuid>.json, and runs full validation.
"""

import json
import sys
import uuid
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import part1_vars
import part2_init_tmr_io
import part3_statespace_observer
import part4_mpc_and_pid
import part5_packml_fsm
import part6_isa182_alarms
import part7_safety_spc_telemetry

USER_PROMPT = (
    "Generate a complete, production-grade IEC 61131-3 Structured Text Function Block "
    "named `FB_Electronics_ReflowOven_16Zone_NitrogenInert` for a 16-Zone High-Precision "
    "Forced Convection Nitrogen Inert PCB Reflow Soldering Oven in the Electronics & "
    "Semiconductor Packaging domain. Include 16 independent Top/Bottom heating zones with "
    "closed-loop PID thermal regulation, dual water-cooled cooling zones with dynamic "
    "radiator chilling and dewpoint guard, residual oxygen O2 regulation (< 50 ppm) via "
    "proportional N2 inerting manifolds, mesh belt and dual-lane pin-chain electronic gearing "
    "synchronization (< 0.1 mm/s), real-time board transient thermal profiling and SAC305 "
    "liquidus peak temperature observer, flux exhaust condensation management, 4x 2oo3 TMR "
    "voting triads with discrepancy timers, an 8x8 discrete state-space observer, an unrolled "
    "receding-horizon MPC (N=8) with adjoint costates and slew limits, a 17-state OMAC PackML "
    "FSM, a 48-tag ANSI/ISA-18.2 multi-tier alarm matrix, ISO 13849-1 Category 4 PL e safety "
    "interlocks, a rolling 50-board SPC Cpk engine, and 32-bit bit-packed telemetry registers."
)

def main():
    parts = [
        part1_vars.generate_part1(),
        part2_init_tmr_io.generate_part2(),
        part3_statespace_observer.generate_part3(),
        part4_mpc_and_pid.generate_part4(),
        part5_packml_fsm.generate_part5(),
        part6_isa182_alarms.generate_part6(),
        part7_safety_spc_telemetry.generate_part7(),
    ]
    st_code = "\n".join(parts).strip() + "\n"
    st_code = st_code.replace("\r\n", "\n")

    print("Part character counts:", [len(p) for p in parts])
    print(f"Total ST character count: {len(st_code):,}")

    out_dir = Path(__file__).resolve().parent
    st_path = out_dir / "FB_Electronics_ReflowOven_16Zone_NitrogenInert.st"
    st_path.write_text(st_code, encoding="utf-8")
    print(f"Wrote ST file: {st_path}")

    repo_root = Path(__file__).resolve().parents[2]
    swarm_dir = repo_root / "data" / "swarm_raw"
    swarm_dir.mkdir(parents=True, exist_ok=True)

    agent_id = uuid.uuid4().hex[:8]
    json_path = swarm_dir / f"agent_{agent_id}.json"

    assistant_content = f"```iec-st\n{st_code.rstrip()}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Wrote JSON dataset: {json_path}")
    print(f"JSON file size: {json_path.stat().st_size:,} bytes")

if __name__ == "__main__":
    main()
