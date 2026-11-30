"""Package FB_Electronics_SMT_StencilPrinter_ClosedLoopSPI.st into data/swarm_raw/agent_<uuid>.json."""

import os
import json
import uuid
from pathlib import Path

PROMPT_TEXT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years "
    "of domain experience in industrial PLC engineering and electronics SMT manufacturing automation.\n\n"
    "Generate a complete, mathematically rigorous IEC 61131-3 Structured Text Function Block "
    "`FB_Electronics_SMT_StencilPrinter_ClosedLoopSPI` for a Dual-Lane High-Speed SMT Solder Paste Stencil Printer "
    "with Closed-Loop Downstream 3D SPI Integration in the Electronics & Semiconductor Packaging domain.\n\n"
    "System & Mathematical Requirements:\n"
    "1. High-Speed Dual-Lane PCB Conveyor (Lane 1 / Lane 2, SMEMA / IPC-HERMES-9852, pneumatic snugger edge clamps, "
    "vacuum backup tooling nest lift table).\n"
    "2. Squeegee Dual-Proportional Closed-Loop Downforce (0..250 [N]) and Print Angle (45..65 [deg]) Regulation with "
    "traverse velocity (10..250 [mm/s]).\n"
    "3. Sub-Micron Vision Fiducial Alignment (< 0.5 [um]) with Dual Look-Up / Look-Down Cameras and UVW Alignment Stage.\n"
    "4. Closed-Loop Downstream 3D SPI (Moiré profilometry / laser triangulation) Auto-Offset Integration with recursive "
    "EWMA filtering, deadband hysteresis, and Chauvenet outlier rejection.\n"
    "5. Multi-Stage Under-Stencil Wiper (USW) Wash Cycle (Wet solvent drip, Vacuum extraction, Dry paper advance) with "
    "solvent pump and vacuum blower regulation.\n"
    "6. Real-Time Solder Paste Rheology & Thixotropic Viscosity Observer (Herschel-Bulkley / Casson non-Newtonian shear "
    "rate model, temperature/humidity compensation, automatic dummy kneading routine on printer idle).\n"
    "7. Full Cyber-Physical Stack:\n"
    "   - Phase 1: 2oo3 Triple Modular Redundancy (TMR) voting across 4 sensor triads with pairwise discrepancy timers "
    "and bumpless degradation.\n"
    "   - Phase 2: Discrete 8x8 State-Space matrices (A, B, C, D), Luenberger observer innovation update, and "
    "electro-thermo-mechanical coupling.\n"
    "   - Phase 3: Receding-Horizon MPC (N=8 unrolled fast horizon with 2 explicit Projected Gradient Descent passes, "
    "Q/R/P penalties, box bounds, slew-rate clamping, and bumpless Auto/Manual handoff).\n"
    "   - Phase 4: 17-State PackML FSM (`CASE eState OF`) plus 16-step SMT Stencil Printing execute sequencer (`CASE iSubStep OF`).\n"
    "   - Phase 5: ANSI/ISA-18.2 24-channel multi-tier alarm matrix (HH/H/L/LL, deadband hysteresis, on/off debounce) "
    "and rolling 50-board SPC Cpk & Nelson trend engine.\n"
    "   - Phase 6: ISO 13849-1 Category 4 PL e dual-channel Safety Instrumented Functions (SIF-01..06) with EDM "
    "and Safe Torque Off gating.\n"
    "   - Phase 7: 32-bit bit-packed industrial telemetry and diagnostic status registers.\n"
    "8. Enclose strictly within ```iec-st ... ``` with 100% balanced IF/CASE/FOR/comment parity and physical units in brackets."
)

def main():
    root = Path(__file__).resolve().parents[2]
    st_path = Path(__file__).resolve().parent / "FB_Electronics_SMT_StencilPrinter_ClosedLoopSPI.st"
    code_text = st_path.read_text(encoding="utf-8").strip()

    assistant_content = f"```iec-st\n{code_text}\n```"
    record = {
        "messages": [
            {"role": "user", "content": PROMPT_TEXT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = root / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset to: {out_file}")
    print(f"Raw ST char count: {len(code_text):,}")
    print(f"Assistant message char count: {len(assistant_content):,}")
    return out_file

if __name__ == "__main__":
    main()
