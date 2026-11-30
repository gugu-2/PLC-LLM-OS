# -*- coding: utf-8 -*-
"""
build_full_dataset.py
Assembles all phases for FB_Automotive_BIW_RemoteLaserWelding_DynamicScanHead,
verifies length strictly between 250,000 and 450,000 characters,
wraps in JSON record format, saves to data/swarm_raw/agent_<uuid>.json,
and validates with validate_iec.py.
"""

import os
import sys
import uuid
import json
import subprocess

# Ensure workspace root is in sys.path
sys.path.insert(0, os.path.abspath("."))

from scratch.remote_laser_weld.phase0_vars import generate_phase0
from scratch.remote_laser_weld.phase1_tmr import generate_phase1
from scratch.remote_laser_weld.phase2_observer import generate_phase2
from scratch.remote_laser_weld.phase3_mpc import generate_phase3
from scratch.remote_laser_weld.phase4_packml import generate_phase4
from scratch.remote_laser_weld.phase5_alarms import generate_phase5
from scratch.remote_laser_weld.phase6_safety import generate_phase6
from scratch.remote_laser_weld.phase7_telemetry import generate_phase7

def main():
    p0 = generate_phase0()
    p1 = generate_phase1()
    p2 = generate_phase2()
    p3 = generate_phase3(num_iterations=2)
    p4 = generate_phase4()
    p5 = generate_phase5()
    p6 = generate_phase6()
    p7 = generate_phase7()

    code_st = "\n\n".join([p0, p1, p2, p3, p4, p5, p6, p7])
    char_count = len(code_st)
    print(f"Generated Structured Text length: {char_count:,} characters")

    # If below 250k, we can increase iterations or details.
    if char_count < 250_000:
        print("Length below 250,000, increasing MPC iterations to 3...")
        p3 = generate_phase3(num_iterations=3)
        code_st = "\n\n".join([p0, p1, p2, p3, p4, p5, p6, p7])
        char_count = len(code_st)
        print(f"Adjusted Structured Text length: {char_count:,} characters")

    assert 250_000 <= char_count <= 450_000, f"Character count {char_count} out of range [250,000, 450,000]"

    user_prompt = r"""# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (BIW Body Assembly & Laser Processing)
- **Target System**: Automated Automotive BIW High-Speed Remote Laser Beam Scanner Welding Station (Automotive Doors, Tailgates & B-Pillar Structural Assemblies) with 3D Dynamic Focus High-Speed Galvanometer Scan Head (6 kW Single-Mode Fiber Laser), Real-Time High-Speed Coaxial Camera Optical Seam Tracking (+/- 20 um tracking accuracy), Dynamic Weld Seam Keyhole Plasma & Molten Pool Temperature Photodiode Sensor Arrays, Closed-Loop Laser Power Ramp Modulation (0..6,000 W), Dynamic Fixture Pneumatic Clamping Banks (24 toggle clamps with position feedback), and SIF Category 4 PL e Laser Safety Optical Enclosure Active Wall Sensors.
- **Target Function Block**: `FB_Automotive_BIW_RemoteLaserWelding_DynamicScanHead`
- **MANDATORY VOLUME**: **250,000 to 450,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[W]`, `[kW]`, `[um]`, `[mm]`, `[m/min]`, `[mm/s]`, `[rad]`, `[mrad]`, `[bar]`, `[deg C]`, `[ms]`, `[%]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 distinct sensor triads (Laser Cavity Output Power Photodiodes, Coaxial Keyhole Temperature IR Sensors, Galvo X/Y Mirror Capacitive Position Encoders, Dynamic Z-Focus Collimator Resolvers, Shielding Cross-Jet Air Pressure Transducers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), keyhole hydrodynamic vapor recoil and surface tension balance (Rossoni-Steen penetration model), 3D multi-point heat conduction transient thermal field, laser beam caustic focus Rayleigh length equation, and dynamic clamp deflection strain observer.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon N=8 unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with fiber laser modulation analog voltage and galvo mirror torque acceleration clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Tooling Nest Component Detect, Sequential 24-Clamp Pneumatic Lock, Optical Seam Pre-Scan Trajectory Mapping, Laser Safety Enclosure Seal Interlock Verify, Beam Delivery Optical Shutter Open, Galvo Pre-Position Lead-In, Piercing & Power Ramp-Up, High-Speed Remote Stitch Welding (up to 12 m/min), Crater Fill Power Deceleration Ramp, Intermediate Mirror Settle & Skip Motion, Post-Weld Joint Optical Metrology Inspection, Clamp Unlock Sequencing, Skid Outfeed Transfer Handshake, Optics Protective Cover Slide Clean Cycle, Emergency Beam Dump PL e Trip.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on laser optical back-reflection spike, keyhole collapse / blowout detection, cover slide thermal rise, galvo tracking error (> 25 um), cross-jet pressure drop, fixture clamp unseated detect.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Active laser guard enclosure multi-layer thermal foil breach sensors (< 10 ms fast shutter drop), dual-channel door interlock switches, beam dump cooling water flow interlock, robot gantry crash sensor.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics across weld penetration depth and stitch gap width."""

    assistant_code = f"```iec-st\n{code_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_uuid}.json"

    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved dataset to: {output_filename}")
    print(f"File size on disk: {os.path.getsize(output_filename):,} bytes")

    # Run validation
    print(f"Executing validation: python validate_iec.py {output_filename} --min-chars 250000 --max-chars 450000")
    result = subprocess.run([sys.executable, "validate_iec.py", output_filename, "--min-chars", "250000", "--max-chars", "450000"], capture_output=True, text=True)
    print("Validator STDOUT:\n", result.stdout)
    if result.stderr:
        print("Validator STDERR:\n", result.stderr)

    if result.returncode == 0:
        print(">>> ALL VALIDATION CHECKS PASSED WITH 0 ERRORS! <<<")
        return output_filename, char_count
    else:
        print(">>> VALIDATION FAILED! <<<")
        sys.exit(1)

if __name__ == "__main__":
    main()
