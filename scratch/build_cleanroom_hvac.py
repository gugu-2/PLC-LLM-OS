# scratch/build_cleanroom_hvac.py
"""
Assembly & Validation Script for Semiconductor Class 1 / ISO 3 Cleanroom HVAC Environmental Control
Function Block: FB_Semiconductor_Cleanroom_ISO3_FFU_HVAC_Environment
Target Character Count: STRICTLY between 250,000 and 450,000 characters
"""

import os
import sys
import json
import uuid
import subprocess

# Ensure scratch directory and project root are on sys.path
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.abspath(os.path.join(SCRIPT_DIR, ".."))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
if PROJECT_ROOT not in sys.path:
    sys.path.insert(0, PROJECT_ROOT)

from cleanroom_p1_vars import generate_vars
from cleanroom_p2_tmr import generate_tmr
from cleanroom_p3_observer import generate_observer
from cleanroom_p4_mpc import generate_mpc
from cleanroom_p5_fsm import generate_fsm
from cleanroom_p6_alarms import generate_alarms
from cleanroom_p7_safety import generate_safety
from cleanroom_p8_telemetry import generate_telemetry

def assemble_full_code():
    parts = [
        generate_vars(),
        generate_tmr(),
        generate_observer(),
        generate_mpc(),
        generate_fsm(),
        generate_alarms(),
        generate_safety(),
        generate_telemetry()
    ]
    return "\n\n".join(parts)

def main():
    print("================================================================================")
    print("Assembling FB_Semiconductor_Cleanroom_ISO3_FFU_HVAC_Environment...")
    print("================================================================================")
    code = assemble_full_code()
    char_count = len(code)
    line_count = len(code.splitlines())
    print(f"Total Assembled Character Count: {char_count:,} characters")
    print(f"Total Lines: {line_count:,} lines")

    # Target Check: strictly 250,000 to 450,000
    if char_count < 250000:
        print(f"ERROR: Character count {char_count:,} is below 250,000 threshold!")
        sys.exit(1)
    elif char_count > 450000:
        print(f"ERROR: Character count {char_count:,} exceeds 450,000 threshold!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is strictly within [250,000, 450,000]!")

    # Check parity directly using validate_iec check_parity
    from validate_iec import check_parity
    parity_result = check_parity(code, min_chars=250000, max_chars=450000)
    print("\nParity Check Result:")
    print("Verdict:", parity_result["verdict"])
    print("Counts:", parity_result["counts"])
    if parity_result["errors"]:
        print("ERRORS:")
        for e in parity_result["errors"]:
            print(" -", e)
    if parity_result["warnings"]:
        print("WARNINGS:")
        for w in parity_result["warnings"]:
            print(" -", w)

    if parity_result["verdict"] != "PASS":
        print("\nStopping before JSON generation due to validation failure.")
        sys.exit(1)

    # Save test ST block for inspection
    test_st_path = os.path.join(SCRIPT_DIR, "test_cleanroom_hvac.st")
    with open(test_st_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Saved raw ST to {test_st_path}")

    # Prepare JSON Record
    user_prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Electronics & Semiconductor Packaging (Cleanroom Environmental Control & Facilities)
- **Target System**: Semiconductor Class 1 / ISO 3 Cleanroom Precision Environmental Control System (Wafer Fab Lithography Bay) with 120 EC Fan Filter Units (FFU, dynamic plenum static pressure balancing), Ultra-Low Penetration Air (ULPA) Filter Differential Pressure Monitoring, Dual Chilled Water Coils with Ultrasonic Humidification (+/- 0.05 deg C temp stability, +/- 0.5% RH humidity stability), Room Overpressure Cascading (+15 Pa to +45 Pa cascade across airlock, gowning, and litho bay), and Dynamic Airborne Molecular Contamination (AMC) Chemical Scrubber Bypass.
- **Target Function Block**: `FB_Semiconductor_Cleanroom_ISO3_FFU_HVAC_Environment`
- **MANDATORY VOLUME**: STRICTLY between **250,000 and 450,000 characters** of compliant IEC 61131-3 Structured Text inside ```iec-st. ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: 250+ strongly typed I/O and internal state variables with bracketed SI units `[deg C]`, `[%RH]`, `[Pa]`, `[m3/h]`, `[m/s]`, `[rpm]`, `[kW]`, `[ppm]`, `[ppb]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 distinct sensor triads (Litho Bay High-Accuracy Pt100 RTDs, Chilled Mirror Dewpoint Optical Hygrometers, Differential Room Overpressure Capacitance Manometers, Supply Air Laminar Velocity Hot-Wire Anemometers, Upper Plenum Static Pressure Transducers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), psychrometric moist air thermodynamic enthalpy & moisture balance equations, room thermal capacitance heat load propagation, 120 FFU plenum airflow distribution network matrix, and AMC chemical scrubber adsorption breakthrough dynamics.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/actuator weights ($Q, R, P, S$), backward adjoint costate recursion ($\\lambda_k$), projected gradient descent (PGD) with chilled water proportional valve position, reheat thyristor power, and FFU group speed modulation.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Facility Pre-Start & Damper Align, Primary Recirculation Fan Spin-Up, HEPA/ULPA Integrity Air Purge, Dewpoint Humidification Equilibrium, Chilled Water Cooling Coils Lock, Temperature Fine Stabilization (+/- 0.05 C), Bay Cascade Pressure Build (+35 Pa to +45 Pa), Lithography Tool Ready Handshake, Continuous 24/7 Precision Cleanroom Run, AMC Breakthrough Regeneration, FFU Auto-Balancing Trim, Facility Maintenance Setback Mode, Smoke/Fire Dampers Emergency Isolation PL e Trip.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on temperature drift (> +/- 0.15 deg C), humidity out-of-tolerance, room negative pressure breach (< +10 Pa), ULPA filter clogging pressure drop, FFU motor fault, chemical scrubber high concentration.
7. **Phase 6: Safety SIF ISO 13849-1 Category 4 PL e Interlocks**: Toxic gas detection (AsH3, PH3, HF, SiH4) emergency fresh air isolation dampers, cleanroom fire sprinkler interlock, high-pressure duct rupture relief damper.
8. **Phase 7: 32-Bit Industrial Telemetry & SPC Cpk**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time online Welford Cpk statistical process control metrics across litho bay temperature and room overpressure."""

    assistant_code = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    agent_uuid = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_uuid}.json"
    os.makedirs("data/swarm_raw", exist_ok=True)

    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nSaved dataset to {output_filename}")

    # Run full validate_iec.py on the saved JSON file
    cmd = [sys.executable, "validate_iec.py", output_filename, "--min-chars", "250000", "--max-chars", "450000"]
    print(f"Running command: {' '.join(cmd)}")
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("\n--- CLI Validation Output ---")
    print(res.stdout)
    if res.stderr:
        print("STDERR:", res.stderr)

    if res.returncode == 0:
        print(f"\n*** COMPLETE SUCCESS: {output_filename} passed validation with 0 errors! ***")
        return output_filename, char_count, True
    else:
        print(f"\n*** VALIDATION FAILED with exit code {res.returncode} ***")
        return output_filename, char_count, False

if __name__ == "__main__":
    main()
