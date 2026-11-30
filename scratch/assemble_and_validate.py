#!/usr/bin/env python3
"""
scratch/assemble_and_validate.py
Assembles all modules of FB_FoodBev_AsepticCarton_eBeamSterilizationCarousel,
checks character length, verifies parity with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess

from build_aseptic_ebeam import generate_header_and_io
from gen_phase1_tmr import generate_phase1_tmr
from gen_phase2_state_space import generate_phase2_state_space
from gen_phase3_mpc import generate_phase3_mpc
from gen_phase4_packml import generate_phase4_packml
from gen_phase5_alarms import generate_phase5_alarms
from gen_phase6_safety import generate_phase6_safety
from gen_phase7_telemetry import generate_phase7_telemetry

def assemble():
    parts = []
    print("Generating Header and IO...")
    parts.append(generate_header_and_io())
    
    print("Generating Phase 1: 2oo3 TMR Voting...")
    parts.append(generate_phase1_tmr())
    
    print("Generating Phase 2: State-Space & Cyber-Physical Observer...")
    parts.append(generate_phase2_state_space())
    
    print("Generating Phase 3: Receding-Horizon MPC with PGD...")
    parts.append(generate_phase3_mpc(num_iterations=1))
    
    print("Generating Phase 4: 16-Stage PackML FSM...")
    parts.append(generate_phase4_packml())
    
    print("Generating Phase 5: ANSI/ISA-18.2 Process Alarms...")
    parts.append(generate_phase5_alarms())
    
    print("Generating Phase 6: Safety SIS Category 4 PL e Interlocks...")
    parts.append(generate_phase6_safety())
    
    print("Generating Phase 7: 32-Bit Telemetry & Status Words...")
    parts.append(generate_phase7_telemetry())
    
    full_code = "\n".join(parts)
    return full_code

def main():
    code = assemble()
    char_count = len(code)
    line_count = len(code.splitlines())
    print("=" * 60)
    print(f"Total Assembled IEC 61131-3 Code Statistics:")
    print(f"Character Count: {char_count:,} characters")
    print(f"Line Count:      {line_count:,} lines")
    print("=" * 60)

    # Verify character threshold
    if char_count < 200000:
        print(f"ERROR: Character count {char_count} is below mandatory 200,000!")
        sys.exit(1)
    elif char_count > 600000:
        print(f"WARNING: Character count {char_count} exceeds 600,000!")

    user_prompt = """# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Food & Beverage Processing (Ultra-Clean Aseptic Packaging)
- **Target System**: High-Speed Rotary Aseptic Liquid Beverage Carton Filling Machine with Low-Energy Electron Beam (eBeam) Carton Surface Sterilization Carousel (54,000 packs/hour, 900 packs/min), Class 100 (ISO 5) Positive-Pressure Sterile Air Isolator Chamber (HEPA Overpressure +50 Pa), 36-Head High-Precision Coriolis Mass Flow Dosing Valve Carousel, and Ultrasonic High-Frequency Induction Cap Sealing
- **Target Function Block**: `FB_FoodBev_AsepticCarton_eBeamSterilizationCarousel`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[kV]`, `[mA]`, `[kGy]`, `[Pa]`, `[m3/h]`, `[g/s]`, `[deg C]`, `[bar]`, `[rpm]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 distinct sensor triads (eBeam Accelerator High-Voltage Accelerating Anode Sensors, Isolator Overpressure Differential Transmitters, Sterile Surge Tank Aseptic Product Pressure Transmitters, Dosing Carousel Angular Encoders) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]), electron beam Monte Carlo energy absorption depth profile in polymer barrier laminate (D_dose = int (dE/dx)*Phi dt, target log-6 reduction F_kill >= 25 kGy), dynamic isolator chamber sterile air turbulence boundary layer mass balance, Coriolis liquid dosing mass cutoff with velocity head dynamic compensation.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon N = 8 unrolled forward state trajectories, quadratic state/input weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with physical eBeam cathode filament emission current clamping and Coriolis servo piezo filling valve slew rate limiting.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Isolator Vaporized Hydrogen Peroxide (VHP) Sterilization Phase, Sterile Air Decontamination Aeration Flush, eBeam High-Voltage Vacuum Soft-Start (110 kV, 18 mA), Carton Sleeve Infeed Bottom Forming, In-Line Dual-Sided eBeam Electron Irradiation (Log-6 Spore Kill), Sterile Filling Zone Infeed Synchronization, Coriolis Micro-Dosing Mass Dispense (250 ml +/- 0.25 g), Top Folding & Ultrasonic Nitrogen Purge Flange Induction Seal, Dynamic In-Line Checkweighing & Carton Reject Arm, Automated 5-Step Caustic/Acid Clean-in-Place (CIP), and Category 4 eBeam Radiation Shutter Fast Lockout (< 12 ms).
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on eBeam dose under-exposure (< 20 kGy), sterile isolator pressure loss (< +25 Pa), dosing weight out-of-tolerance, filling valve seat leak, and lead shielding radiation leakage sensor trip.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel radiation safety interlock gate switches, electron beam high-voltage emergency discharge crowbar, and filler infeed pinch point laser curtains.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_id}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully written to {filename}")

    # Validate with validate_iec.py
    cmd = [sys.executable, "validate_iec.py", filename]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("Validation Output:")
    print(res.stdout)
    if res.stderr:
        print("Validation Error Output:")
        print(res.stderr)

    if res.returncode == 0:
        print(f"SUCCESS: {filename} PASSED ALL VALIDATION CHECKS WITH ZERO ERRORS!")
        return filename, char_count
    else:
        print(f"FAILED: Validator returned code {res.returncode}")
        sys.exit(1)

if __name__ == "__main__":
    main()
