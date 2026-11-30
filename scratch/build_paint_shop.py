# scratch/build_paint_shop.py
# Master Assembly & Validation Script for FB_Automotive_PaintShop_RotaryBellAtomizer
# Lumina PLC-LLM Synthetic Data Generation Swarm

import os
import sys
import uuid
import json
import subprocess
from pathlib import Path

# Ensure workspace root and scratch are in Python path
workspace_root = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(workspace_root))
sys.path.insert(0, str(workspace_root / "scratch"))

# Import all 8 phase generators
import paint_p1_vars as p1
import paint_p2_tmr as p2
import paint_p3_observer as p3
import paint_p4_mpc as p4
import paint_p5_fsm as p5
import paint_p6_alarms as p6
import paint_p7_safety as p7
import paint_p8_telemetry as p8

def build_dataset():
    print("=== Assembling Phase Modules ===")
    part1 = p1.generate_p1_vars()
    print(f"P1 Vars: {len(part1):,} chars")
    
    part2 = p2.generate_p2_tmr()
    print(f"P2 TMR: {len(part2):,} chars")
    
    part3 = p3.generate_p3_observer()
    print(f"P3 Observer: {len(part3):,} chars")
    
    part4 = p4.generate_p4_mpc()
    print(f"P4 MPC: {len(part4):,} chars")
    
    part5 = p5.generate_p5_fsm()
    print(f"P5 FSM: {len(part5):,} chars")
    
    part6 = p6.generate_p6_alarms()
    print(f"P6 Alarms: {len(part6):,} chars")
    
    part7 = p7.generate_p7_safety()
    print(f"P7 Safety: {len(part7):,} chars")
    
    part8 = p8.generate_p8_telemetry()
    print(f"P8 Telemetry: {len(part8):,} chars")
    
    full_st_code = "\n".join([part1, part2, part3, part4, part5, part6, part7, part8])
    total_chars = len(full_st_code)
    print(f"\nTotal Assembled IEC 61131-3 ST Characters: {total_chars:,}")
    
    if total_chars < 250000:
        raise ValueError(f"Total character count {total_chars:,} is below 250,000 threshold!")
    if total_chars > 450000:
        raise ValueError(f"Total character count {total_chars:,} exceeds 450,000 limit!")
        
    print("Character count verification PASSED: STRICTLY inside [250,000, 450,000]!")
    
    # Verify bounds
    lines = [l.strip() for l in full_st_code.splitlines() if l.strip()]
    if not lines[0].startswith("FUNCTION_BLOCK FB_Automotive_PaintShop_RotaryBellAtomizer"):
        raise ValueError(f"Invalid first line: {lines[0]}")
    if lines[-1] != "END_FUNCTION_BLOCK":
        raise ValueError(f"Invalid last line: {lines[-1]}")
    print("Function block boundary verification PASSED!")
    
    # Save standalone .st file for inspection
    st_filepath = Path("scratch/FB_Automotive_PaintShop_RotaryBellAtomizer.st")
    with open(st_filepath, "w", encoding="utf-8") as f:
        f.write(full_st_code)
    print(f"Saved standalone ST to {st_filepath}")
    
    # Create prompt
    prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (Robotic Paint Shop Automation)
- **Target System**: Automotive Robotic Paint Booth High-Speed Rotary Bell Electrostatic Atomizer (70,000 rpm magnetic-bearing air turbine, -90 kV DC high-voltage electrostatic cascade, 2K clearcoat / basecoat dynamic micro-gear metering pump injection, dual-ring shaping air aerodynamic spray fan control, automatic fast color changer (24 colors, < 15 s change time), bell cup solvent purge wash station, and ATEX Zone 1 / Class I Div 1 intrinsically safe purge interlocks).
- **Target Function Block**: `FB_Automotive_PaintShop_RotaryBellAtomizer`
- **Target Character Count**: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

## MANDATORY ARCHITECTURAL PHASES
1. **Header & Typed I/O Declarations**: Comprehensive VAR_INPUT, VAR_OUTPUT, and VAR blocks with >250 strongly typed variables and bracketed SI physical units [rpm], [kV], [uA], [ml/min], [bar], [Nl/min], [deg C], [mm], [ms], [cP], [m/s].
2. **Phase 1: Multi-Channel 2oo3 TMR Sensor Voting**: 5 sensor triads (Turbine Optical Speed, High-Voltage Cascade Current, Paint Coriolis Flow, Dual Shaping Air Pressure SA1/SA2, Booth Downdraft Velocity) with pairwise discrepancy timers, median voting, and bumpless 1oo2 degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer & Spray Physics**: Discrete 8x8 state-space propagation (x_{k+1} = A*x_k + B*u_k), Kalman innovation filtering, Hinshelwood-Lefebvre Sauter Mean Diameter (D32) atomization model, Pauthenier electrostatic droplet charging (Coulomb charge-to-mass ratio), aerodynamic shaping air fan width modeling, and transfer efficiency calculation.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon N=8 unrolled forward trajectories, quadratic tracking cost (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD), and actuator slew rate / saturation clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: ATEX enclosure purge hold (5 volume exchanges), standby low-idle rotation, 24-color valve selection and line pre-fill, turbine spinup (65,000 rpm), shaping air lock, high-voltage soft-ramp (-90 kV), skid tracking sync, continuous closed-loop spray deposition, fluid cutoff anti-drool suck-back, fast crowbar discharge (<150 ms), bell cup solvent wash, rapid color flush (<15 s), and emergency safe stop.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: 20 monitored cyber-physical tags with High-High (HH), High (H), Low (L), Low-Low (LL), deadband hysteresis, persistence debounce timers, operator acknowledgment, and priority escalation.
7. **Phase 6: ISO 13849-1 Cat 4 / PL e & SIL 3 Safety Interlocks**: Dual-channel cross-monitoring, 50 ms discrepancy timers, high-voltage crowbar ground dump relay feedback, booth triple UV/IR optical flame detection with CO2 suppression, ATEX purge loss trip, and supervised manual rising-edge reset.
8. **Phase 7: 32-Bit Telemetry, Diagnostics & SPC**: Bit-packed status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time rolling mean, standard deviation, and Cp / Cpk process capability indices.

Zero placeholders, zero truncation comments, 100% IEC 61131-3 syntactic parity."""

    assistant_response = f"```iec-st\n{full_st_code}\n```"
    
    agent_id = uuid.uuid4().hex[:8]
    json_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    dataset_record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_response}
        ]
    }
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(json_filename, "w", encoding="utf-8") as f:
        json.dump(dataset_record, f, ensure_ascii=False, indent=2)
    print(f"\nSuccessfully written dataset to {json_filename}")
    
    # Run validation
    print("\n=== Running validate_iec.py on generated JSON ===")
    cmd = [sys.executable, "validate_iec.py", json_filename, "--min-chars", "250000"]
    result = subprocess.run(cmd, capture_output=True, text=True)
    print(result.stdout)
    if result.stderr:
        print("STDERR:", result.stderr)
    if result.returncode != 0:
        raise RuntimeError(f"Validation failed with code {result.returncode}")
        
    print(f"AGENT {agent_id} EVOLUTION COMPLETE!")
    print(f"Target: Automotive Robotic Paint Booth Rotary Bell Atomizer")
    print(f"File: {json_filename}")
    print(f"Exact Character Count: {total_chars:,}")
    estimated_tokens = int(total_chars / 3.6)
    print(f"Estimated Token Count: ~{estimated_tokens:,}")
    return json_filename, total_chars, estimated_tokens

if __name__ == "__main__":
    build_dataset()
