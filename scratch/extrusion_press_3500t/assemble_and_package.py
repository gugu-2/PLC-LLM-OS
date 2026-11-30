# assemble_and_package.py
"""
Assembles all 6 modular Structured Text builder parts into the complete
FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam.st file, checks counts,
and packages the dataset into data/swarm_raw/agent_<uuid>.json.
"""

import json
import uuid
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import part1_header_vars
import part2_init_and_tmr
import part3_statespace_observer
import part4_mpc_isothermal
import part5_packml_fsm
import part6_alarms_safety_telemetry

USER_PROMPT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience "
    "in industrial PLC engineering and heavy metallurgical extrusion press automation.\n\n"
    "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block named "
    "`FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam` for a 3,500-Ton (35,000 kN) Direct Aluminum Extrusion Press "
    "with Dynamic Isothermal Extrusion Ram Speed Control (Main Hydraulic Ram 315-bar Pressure Control, Container Housing "
    "Induction Heating with 4 Thermal Zones at 450 deg C, Non-Contact Multi-Wavelength Optical Pyrometer Profile Exit "
    "Temperature Feedback, Dynamic Billet Deformation & Adiabatic Heat Generation Observer, Active Nitrogen Die Cooling "
    "Injection, and ISO 13849-1 Cat 4 PL e Safety Enclosure & Pre-Fill Decompression Interlocks).\n\n"
    "Include complete cyber-physical mathematics: 8x8 discrete State-Space matrices (A, B, C, D, L), unrolled receding-horizon "
    "MPC (N=8) with Projected Gradient Descent (PGD), 6-triad 2oo3 TMR voting logic with discrepancy timers and bumpless "
    "degradation, 17-state PackML FSM with 10-stage extrusion execute cycle, 24-tag ANSI/ISA-18.2 multi-tiered alarm matrix, "
    "Cat 4 PL e dual-channel safety interlocks, 32-bit bit-packed telemetry registers, and rolling 50-billet SPC Cpk statistical buffers."
)

def main():
    p1 = part1_header_vars.build_part1()
    p2 = part2_init_and_tmr.build_part2()
    p3 = part3_statespace_observer.build_part3()
    p4 = part4_mpc_isothermal.build_part4(num_pgd_iters=3)
    p5 = part5_packml_fsm.build_part5()
    p6 = part6_alarms_safety_telemetry.build_part6()

    full_st = "\n".join([p1, p2, p3, p4, p5, p6]).strip() + "\n"
    char_count = len(full_st)
    print(f"Part 1 (Header & VARs):         {len(p1):,} chars")
    print(f"Part 2 (Init & 6-Triad TMR):    {len(p2):,} chars")
    print(f"Part 3 (8x8 State-Space Obs):   {len(p3):,} chars")
    print(f"Part 4 (Unrolled N=8 MPC PGD):  {len(p4):,} chars")
    print(f"Part 5 (17-State PackML FSM):   {len(p5):,} chars")
    print(f"Part 6 (ISA-18.2/Cat4/SPC/32b): {len(p6):,} chars")
    print(f"TOTAL ST CHARACTER COUNT:       {char_count:,} chars")

    out_dir = Path(__file__).resolve().parent
    st_path = out_dir / "FB_Metallurgy_ExtrusionPress_3500Ton_IsothermalRam.st"
    st_path.write_text(full_st, encoding="utf-8")
    print(f"Wrote ST file: {st_path}")

    repo_root = out_dir.parent.parent
    swarm_dir = repo_root / "data" / "swarm_raw"
    swarm_dir.mkdir(parents=True, exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    json_path = swarm_dir / f"agent_{agent_uuid}.json"

    fenced_code = f"```iec-st\n{full_st.rstrip()}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": fenced_code}
        ]
    }
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Packaged JSON dataset: {json_path} (fenced chars: {len(fenced_code):,})")

if __name__ == "__main__":
    main()