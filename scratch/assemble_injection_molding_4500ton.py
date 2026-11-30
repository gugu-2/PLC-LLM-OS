# scratch/assemble_injection_molding_4500ton.py
"""
Master Assembler & Validator for 4,500-Ton Plastic Injection Molding Machine Function Block
Block Name: FB_Plastics_InjectionMolding_4500TonMultiCavityPressureVP
"""

import os
import sys
import json
import uuid
import subprocess

# Add scratch to sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "injection_molding_4500ton")))

import part1_header_io
import part2_phase1_tmr
import part3_phase2_observer
import part4_phase3_mpc
import part5_phase4_fsm
import part6_thermal_pids
import part7_phase5_alarms
import part8_phase6_sif
import part9_phase7_telemetry

def assemble():
    print("Generating Part 1 (Header & Declarations)...")
    p1 = part1_header_io.generate_part1()
    print(f"  Part 1: {len(p1):,} characters")

    print("Generating Part 2 (Phase 1: 2oo3 TMR Voting)...")
    p2 = part2_phase1_tmr.generate_part2()
    print(f"  Part 2: {len(p2):,} characters")

    print("Generating Part 3 (Phase 2: First-Principles Observer)...")
    p3 = part3_phase2_observer.generate_part3()
    print(f"  Part 3: {len(p3):,} characters")

    print("Generating Part 4 (Phase 3: Receding MPC Optimization)...")
    p4 = part4_phase3_mpc.generate_part4()
    print(f"  Part 4: {len(p4):,} characters")

    print("Generating Part 5 (Phase 4: 16-Stage PackML FSM)...")
    p5 = part5_phase4_fsm.generate_part5()
    print(f"  Part 5: {len(p5):,} characters")

    print("Generating Part 6 (Phase 4b: Hot Runner & Barrel Thermal PIDs)...")
    p6 = part6_thermal_pids.generate_part6()
    print(f"  Part 6: {len(p6):,} characters")

    print("Generating Part 7 (Phase 5: ANSI/ISA-18.2 Process Alarms)...")
    p7 = part7_phase5_alarms.generate_part7()
    print(f"  Part 7: {len(p7):,} characters")

    print("Generating Part 8 (Phase 6: Safety SIF Cat 4 PL e Interlocks)...")
    p8 = part8_phase6_sif.generate_part8()
    print(f"  Part 8: {len(p8):,} characters")

    print("Generating Part 9 (Phase 7: Telemetry & Status Registers)...")
    p9 = part9_phase7_telemetry.generate_part9()
    print(f"  Part 9: {len(p9):,} characters")

    # Combine all parts
    all_parts = [p1, p2, p3, p4, p5, p6, p7, p8, p9]
    full_st_code = "\n".join(all_parts)
    total_chars = len(full_st_code)
    total_lines = full_st_code.count("\n") + 1

    print("=" * 80)
    print(f"FULL FUNCTION BLOCK ASSEMBLED:")
    print(f"  Total Character Count: {total_chars:,} characters")
    print(f"  Total Line Count:      {total_lines:,} lines")
    print("=" * 80)

    # Format user prompt
    user_prompt = """# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Plastics & Polymer Processing (Automotive Structural Component Molding)
- **Target System**: 4,500-Ton (45 MN) Toggle-Hydraulic Multi-Cavity Plastic Injection Molding Machine (Automotive Front Bumpers & Instrument Panels) with Dynamic Piezoelectric Cavity Pressure Sensor Velocity-to-Pressure (V/P) Switchover (< 1.5 ms), Closed-Loop Melt Compressibility & Dynamic Viscosity Index Observer, 72-Zone Hot Runner PID Balancing, and Electro-Hydraulic Mold Clamping High-Speed Tonnage Lock
- **Target Function Block**: `FB_Plastics_InjectionMolding_4500TonMultiCavityPressureVP`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[bar]`, `[kN]`, `[mm]`, `[mm/s]`, `[deg C]`, `[cm3/s]`, `[A]`, `[kW]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 sensor triads (Hydraulic Injection Cylinder Pressure Transducers, In-Mold Multi-Cavity Piezo Pressure Sensors, Screw Linear Optical Displacement Encoders, Mold Clamp Hydraulic Tonnage Transducers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Cross-WLF non-Newtonian shear-thinning polymer melt rheology ($\eta(\dot{\gamma}, T, P)$), Spencer-Gilmore equation of state for polymer compressibility in runner manifold, and dynamic toggle mechanism kinematic force amplification curve ($F_{clamp} = F_{cyl} \cdot \mu_{toggle}(\theta)$).
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical hydraulic proportional injection valve flow clamping and screw acceleration slew rate limiting ($d^2z/dt^2 \le 12.0$ m/s2).
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Mold Rapid Close & Low-Pressure Mold Protection (LPMP < 8 bar), High-Tonnage Lockup (45 MN), Injection Carriage Docking, High-Velocity Injection Fill Phase (180 mm/s), Real-Time Cavity Pressure Peak Detection V/P Switchover, Multi-Stage Packing/Holding Pressure Ramp, Extruder Plasticizing Screw Rotation & Backpressure Dosing, Melt Decompression Suckback, Mold Cooling Dwell Timer, Mold High-Speed Proportional Deceleration Opening, Multi-Pin Hydraulic Ejector Forward Stroke, Robot Part Demolding Gripper Handshake, Core Pull Slide Sequencing, Die Thermal Conditioning Dwell, Purge Cycle Mode, and Category 4 Mold Obstruction Abort.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on cavity pressure overshoot (> 1,200 bar), cushion position out-of-tolerance (sink mark vs. flash hazard), barrel heater zone thermal runaway, toggle lubrication oil pressure loss, and mold clamp lock failure.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel front/rear safety door monitored interlocks, hydraulic safety drop bar valve monitoring, and screw drive rotational interlock.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`."""

    assistant_content = f"```iec-st\n{full_st_code}\n```"

    record = {
        "instruction": "Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Plastics & Polymer Processing: 4,500-Ton (45 MN) Toggle-Hydraulic Multi-Cavity Plastic Injection Molding Machine with Dynamic Piezoelectric Cavity Pressure Sensor Velocity-to-Pressure (V/P) Switchover (< 1.5 ms), Closed-Loop Melt Compressibility & Dynamic Viscosity Index Observer, 72-Zone Hot Runner PID Balancing, and Electro-Hydraulic Mold Clamping High-Speed Tonnage Lock.",
        "input": "",
        "output": assistant_content,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_uuid = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_uuid}.json"

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset JSON to {filename}")

    # Validate with validate_iec.py
    print(f"\nRunning validate_iec.py on {filename}...")
    cmd = [sys.executable, "validate_iec.py", filename]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("--- Validation STDOUT ---")
    print(res.stdout)
    if res.stderr:
        print("--- Validation STDERR ---")
        print(res.stderr)

    if res.returncode == 0:
        print(f"SUCCESS: {filename} PASSED ALL PARITY & SYNTAX CHECKS!")
        return filename, total_chars, True
    else:
        print(f"FAILED: Returncode {res.returncode}")
        return filename, total_chars, False

if __name__ == "__main__":
    assemble()
