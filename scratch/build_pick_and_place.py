# scratch/build_pick_and_place.py
"""
Assembly and Validation Script for High-Speed SMT Pick-and-Place Machine Dataset
Function Block: FB_Electronics_SMT_HighSpeedPickAndPlace_120kCPH
Target: data/swarm_raw/agent_<uuid>.json
"""

import os
import sys
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch to sys.path
sys.path.append(os.path.abspath(os.path.dirname(__file__)))
sys.path.append(os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))

import pnp_p1_vars
import pnp_p2_tmr
import pnp_p3_observer
import pnp_p4_mpc
import pnp_p5_fsm
import pnp_p6_alarms
import pnp_p7_safety
import pnp_p8_telemetry
import validate_iec

USER_PROMPT = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial high-speed electronics and semiconductor SMT manufacturing.

Target System:
- Domain: Electronics & Semiconductor Packaging (SMT Assembly)
- System: High-Speed Multi-Head Surface Mount Technology (SMT) Component Pick-and-Place Machine (120,000 CPH, 01005 micro-passives to 0.3mm pitch fine-pitch BGA/QFN) with 4-Beam Dual-Gantry Synchronous Linear Motor Motion, Dual Coaxial On-the-Fly High-Speed Camera Vision Inspection (sub-pixel centroid (X,Y) and angular theta compensation, pin coplanarity 3D laser profiling), Real-Time Nozzle Vacuum Pressure Sensors (16 pick heads per beam), Dynamic Component Feeder Tape Pitch Advancement, and High-Speed Gantry Vibration Active Mass Damping.
- Function Block: `FB_Electronics_SMT_HighSpeedPickAndPlace_120kCPH`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/pnp_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[um]`, `[nm]`, `[m/s2]`, `[m/s]`, `[deg]`, `[rad/s]`, `[bar]`, `[mbar]`, `[kPa]`, `[ms]`, `[N]`, `[%]`, etc.
   - `scratch/pnp_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Gantry Linear Optical Scale Positions X1/X2, Head Z-Axis Voice Coil Encoders, Nozzle Vacuum Sensors, Feeder Tape Pitch Optical Detectors, Machine Base Accelerometers) with discrepancy timers and bumpless degradation.
   - `scratch/pnp_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), dual-gantry structural flexible beam jerk/vibration dynamics, component suction cup vacuum fluid dynamics (Hagen-Poiseuille nozzle leakage flow), and vision coordinate transformation kinematics ($X_{board} = X_{gantry} + R(\\theta) \\cdot X_{nozzle} + \\Delta X_{vision}$).
   - `scratch/pnp_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with gantry linear motor thrust current clamping and trajectory jerk limitation ($d^3x/dt^3 \\le 500$ m/s$^3$).
   - `scratch/pnp_p5_fsm.py`: 16-stage deterministic PackML production state machine (PCB Clamping & Conformal Rail Width Adjust, Fiducial Mark Dual-Camera Global Alignment, Feeder Bank Tape Pickup Sequence, Nozzle Vacuum Level Verification, Fly-by High-Speed Optical Inspection, Sub-Pixel Angle & Offset Correction Calculation, High-Speed Gantry Travel (5 m/s, 50 m/s2), High-Speed Z Touchdown & Pressure Controlled Placement, Air Puff Blow-Off Release, Purge/Reject Defective Component Dwell, Feeder Tape Advance Handshake, Board Outfeed Conveyor Handshake, Vision Calibration Routine, Emergency Gantry Safe Collision PL e Trip, etc.).
   - `scratch/pnp_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on nozzle vacuum drop (component drop detect), gantry following error, vision alignment mismatch (> 15 um), feeder pick miss consecutive count, base vibration spike (> 2.5 m/s2), board clamp pressure loss.
   - `scratch/pnp_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: dual-channel safety cover interlock switches (< 20 ms), gantry dual-axis safety brake drop, light curtain front/rear muting, emergency stop gantry kill with regenerative dynamic braking.
   - `scratch/pnp_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics.
3. Write an assembly script `scratch/build_pick_and_place.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

def assemble_and_build():
    print("=== Assembling Phase Modules for FB_Electronics_SMT_HighSpeedPickAndPlace_120kCPH ===")
    
    p1 = pnp_p1_vars.generate_vars()
    p2 = pnp_p2_tmr.generate_tmr()
    p3 = pnp_p3_observer.generate_observer()
    p4 = pnp_p4_mpc.generate_mpc()
    p5 = pnp_p5_fsm.generate_fsm()
    p6 = pnp_p6_alarms.generate_alarms()
    p7 = pnp_p7_safety.generate_safety()
    p8 = pnp_p8_telemetry.generate_telemetry()
    
    sections = [p1, p2, p3, p4, p5, p6, p7, p8]
    full_code = "\n\n".join(sections)
    
    st_chars = len(full_code)
    st_lines = len(full_code.splitlines())
    print(f"Generated IEC ST Code: {st_chars:,} characters across {st_lines:,} lines.")
    
    if st_chars < 250000:
        raise ValueError(f"Character count {st_chars:,} is below minimum 250,000 requirement!")
    if st_chars > 450000:
        raise ValueError(f"Character count {st_chars:,} exceeds maximum 450,000 requirement!")
        
    # Internal Parity Check
    parity_result = validate_iec.check_parity(full_code, min_chars=200000, max_chars=450000)
    print(f"Parity Verdict: {parity_result['verdict']}")
    print(f"Counts: {parity_result['counts']}")
    if parity_result['verdict'] != 'PASS':
        print(f"Errors: {parity_result['errors']}")
        raise RuntimeError("Parity check failed!")
        
    # Format assistant markdown message
    assistant_content = f"```iec-st\n{full_code}\n```"
    
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    agent_id = uuid.uuid4().hex[:8]
    os.makedirs("data/swarm_raw", exist_ok=True)
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"Successfully saved dataset to: {output_filename}")
    
    # Run validate_iec.py on the saved JSON file
    print(f"\n--- Running validate_iec.py on {output_filename} ---")
    val_cmd = [sys.executable, "validate_iec.py", output_filename, "--min-chars", "200000"]
    result = subprocess.run(val_cmd, capture_output=True, text=True)
    print(result.stdout)
    if result.stderr:
        print("STDERR:", result.stderr)
        
    if result.returncode != 0:
        raise RuntimeError(f"validate_iec.py failed with returncode {result.returncode}")
        
    print(f"Dataset Verified and Validated with 0 errors!")
    return output_filename, st_chars, st_lines, parity_result

if __name__ == "__main__":
    out_file, chars, lines, p_res = assemble_and_build()
    print(f"\nSUMMARY:\nTarget File: {out_file}\nST Characters: {chars:,}\nST Lines: {lines:,}")
