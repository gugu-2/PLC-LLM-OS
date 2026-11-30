# scratch/build_spi_inspection.py
"""
Assembly, Validation, and Storage script for:
FB_Electronics_SMT_3D_SPI_MoirePhaseShift_PrinterFeedback
"""

import os
import sys
import json
import uuid
import subprocess

from spi_p1_vars import generate_vars
from spi_p2_tmr import generate_tmr
from spi_p3_observer import generate_observer
from spi_p4_mpc import generate_mpc
from spi_p5_fsm import generate_fsm
from spi_p6_alarms import generate_alarms
from spi_p7_safety import generate_safety
from spi_p8_telemetry import generate_telemetry

def assemble_code():
    parts = []
    print("Generating Phase 1: Header and VAR Declarations...")
    parts.append(generate_vars())
    
    print("Generating Phase 2: 2oo3 TMR Voting Logic...")
    parts.append(generate_tmr())
    
    print("Generating Phase 3: Cyber-Physical Observer & Optical Metrology...")
    parts.append(generate_observer())
    
    print("Generating Phase 4: Receding-Horizon MPC Optimization...")
    parts.append(generate_mpc())
    
    print("Generating Phase 5: 16-Stage PackML State Machine...")
    parts.append(generate_fsm())
    
    print("Generating Phase 6: ANSI/ISA-18.2 Process Alarms...")
    parts.append(generate_alarms())
    
    print("Generating Phase 7: SIS ISO 13849-1 Category 4 PL e Interlocks...")
    parts.append(generate_safety())
    
    print("Generating Phase 8: 32-Bit Telemetry, SPC Cpk Engine & Block End...")
    parts.append(generate_telemetry())
    
    full_code = "\n".join(parts)
    return full_code

def main():
    code = assemble_code()
    char_count = len(code)
    line_count = len(code.splitlines())
    
    print("=" * 70)
    print("ASSEMBLED IEC 61131-3 STRUCTURED TEXT METRICS:")
    print(f"Total Character Count: {char_count:,} characters")
    print(f"Total Line Count:      {line_count:,} lines")
    print("=" * 70)
    
    if char_count < 250000:
        print(f"ERROR: Character count {char_count:,} is below required minimum threshold (250,000)!")
        sys.exit(1)
    elif char_count > 450000:
        print(f"ERROR: Character count {char_count:,} exceeds maximum threshold (450,000)!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is STRICTLY within target window [250,000, 450,000].")

    # Save to a temporary ST file to test with validate_iec.py directly
    temp_st_path = "scratch/test_spi_inspection.st"
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)
    print(f"Written temporary ST file to {temp_st_path}")

    # Validate ST directly with validate_iec.py
    val_cmd = ["python", "validate_iec.py", temp_st_path, "--min-chars", "250000"]
    res = subprocess.run(val_cmd, capture_output=True, text=True)
    print("Validation Output for Raw ST:")
    print(res.stdout)
    if res.stderr:
        print("Validation Stderr:", res.stderr)
    if res.returncode != 0:
        print(f"ERROR: Validation failed with return code {res.returncode}")
        sys.exit(1)

    # Prepare JSON dataset
    user_prompt = """# MISSION: GENERATE ULTRA-DENSE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SYSTEM SPECIFICATION
- Domain: Electronics & Semiconductor Packaging (SMT Quality Control & 3D Optical Metrology)
- System: High-Speed Automated 3D Dual-Projector Moire Fringe Phase-Shifting Solder Paste Inspection (SPI) Machine (200 cm2/s inspection rate, 0.1 um height resolution, 01005 & micro-BGA solder pads) with Dual High-Resolution Telecentric Cameras, 4-Bucket Sinusoidal Phase-Shifted Fringe Projection Engine, Dynamic PCB Real-Time Laser Warpage Z-Map Surface Compensation (+/- 5.0 mm warpage), Solder Deposit Volume/Area/Coplanarity/Bridging Feature Extraction Engine, and Closed-Loop Real-Time Upstream Stencil Printer Alignment Offset & Squeegee Pressure Feedback ($X, Y, \theta$ offsets).
- Function Block: `FB_Electronics_SMT_3D_SPI_MoirePhaseShift_PrinterFeedback`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY ARCHITECTURAL REQUIREMENTS:
1. Complete VAR Declarations: 250+ strongly typed I/O and internal state variables with bracketed SI units [um], [nm], [um3], [mm], [m/s], [ms], [bar], [deg], [rad], [%], etc.
2. Phase 1: Multi-Channel 2oo3 TMR Voting Logic across 7 sensor triads with discrepancy timers and bumpless degradation.
3. Phase 2: First-Principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]), 4-bucket Moire fringe optical phase-to-height unwrapping equation, dual-frequency phase unwrapping, shadow/specular reflection dual-projector merging, dynamic thin-plate spline (TPS) PCB warpage surface interpolation, and upstream stencil printer paste roll rheology transfer function.
4. Phase 3: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion, projected gradient descent (PGD) with gantry linear motor velocity profile and projector strobe duty cycle clamping.
5. Phase 4: 16-stage deterministic PackML production state machine with complete sequences.
6. Phase 5: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis.
7. Phase 6: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks.
8. Phase 7: 32-bit packed industrial telemetry status words, alarm words, and real-time Cpk statistical process control metrics.
9. 100% exact parity on all control structures: IF/END_IF, CASE/END_CASE, FOR/END_FOR."""

    assistant_content = f"```iec-st\n{code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"

    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved JSON dataset to: {output_filename}")
    
    # Run validation on the generated JSON file
    json_val_cmd = ["python", "validate_iec.py", output_filename, "--min-chars", "250000"]
    json_res = subprocess.run(json_val_cmd, capture_output=True, text=True)
    print("=" * 70)
    print("VALIDATION OF JSON DATASET FILE:")
    print(json_res.stdout)
    if json_res.stderr:
        print("Validation Stderr:", json_res.stderr)
    print(f"Validation Exit Code: {json_res.returncode}")
    print("=" * 70)

    if json_res.returncode == 0:
        print(f"FINAL VERDICT: ALL AUDITS PASSED WITH ZERO ERRORS!")
        print(f"Output File: {output_filename}")
        print(f"Character Count: {char_count:,}")
    else:
        print(f"FINAL VERDICT: AUDIT FAILED!")
        sys.exit(1)

if __name__ == "__main__":
    main()
