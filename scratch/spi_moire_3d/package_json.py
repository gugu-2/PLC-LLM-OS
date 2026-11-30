"""Packages the validated IEC 61131-3 Function Block into data/swarm_raw/agent_<uuid>.json."""

import json
import uuid
from pathlib import Path

ST_PATH = Path(__file__).parent / "FB_Electronics_SPI_DualLane_MoirePhaseProfilometry.st"
OUT_DIR = Path(__file__).resolve().parents[2] / "data" / "swarm_raw"

USER_PROMPT = """You are a 75+ years veteran Principal Automation Fellow & Cyber-Physical Systems Chair operating under the V7 Max-Persona Protocol.

YOUR SOLE MISSION:
Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Electronics & Semiconductor Packaging (Dual-Lane 3D Solder Paste Inspection Machine with Moiré Phase Profilometry):
`FB_Electronics_SPI_DualLane_MoirePhaseProfilometry`

MANDATORY SPECIFICATIONS:
1. TARGET CODE DENSITY: 350,000 to 480,000 characters of pristine, un-truncated IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments.
2. ARCHITECTURAL REQUIREMENTS:
   - Dual Independent Conveyor Lanes (Lane 1 Front / Lane 2 Rear) with IPC-HERMES-9852 / SMEMA handshakes, pneumatic side clamps, and vacuum hold-down pins.
   - Multi-Frequency 4-Way Azimuthal DLP Fringe Projectors (0 deg, 90 deg, 180 deg, 270 deg; Lambda1=400 [um], Lambda2=1200 [um], Lambda3=3600 [um]) + 25 MP CoaXPress CXP-12 CMOS Area Scan Camera (80 [fps]).
   - Discrete 8x8 State-Space Matrices (A, B, C, D) and Luenberger observer for XY linear gantry, piezo/VCM Z-focus stage, optical bridge thermal drift, and DLP radiometric flux: x[k+1] = A*x[k] + B*u[k] + L*(y_meas - y[k]).
   - Unrolled Receding-Horizon Model Predictive Control (MPC, N=8) with Projected Gradient Descent (PGD), Q/R/P quadratic cost, box limits, and actuator slew-rate clamping.
   - Real-Time 16-Zone Quadratic PCB Warp Surface Modeling & Dynamic Z-Stage Focus Feedforward.
   - 24-Pad-Cluster Solder Paste Deposit Geometry Observer (Height [um], Volume [mm3/%], Area [mm2/%], XY Offset [um], Bridging Clearance [um]) + Closed-Loop EWMA Feedback to SMT Screen Printer (X/Y/Theta, Squeegee Force/Speed, Stencil Wipe, Line-Hold).
   - 2oo3 Triple Modular Redundancy (TMR) Voting across 4 Critical Sensor Triads with discrepancy dwell timers and bumpless degradation.
   - 17-State Deterministic OMAC PackML Finite State Machine with Dual-Lane Arbitration.
   - ANSI/ISA-18.2 24-Channel Multi-Tier Alarms (HH, H, L, LL, deadband hysteresis, debounce, priority escalation).
   - ISO 13849-1 Category 4 PL e Dual-Channel Safety Interlocks (E-Stop, Front/Rear Guard Doors, Laser Cover, Light Curtains, STO Contactor EDM).
   - Rolling 50-Panel SPC Buffers (Cp, Cpk, Western Electric Rules) and 32-Bit Bit-Packed Telemetry Registers.
3. SYNTAX & PARITY:
   - Enclose output strictly inside ```iec-st ... ``` code fences.
   - Exact IF/END_IF;, CASE/END_CASE;, FOR/END_FOR; parity and bracketed physical units ([um], [nm], [%], [mm3], [mm2], [mm/s], [fps], [ms], [bar])."""

def main():
    st_code = ST_PATH.read_text(encoding="utf-8").strip()
    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_file = OUT_DIR / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)
    print(f"Saved dataset to: {out_file}")
    print(f"Inner ST char count: {len(st_code):,}")
    print(f"Assistant content char count: {len(assistant_content):,}")

if __name__ == "__main__":
    main()
