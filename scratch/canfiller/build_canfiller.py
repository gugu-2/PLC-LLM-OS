#!/usr/bin/env python3
"""
scratch/canfiller/build_canfiller.py
Assembles all phases of FB_FoodBev_RotaryCanFiller_120ValveCounterPressure,
validates syntax & parity with validate_iec.py, checks character bounds [280,000, 420,000],
and writes the final validated JSON dataset to data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/canfiller and root workspace to path
current_dir = Path(__file__).parent.resolve()
workspace_dir = current_dir.parent.parent.resolve()
sys.path.insert(0, str(current_dir))
sys.path.insert(0, str(workspace_dir))

from p1_vars import generate_phase1_vars
from p2_tmr import generate_phase2_tmr
from p3_observer import generate_phase3_observer
from p4_mpc import generate_phase4_mpc
from p5_fsm import generate_phase5_fsm
from p6_alarms import generate_phase6_alarms
from p7_safety import generate_phase7_safety
from p8_telemetry import generate_phase8_telemetry

def assemble_full_st() -> str:
    parts = [
        generate_phase1_vars(),
        generate_phase2_tmr(),
        generate_phase3_observer(),
        generate_phase4_mpc(),
        generate_phase5_fsm(),
        generate_phase6_alarms(),
        generate_phase7_safety(),
        generate_phase8_telemetry()
    ]
    return "\n".join(parts)

def main():
    print("=" * 80)
    print("LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — ROTARY CAN FILLER DATASET BUILDER")
    print("=" * 80)

    st_code = assemble_full_st().strip()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())

    print(f"Total Assembled Structured Text:")
    print(f"  Character Count: {char_count:,}")
    print(f"  Line Count:      {line_count:,}")

    # Check bounds [280,000, 420,000]
    min_target = 280000
    max_target = 420000
    if char_count < min_target:
        print(f"ERROR: Character count {char_count:,} is BELOW {min_target:,}!")
        sys.exit(1)
    if char_count > max_target:
        print(f"ERROR: Character count {char_count:,} EXCEEDS {max_target:,}!")
        sys.exit(1)
    print(f"SUCCESS: Character count is strictly within [{min_target:,}, {max_target:,}]!")

    # Verify parity with validate_iec check_parity
    from validate_iec import check_parity
    parity_res = check_parity(st_code, min_chars=min_target)
    print(f"Parity Check Verdict: {parity_res['verdict']}")
    if parity_res['errors']:
        print("Parity Errors:")
        for err in parity_res['errors']:
            print(f"  - {err}")
        sys.exit(1)
    if parity_res['warnings']:
        print("Parity Warnings:")
        for warn in parity_res['warnings']:
            print(f"  - {warn}")

    print("Parity Counts:")
    for k, v in parity_res['counts'].items():
        print(f"  {k}: {v}")

    # Prepare prompt & JSON dataset
    prompt = """# MISSION: GENERATE MASSIVE 280,000 - 420,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Food & Beverage Processing (High-Speed Rotary Packaging Line)
- **Target Asset**: 120-Valve High-Speed Rotary Beer & Carbonated Beverage Can Filler with Multi-Phase Isobaric Counter-Pressure Filling, Double CO2 Pre-Evacuation, High-Pressure Sterile Water Jetting (Fobbing), Under-Cover CO2 Gassing, and Electromagnetic Flow Metering (90,000 cans/hour throughput).
- **Target Function Block**: `FB_FoodBev_RotaryCanFiller_120ValveCounterPressure`
- **MANDATORY VOLUME**: **280,000 to 420,000 characters** of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

## CYBER-PHYSICAL & MATHEMATICAL RIGOR:
1. **VAR Declarations**: Over 300 strongly-typed physical variables with bracketed SI engineering units: `[bar]`, `[deg C]`, `[ml]`, `[m3/h]`, `[rpm]`, `[ppb]`, `[ms]`, `[kg/h]`.
2. **Phase 1 & 2: 2oo3 TMR Sensor Voting & Discrepancy Filtering**: 5 multi-channel sensor triads (Bowl Pressure, Bowl Level, CO2 Supply Pressure, Liquid Feed Temp, Dissolved Oxygen DO in Header) with leaky integrator discrepancy timers, Boolean fault isolation, bumpless median voting, and degraded failover modes.
3. **Phase 3: 8x8 Cyber-Physical Observer & State-Space Propagation**: Discrete state propagation $x_{k+1} = A x_k + B u_k$, Taylor series matrix exponential expansion, Kalman error covariance update, Henry's law CO2 gas-liquid solubility equilibrium, compressible Bernoulli valve throttling, Bessel cylindrical hydrodynamic slosh dynamics, and Laplace-Young surface tension foam dissipation model.
4. **Phase 4: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N=8$, 2-pass unrolled Projected Gradient Descent (PGD), quadratic penalty weights Q, R, P, backward adjoint costate recursion ($\lambda_k$), gradient vector evaluation, and actuator slew rate limits.
5. **Phase 5: Deterministic PackML Finite State Machine & 120-Valve Carousel**: 17 PackML operational states, 12 discrete filling sub-phases per valve station (Can Centering/Seal, Vacuum Pre-Evac 1, CO2 Flush 1, Vacuum Pre-Evac 2, Counter-Pressure Equalize, Fast Laminar Fill, Slow Precision Trim, Settling, Snift 1 Slow Exhaust, Snift 2 Fast Exhaust, Can Lowering/Discharge, High-Pressure Sterile Fobbing), 4-quadrant valve sector diagnostics, and 6-stage CIP/SIP sanitization engine.
6. **Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Matrix**: 14 supervised parameters evaluated across High-High, High, Low, Low-Low tiers with deadband hysteresis, debounce qualification timers, priority escalation, and automated mitigation trips.
7. **Phase 7: ISO 13849-1 Category 4 / PL e Safety Instrumented Functions (SIFs)**: Dual-channel cross-monitored safety gates, hardwired E-stop loop, container burst detection with automated 3-revolution sanitizing washdown and valve quarantine, enclosure CO2 ambient leak dump dampers, Safe Limited Speed (SLS), and Safe Torque Off (STO) feedback supervision.
8. **Phase 8: 32-Bit Bit-Packed Telemetry & SPC Totalization**: Machine status bitfields (`dwStatusWord1..4`, `dwAlarmWord1..8`), 120 individual station quarantine masks, rolling 50-can statistical process control (Mean, StdDev, Cp, Cpk, Western Electric run rules), and OEE engine."""

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_uuid = uuid.uuid4().hex[:8]
    output_dir = workspace_dir / "data" / "swarm_raw"
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / f"agent_{agent_uuid}.json"

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset to {output_path}")

    # Validate file using validate_iec.py
    cmd = [sys.executable, str(workspace_dir / "validate_iec.py"), str(output_path), "--min-chars", str(min_target)]
    print(f"Running validation: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator Output:")
    print(res.stdout)
    if res.returncode != 0:
        print("Validator Stderr:")
        print(res.stderr)
        print("VALIDATION FAILED!")
        sys.exit(1)
    else:
        print("=" * 80)
        print("ALL VALIDATION CHECKS PASSED PERFECTLY!")
        print(f"Agent UUID:      {agent_uuid}")
        print(f"Saved File:      {output_path}")
        print(f"Character Count: {char_count:,} chars")
        print(f"Line Count:      {line_count:,} lines")
        print("=" * 80)

if __name__ == "__main__":
    main()
