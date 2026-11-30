# scratch/build_hot_strip_mill.py
"""
Complete Assembler and Dataset Generator for FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC
Domain: Mechanical Engineering & Heavy Metallurgy
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch directory to sys.path
scratch_dir = Path(__file__).resolve().parent
if str(scratch_dir) not in sys.path:
    sys.path.insert(0, str(scratch_dir))

from hotmill_p1_vars import generate_p1_vars
from hotmill_p2_tmr import generate_p2_tmr
from hotmill_p3_observer import generate_p3_observer
from hotmill_p4_mpc import generate_p4_mpc
from hotmill_p5_fsm import generate_p5_fsm
from hotmill_p6_alarms import generate_p6_alarms
from hotmill_p7_safety import generate_p7_safety
from hotmill_p8_telemetry import generate_p8_telemetry

PROMPT_TEXT = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

# MISSION: GENERATE MASSIVE 250,000 - 450,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Mechanical Engineering & Heavy Metallurgy
- **Target System**: 7-Stand 4-High Continuous Hot Strip Finishing Mill (F1 through F7, 5,500 kW AC synchronous drives per stand) with 6 Interstand Hydraulic Loopers, Dynamic Strip Interstand Tension Regulation (Tstrip = 12 MPa), Fast Hydro-Mechanical Automatic Gauge Control (H-AGC) with Work Roll Bending & Shifting for CVC Strip Crown Compensation, 3-Zone Interstand Strip Cooling Spray Headers, and Rolling Force Multi-Zone Load Cell Load Distribution.
- **Target Function Block**: `FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC`
- **MANDATORY VOLUME**: **250,000 to 450,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 250 typed inputs, outputs, state variables with bracketed SI units `[kN]`, `[MN]`, `[MPa]`, `[mm]`, `[um]`, `[m/s]`, `[rpm]`, `[deg C]`, `[bar]`, `[l/min]`, `[kW]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Sensor Voting**: 6 sensor triads across 7 stands and 6 loopers (Load Cells DS/OS, Looper Angle Resolvers, Interstand Tensiometers, Pyrometers, Laser Speed Encoders, X-Ray Exit Thickness Gauge) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Sims rolling force model ($F_{roll} = w \cdot k_{flow} \cdot \sqrt{R' \Delta h} \cdot Q_p$), Hitchcock flattened roll radius, interstand looper hydrodynamic mass-spring-damper angular dynamics, dynamic work roll thermal crown expansion, and strip interstand tension transfer functions.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with hydraulic screw-down cylinder displacement and main roll motor speed trim clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Mill Zero-Tare Calibration, Roll Gap Pre-Setting, Strip Threading Head Impact F1..F7, Dynamic Looper Raise Soft Touch, Closed-Loop Tension & AGC Lock, Steady-State High-Speed Rolling (18 m/s), Interstand Spray Cooling Modulation, Strip Tailout Sequential Roll Drop, Roll Bending Profile Adjust, Roll Change Quick Shifting, Cobble Abort Emergency Roll Open PL e.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on rolling force overload (> 38 MN), strip exit thickness error (> +/- 20 um), interstand tension collapse (< 2 MPa), looper over-angle, motor drive over-current, cobble detection.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Cobble detector high-speed hydraulic roll dump (< 30 ms), roll bite entry safety light curtains, high-pressure hydraulic accumulator isolation lock, roll change carriage interlocks.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics.
"""

def assemble_st_code():
    parts = [
        generate_p1_vars(),
        generate_p2_tmr(),
        generate_p3_observer(),
        generate_p4_mpc(),
        generate_p5_fsm(),
        generate_p6_alarms(),
        generate_p7_safety(),
        generate_p8_telemetry()
    ]
    return "\n\n".join(parts)

def main():
    print("================================================================================")
    print("Assembling FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC...")
    print("================================================================================")
    
    st_code = assemble_st_code()
    char_len = len(st_code)
    lines_len = len(st_code.splitlines())
    print(f"Generated Structured Text: {lines_len:,} lines, {char_len:,} characters.")

    # Check bounds
    MIN_TARGET = 250_000
    MAX_TARGET = 450_000
    if char_len < MIN_TARGET:
        raise ValueError(f"Character count {char_len:,} is below minimum {MIN_TARGET:,}!")
    if char_len > MAX_TARGET:
        raise ValueError(f"Character count {char_len:,} exceeds maximum {MAX_TARGET:,}!")
    print(f"Character count check: PASS ({MIN_TARGET:,} <= {char_len:,} <= {MAX_TARGET:,})")

    # Format assistant output inside iec-st code fence
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "instruction": PROMPT_TEXT.strip(),
        "input": "",
        "output": assistant_content,
        "messages": [
            {"role": "user", "content": PROMPT_TEXT.strip()},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Generate isolated UUID and target file
    agent_id = uuid.uuid4().hex[:8]
    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{agent_id}.json"

    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully saved to: {out_file}")
    print(f"Output File Size: {out_file.stat().st_size:,} bytes")

    # Run validation with validate_iec.py
    print("\nRunning validate_iec.py parity audit...")
    cmd = [sys.executable, "validate_iec.py", str(out_file), "--min-chars", "200000"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator Output:\n" + result.stdout)
    if result.stderr:
        print("Validator Stderr:\n" + result.stderr)

    if result.returncode != 0:
        print("VALIDATION FAILED!")
        sys.exit(1)
    else:
        print("ALL VALIDATION CHECKS PASSED PERFECTLY WITH ZERO ERRORS!")
        print(f"EVOLUTION COMPLETE: FB_Steel_HotStripFinishingMill_7StandHydraulicLooperAGC | File: {out_file.name} | Chars: {char_len:,}")

    return out_file

if __name__ == "__main__":
    main()
