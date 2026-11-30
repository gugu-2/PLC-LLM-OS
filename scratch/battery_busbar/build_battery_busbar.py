#!/usr/bin/env python3
"""
scratch/battery_busbar/build_battery_busbar.py
Assembles all modules of FB_Automotive_EV_BatteryModule_LaserBusbarWobbleWelding,
validates syntax & parity with validate_iec.py, checks character bounds [250,000, 450,000],
and writes the final validated JSON dataset to data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/battery_busbar to path
sys.path.insert(0, str(Path(__file__).parent))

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
    print("LUMINA CYBER-PHYSICAL AUTOMATION ENGINE — EV BATTERY BUSBAR LASER WELDING DATASET")
    print("=" * 80)

    st_code = assemble_full_st().strip()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())

    print(f"Total Assembled Structured Text:")
    print(f"  Character Count: {char_count:,}")
    print(f"  Line Count:      {line_count:,}")

    # Check bounds strictly between 250,000 and 450,000 characters
    if char_count < 250000:
        print(f"ERROR: Character count {char_count:,} is BELOW 250,000!")
        sys.exit(1)
    if char_count > 450000:
        print(f"ERROR: Character count {char_count:,} EXCEEDS 450,000!")
        sys.exit(1)
    print("SUCCESS: Character count is strictly within [250,000, 450,000]!")

    # Verify parity with validate_iec check_parity
    sys.path.insert(0, os.getcwd())
    from validate_iec import check_parity
    parity_res = check_parity(st_code, min_chars=200000)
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

    print("Counts:")
    for k, v in parity_res['counts'].items():
        print(f"  {k}: {v}")

    # Prepare JSON dataset
    prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (EV Battery Module Assembly & Laser Welding)
- **Target System**: High-Speed Automotive EV Battery Module Busbar Laser Wobble Welding Cell (Prismatic/Blade Cell Tab-to-Busbar Welding, 240 Welds/Module, 6 kW Single-Mode Fiber Laser with Coaxial High-Speed Pyrometer Temperature Feedback) with Dynamic Laser Wobble Amplitude & Frequency Modulation (0..4 mm, 200..1,000 Hz), Real-Time Penetration Depth Optical Keyhole Observer, Pneumatic Multi-Finger Clamping Bar Pressure Sensing, Four-Point Kelvin Resistance Micro-Ohm Meter In-Line Quality Gating, and SIF Category 4 PL e Class 4 Laser Safety Shutter Enclosure Interlocks.
- **Target Function Block**: `FB_Automotive_EV_BatteryModule_LaserBusbarWobbleWelding`
- **MANDATORY VOLUME**: **250,000 to 450,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: Over 200 strongly typed I/O and internal state variables with bracketed SI units `[W]`, `[kW]`, `[um]`, `[mm]`, `[m/s]`, `[Hz]`, `[uOhm]`, `[deg C]`, `[bar]`, `[l/min]`, `[ms]`, `[%]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 sensor triads (Laser Output Power Photodiodes, Coaxial Molten Pool Pyrometers, Pneumatic Clamp Finger Force Load Cells, Galvanometer Scanner Optical Position Resolvers, Inert Argon Shielding Flow Turbine Transducers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), copper/aluminum dissimilar metal thermal diffusion and dynamic keyhole penetration depth model, intermetallic compound (Al2Cu) thickness growth kinetics, Lissajous wobble oscillation trajectory kinematics, and in-line Kelvin 4-wire contact resistance model.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with fiber laser modulation voltage and galvo mirror torque acceleration clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Battery Module Conveyor Infeed & Pin Locate, Multi-Finger Pneumatic Clamping Bar Lock, 3D Laser Seam Tracking Pre-Scan, Optical Shutter Open, Galvo Wobble Lead-In, Piercing & Power Ramp, 240-Tab High-Speed Laser Wobble Weld Sequence, Crater Fill Power Down-Ramp, Optical Inspection Post-Scan, 4-Point Kelvin Micro-Resistance Test Handshake, Clamping Bar Retract, Module Outfeed Handshake, Optics Protective Glass Cleaning Cycle, Emergency Beam Dump PL e Trip.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on laser optical back-reflection spike, weld penetration depth under-weld/blow-through, joint micro-resistance excessive (> 12 uOhm), galvo tracking error (> 20 um), argon shielding gas pressure drop, clamp pressure failure.
7. **Phase 6: Safety SIS / SIF ISO 13849-1 Category 4 PL e Interlocks**: Class 4 laser safety optical enclosure active barrier wall sensors (< 10 ms fast shutter trip), dual-channel door safety interlock switches, laser chiller coolant flow interlock, robot gantry collision sensor.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics across weld penetration depth and joint electrical resistance."""

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_uuid = uuid.uuid4().hex[:8]
    output_path = f"data/swarm_raw/agent_{agent_uuid}.json"
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset to {output_path}")

    # Validate file using validate_iec.py
    cmd = ["python", "validate_iec.py", output_path, "--min-chars", "200000"]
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
        print("PERFECT VALIDATION PASS!")
        print(f"Agent UUID: {agent_uuid}")
        print(f"Target File: {output_path}")
        print(f"Character Count: {char_count:,}")

if __name__ == "__main__":
    main()
