# -*- coding: utf-8 -*-
"""
build_full_dataset.py
Assembles all phases for FB_Automotive_EV_CTC_DualLaserWobbleWeldingOCT,
verifies length (200k-350k), wraps in JSON record format, saves to
data/swarm_raw/agent_<uuid>.json, and validates with validate_iec.py.
"""

import os
import sys
import uuid
import json
import subprocess

sys.path.insert(0, os.path.abspath("."))

from scratch.ctc_laser.phase0_vars import generate_phase0
from scratch.ctc_laser.phase1_tmr import generate_phase1
from scratch.ctc_laser.phase2_statespace import generate_phase2
from scratch.ctc_laser.phase3_mpc import generate_phase3
from scratch.ctc_laser.phase4_packml import generate_phase4
from scratch.ctc_laser.phase5_alarms import generate_phase5
from scratch.ctc_laser.phase6_safety import generate_phase6
from scratch.ctc_laser.phase7_telemetry import generate_phase7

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
    assert 200_000 <= char_count <= 350_000, f"Character count {char_count} out of range [200,000, 350,000]"

    user_prompt = r"""# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (EV Battery Pack & Cell-to-Chassis CTC Manufacturing)
- **Target System**: High-Power Automated EV Battery Cell-to-Chassis (CTC) Multi-Beam 12 kW Fiber Laser Busbar Wobble Welding Gantry with Coaxial Optical Coherence Tomography (OCT) High-Speed Real-Time Keyhole Depth Measurement (100 kHz sampling, +/- 15 um penetration resolution), Dynamic Galvanometer Scanner Mirror Synchronous Motion, and Inert Argon Gas Flow Shroud Shielding
- **Target Function Block**: `FB_Automotive_EV_CTC_DualLaserWobbleWeldingOCT`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[W]`, `[kW]`, `[um]`, `[nm]`, `[m/s]`, `[mm/s]`, `[bar]`, `[l/min]`, `[deg C]`, `[kHz]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 distinct sensor triads (OCT Interferometric Keyhole Depth Transducers, Coaxial Photodiode Infrared Plume Sensors, Inert Argon Gas Mass Flow Meters, Chiller Laser Cavity Cooling Water Temperature Transmitters) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Rossoni-Steen hydrodynamic laser keyhole vapor cavity collapse and melt pool surface tension balance, Fourier transient thermal diffusion across multi-layer Copper/Aluminum dissimilar tab joints, and high-frequency 600 Hz elliptical wobble path trajectory superposition.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical fiber laser modulation power clamping (0..12,000 W) and galvo beam deflection speed slew rate limiting.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Battery Tray Hydraulic Fixture Clamping, Optical 3D Vision Tab Gap & Coplanarity Metrology, Argon Gas Pre-Purge (30 l/min), Coaxial OCT Pilot Beam Zeroing, Galvo High-Speed Figure-8 Wobble Initiation, Active Closed-Loop OCT Keyhole Depth Penetration Welding, Dynamic Corner Velocity Power De-Rating, Weld Crater Fill Ramp-Down (25 ms), Post-Weld Inert Shielding Quench, Inline Kelvin 4-Wire Micro-Resistance Quality Inspection (< 1.2 uOhm), Clamp Release & Gantry Rapid Retract, and Emergency Laser Beam Dump Shutter Trip (< 5 ms).
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on laser back-reflection optical power trip (> 350 W), OCT weld under-penetration / burn-through, shielding gas flow loss, laser protective glass cover contamination, and chiller cooling water overtemperature.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel laser enclosure safety door interlocks, Class 4 laser safety shutter monitoring, and gantry axis hardware overtravel limit switches.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`."""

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
    print(f"Executing validation: python validate_iec.py {output_filename} --min-chars 200000")
    result = subprocess.run([sys.executable, "validate_iec.py", output_filename, "--min-chars", "200000"], capture_output=True, text=True)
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
