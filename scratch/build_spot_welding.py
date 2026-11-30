#!/usr/bin/env python3
"""
scratch/build_spot_welding.py
Master Assembly Script for FB_Automotive_BIW_MultiRobot_MFDC_SpotWelding_AdaptiveUIR
- Imports all modular phase scripts from scratch/
- Assembles full IEC 61131-3 Structured Text block
- Performs rigorous syntax and parity validation via validate_iec.py
- Validates character count within [250,000, 450,000]
- Saves to data/swarm_raw/agent_<uuid>.json
- Runs JSON validation
"""

import os
import sys
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch and root to sys.path
sys.path.insert(0, os.path.abspath('.'))
sys.path.insert(0, os.path.abspath('scratch'))

import spotweld_p1_vars
import spotweld_p2_tmr
import spotweld_p3_observer
import spotweld_p4_mpc
import spotweld_p5_fsm
import spotweld_p6_alarms
import spotweld_p7_safety
import spotweld_p8_telemetry
import validate_iec

def main():
    print("=" * 80)
    print("STARTING SPOT WELDING FB SYNTHESIS & VALIDATION PIPELINE")
    print("=" * 80)

    print("Generating Phase 1: Header, VAR declarations, and Cold-Start Init...")
    p1_header_vars = spotweld_p1_vars.generate_header_and_vars()
    p1b_init = spotweld_p1_vars.generate_cold_start_init()
    print(f"  Phase 1 Header & Vars: {len(p1_header_vars):,} chars")
    print(f"  Phase 1B Model Init:   {len(p1b_init):,} chars")

    print("Generating Phase 2: Multi-channel 2oo3 TMR Voting...")
    p2_tmr = spotweld_p2_tmr.generate_phase1_tmr()
    print(f"  Phase 2 TMR Voting:    {len(p2_tmr):,} chars")

    print("Generating Phase 3: Cyber-Physical 8x8 State-Space Observer...")
    p3_observer = spotweld_p3_observer.generate_phase2_observer()
    print(f"  Phase 3 Observer:      {len(p3_observer):,} chars")

    print("Generating Phase 4: Receding-Horizon MPC (N=8)...")
    p4_mpc = spotweld_p4_mpc.generate_phase3_mpc()
    print(f"  Phase 4 MPC:           {len(p4_mpc):,} chars")

    print("Generating Phase 5: 16-Stage Deterministic PackML FSM...")
    p5_fsm = spotweld_p5_fsm.generate_phase4_packml()
    print(f"  Phase 5 PackML FSM:    {len(p5_fsm):,} chars")

    print("Generating Phase 6: ANSI/ISA-18.2 Process Alarms...")
    p6_alarms = spotweld_p6_alarms.generate_phase5_alarms()
    print(f"  Phase 6 Alarms:        {len(p6_alarms):,} chars")

    print("Generating Phase 7: ISO 13849-1 Cat 4 PL e Safety Interlocks...")
    p7_safety = spotweld_p7_safety.generate_phase6_safety()
    print(f"  Phase 7 Safety:        {len(p7_safety):,} chars")

    print("Generating Phase 8: 32-Bit Telemetry, Status/Alarm Words & SPC Cpk...")
    p8_telemetry = spotweld_p8_telemetry.generate_phase7_telemetry()
    print(f"  Phase 8 Telemetry:     {len(p8_telemetry):,} chars")

    # Assemble complete block
    sections = [
        p1_header_vars,
        p1b_init,
        p2_tmr,
        p3_observer,
        p4_mpc,
        p5_fsm,
        p6_alarms,
        p7_safety,
        p8_telemetry
    ]
    full_st_code = "\n\n".join(sections)
    total_chars = len(full_st_code)

    print("-" * 80)
    print(f"Total Assembled IEC 61131-3 Structured Text Length: {total_chars:,} characters")
    print("-" * 80)

    # Check bounds [250,000, 450,000]
    min_target = 250_000
    max_target = 450_000
    if total_chars < min_target:
        raise ValueError(f"CRITICAL ERROR: Generated character count ({total_chars:,}) < minimum ({min_target:,})")
    if total_chars > max_target:
        raise ValueError(f"CRITICAL ERROR: Generated character count ({total_chars:,}) > maximum ({max_target:,})")

    # Save to intermediate test file
    test_st_path = Path("scratch/assembled_spotweld.st")
    with open(test_st_path, "w", encoding="utf-8") as f:
        f.write(full_st_code)
    print(f"Saved intermediate ST code to {test_st_path}")

    # Validate raw ST parity
    parity_result = validate_iec.check_parity(full_st_code, min_chars=min_target, max_chars=max_target)
    print(f"Parity Audit Verdict: {parity_result['verdict']}")
    print(f"Parity Counts: {parity_result['counts']}")
    if parity_result["errors"]:
        print("PARITY ERRORS DETECTED:")
        for err in parity_result["errors"]:
            print(f"  - {err}")
        sys.exit(1)

    # Prepare complete prompt text
    user_prompt = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for commercial automotive robotic spot welding automation.

Target System:
- Domain: Automotive & Commercial Vehicles (BIW Body Assembly & Resistance Welding)
- System: Automated Automotive BIW High-Density Multi-Robot Resistance Spot Welding Station (Vehicle Underbody Floor Pan to Side Outer Assembly, 4 Cooperative 6-Axis Robots with Medium Frequency Direct Current MFDC 1,000 Hz Inverter Servo Guns) with Dynamic Adaptive UIR Dynamic Resistance Feedback Control (Dynamic Nugget Expansion R(t) curve, Expulsion Spatter Detection & Current Pinch-Off < 2 ms), Real-Time Piezo Dynamic Gun Force Load Cells (1.5 kN to 6.0 kN), Dynamic Pneumatic Tooling Clamping Banks (32 clamps with sensor verification), Automatic Dual-Head Electrode Cap Dresser / Tip Wear Compensation, and ISO 13849-1 Category 4 PL e Robot Interference Zone Hardware Safe Interlocks.
- Function Block: `FB_Automotive_BIW_MultiRobot_MFDC_SpotWelding_AdaptiveUIR`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/spotweld_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[kA]`, `[V]`, `[kN]`, `[mm]`, `[um]`, `[uOhm]`, `[deg C]`, `[bar]`, `[l/min]`, `[ms]`, `[J]`, `[%]`, etc.
   - `scratch/spotweld_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Secondary Weld Current Rogowski Coils, Secondary Electrode Tip Voltage Differential Probes, Dynamic Servo Gun Force Load Cells, Gun Arm Deflection Linear Encoders, Cooling Water Flow Turbine Meters) with discrepancy timers and bumpless degradation.
   - `scratch/spotweld_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), dynamic Joulean nugget resistance heating profile ($R(t) = R_{contact} + R_{bulk}(T) - R_{molten}$), dynamic thermal expansion electrode separation displacement ($s(t)$), expulsion spatter sudden resistance drop indicator ($dR/dt < -5.0\\ \\mu\\Omega/\\text{ms}$), and electrode cap face wear diameter growth model.
   - `scratch/spotweld_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with MFDC inverter primary phase angle / PWM duty cycle and servo gun electric actuator force clamping.
   - `scratch/spotweld_p5_fsm.py`: 16-stage deterministic PackML production state machine (Skid Infeed Conveyor Locate, Tooling Pin Lift & 32-Clamp Pneumatic Lock, Multi-Robot Interference Zone Grant, Gun Move to Spot Target, Squeeze Pre-Force Build (4.2 kN), Pre-Weld Resistance Check, MFDC Main Weld Current Pulse (11.5 kA at 1 kHz), Adaptive UIR Resistance Slope Tracking, Post-Heating Temper Pulse, Hold Dwell Phase (Nugget Solidification), Gun Open Strip Clearance, Next Weld Spot Indexing, Periodic Cap Dresser Sequence (every 150 spots), Clamping Release, Skid Outfeed Handshake, Expulsion Fault Emergency PL e Trip, etc.).
   - `scratch/spotweld_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on weld current deficit (< 9.0 kA), expulsion spatter event count, secondary circuit high resistance (> 180 uOhm), gun force error, cap cooling water overtemp (> 38 C), electrode tip life limit.
   - `scratch/spotweld_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: multi-robot interference zone hardware lockouts (< 15 ms), weld cell safety gates, light curtain muting, MFDC primary isolation contactor, manual teaching pendant enable switch interlocks.
   - `scratch/spotweld_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across weld nugget energy ($J$) and dynamic resistance profile.
3. Write an assembly script `scratch/build_spot_welding.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

    assistant_code = f"```iec-st\n{full_st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_code}
        ]
    }

    # Generate unique output filename
    agent_uuid = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_uuid}.json"
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Successfully saved synthetic dataset to {output_filename}")
    file_size_bytes = os.path.getsize(output_filename)
    print(f"File size on disk: {file_size_bytes:,} bytes")

    # Run formal validation using validate_iec.py
    print(f"Running formal validation on {output_filename}...")
    val_cmd = [sys.executable, "validate_iec.py", output_filename, "--min-chars", str(min_target)]
    val_proc = subprocess.run(val_cmd, capture_output=True, text=True)
    print("Validator Output:\n" + val_proc.stdout)
    if val_proc.stderr:
        print("Validator Stderr:\n" + val_proc.stderr)

    if val_proc.returncode != 0:
        print("VALIDATION RETURNED NON-ZERO EXIT CODE!")
        sys.exit(val_proc.returncode)

    print("=" * 80)
    print(f"SYNTHESIS & VALIDATION COMPLETE: {output_filename}")
    print(f"Character Count: {total_chars:,} (ST Code), {len(assistant_code):,} (with markdown fences)")
    approx_tokens = total_chars // 4
    print(f"Approximate Token Count: {approx_tokens:,} tokens")
    print("=" * 80)

if __name__ == "__main__":
    main()
