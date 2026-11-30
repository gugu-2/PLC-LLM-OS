#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
scratch/build_continuous_caster.py
Assembles all modules of FB_Metallurgy_ContinuousCaster_4StrandHydraulicOscillatorEMS,
verifies exact parity, validates with validate_iec.py, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess
from pathlib import Path

# Add scratch/ccm to sys.path
sys.path.insert(0, str(Path(__file__).parent / "ccm"))

from ccm_p1_vars import generate_header_and_vars
from ccm_p1b_init import generate_cold_start_init
from ccm_p2_tmr import generate_phase1_tmr
from ccm_p3_observer import generate_phase2_observer
from ccm_p4_mpc import generate_phase3_mpc
from ccm_p5_fsm import generate_phase4_packml
from ccm_p6_alarms import generate_phase5_alarms
from ccm_p7_safety import generate_phase6_safety
from ccm_p8_telemetry import generate_phase7_telemetry

PROMPT_TEXT = """You are the Principal Automation Fellow & Cyber-Physical Systems Chair generating an ULTRA-DENSE, MASSIVE, MATHEMATICALLY COMPLETE synthetic dataset for heavy metallurgical continuous casting.

Target System:
- Domain: Mechanical Engineering & Heavy Metallurgy (Steelmaking Continuous Casting)
- System: 4-Strand Curved Mold Continuous Billet/Bloom Casting Machine (CCM) with High-Frequency Hydraulic Mold Oscillator Non-Sinusoidal Waveform Tracking (0..400 cpm, +/- 4 mm stroke, negative strip time optimization), Real-Time Mold Copper Plate Heat Flux Thermocouple Array (Breakout Early Warning System BOEW with 64 thermocouples per strand), Dynamic In-Mold Electromagnetic Stirring (M-EMS & F-EMS, 0..1,000 A at 2..8 Hz), Multi-Zone Secondary Air-Mist Cooling Dynamic Water Distribution (10 zones per strand), and Continuous Strand Dummy Bar Auto-Disconnect.
- Function Block: `FB_Metallurgy_ContinuousCaster_4StrandHydraulicOscillatorEMS`
- Output File: `data/swarm_raw/agent_<your_uuid>.json`
- Target Character Count: STRICTLY between 250,000 and 450,000 characters of IEC 61131-3 Structured Text inside ```iec-st.

MANDATORY RULES:
1. ZERO truncation comments, zero placeholders, zero summaries. Every variable, matrix, state transition, and timer must be fully written out.
2. To reach 250k-450k characters without truncation or token exhaustion, write modular Python phase generators in `scratch/`:
   - `scratch/ccm_p1_vars.py`: Header and VAR declarations with 250+ strongly typed I/O and internal state variables with bracketed SI units `[mm]`, `[m/min]`, `[cpm]`, `[deg C]`, `[kW/m2]`, `[A]`, `[Hz]`, `[bar]`, `[l/min]`, `[ms]`, `[%]`, etc.
   - `scratch/ccm_p2_tmr.py`: Multi-channel 2oo3 TMR voting logic for 5 sensor triads (Mold Meniscus Level Radioactive/Eddy-Current Sensors, Mold Oscillator LVDT Hydraulic Cylinder Encoders, Mold Copper Plate Water Cooling Delta-T RTDs, Strand Withdrawal Pinch Roll Tacho Encoders, Tundish Weight Load Cells) with discrepancy timers and bumpless degradation.
   - `scratch/ccm_p3_observer.py`: First-principles Cyber-Physical Observer with 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), mold heat flux copper thermocouple cross-correlation sticker breakout detection algorithm (propagation velocity tracking of inverse temperature waves), strand shell solidification growth profile ($s(t) = k \sqrt{t}$), dynamic non-sinusoidal mold oscillator velocity ratio ($\alpha = t_{push} / t_{cycle}$), and secondary cooling metallurgical water model.
   - `scratch/ccm_p4_mpc.py`: Receding-horizon MPC with horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with hydraulic servo valve flow and secondary air-mist water spray valves clamping.
   - `scratch/ccm_p5_fsm.py`: 16-stage deterministic PackML production state machine (Dummy Bar Insertion & Sealing, Tundish Pre-Heat & Nozzle Align, Ladle Shroud Open & Liquid Steel Pour, Mold Meniscus Level Auto-Catch, Hydraulic Oscillator High-Frequency Sync, M-EMS Electromagnetic Stirring Start, Strand Withdrawal Roll Drive Engage, Secondary Spray Cooling Dynamic Tracking, Steady-State Continuous Casting (2.5 m/min), Fly-Cut Torch Length Measurement, Dummy Bar Auto-Disconnect, Sequence Ladle Turnaround Dwell, Tail-Out Slow Extraction, Breakout Alarm Safe Quick Dump PL e Trip, etc.).
   - `scratch/ccm_p6_alarms.py`: ANSI/ISA-18.2 multi-tiered process alarms (HH, H, L, LL) with deadband hysteresis on BOEW mold sticker breakout warning, mold level surge (> +/- 3 mm), oscillator stroke following error, secondary cooling nozzle clogged detect, tundish low level, pinch roll motor slip.
   - `scratch/ccm_p7_safety.py`: ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 safety interlocks: breakout early warning high-speed tundish slide gate emergency cutoff (< 0.8 s), secondary cooling steam explosion containment, hydraulic accumulator isolation lock, torch cut enclosure interlocks.
   - `scratch/ccm_p8_telemetry.py`: 32-bit packed industrial telemetry status words (dwStatusWord1..4), alarm words (dwAlarmWord1..8), and real-time Cpk statistical process control metrics across meniscus level stability and mold oscillation negative strip time.
3. Write an assembly script `scratch/build_continuous_caster.py` that executes the phases, validates the assembled code with `python validate_iec.py <output_file> --min-chars 200000`, verifies character count >= 250,000, and saves to `data/swarm_raw/agent_<uuid>.json`.
4. Ensure 100% exact parity: every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;, FUNCTION_BLOCK FB_... matches END_FUNCTION_BLOCK.
5. Once saved and validated with PASS, report completion with exact character and token count."""

def assemble_full_function_block():
    parts = [
        generate_header_and_vars(),
        generate_cold_start_init(),
        generate_phase1_tmr(),
        generate_phase2_observer(),
        generate_phase3_mpc(),
        generate_phase4_packml(),
        generate_phase5_alarms(),
        generate_phase6_safety(),
        generate_phase7_telemetry()
    ]
    return "\n\n".join(parts)

def main():
    code = assemble_full_function_block()
    char_count = len(code)
    line_count = len(code.splitlines())
    
    print("=" * 65)
    print("ASSEMBLED FUNCTION BLOCK STATISTICS:")
    print(f"Character Count : {char_count:,} characters")
    print(f"Line Count      : {line_count:,} lines")
    print("=" * 65)

    # Check boundaries (250,000 to 450,000 characters)
    if char_count < 250_000:
        print(f"ERROR: Character count {char_count:,} is below mandatory 250,000 minimum!")
        sys.exit(1)
    elif char_count > 450_000:
        print(f"ERROR: Character count {char_count:,} exceeds mandatory 450,000 maximum!")
        sys.exit(1)
    else:
        print(f"SUCCESS: Character count {char_count:,} is strictly within target range [250,000, 450,000].")

    # Save temporary raw ST file for validation
    temp_st_path = Path("scratch/test_continuous_caster.st")
    with open(temp_st_path, "w", encoding="utf-8") as f:
        f.write(code)

    print(f"\nRunning validate_iec.py on {temp_st_path}...")
    result = subprocess.run([sys.executable, "validate_iec.py", str(temp_st_path), "--min-chars", "200000"], capture_output=True, text=True)
    print("Validator stdout:\n", result.stdout)
    if result.stderr:
        print("Validator stderr:\n", result.stderr)

    if result.returncode != 0:
        print("ERROR: Parity validation failed on raw ST file!")
        sys.exit(result.returncode)

    print("SUCCESS: Parity and syntax checks passed with 0 errors!")

    # Format JSON dataset record
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    # Ensure target directory exists
    os.makedirs(os.path.dirname(output_filename), exist_ok=True)
    
    formatted_code = f"```iec-st\n{code}\n```"
    dataset_record = {
        "messages": [
            {"role": "user", "content": PROMPT_TEXT},
            {"role": "assistant", "content": formatted_code}
        ]
    }
    
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(dataset_record, f, ensure_ascii=False, indent=2)

    print(f"\nSUCCESS: Dataset successfully saved to {output_filename}")
    
    # Validate final JSON dataset with validate_iec.py
    print(f"\nValidating final JSON dataset {output_filename}...")
    json_val_result = subprocess.run([sys.executable, "validate_iec.py", output_filename, "--min-chars", "200000"], capture_output=True, text=True)
    print("JSON Validator stdout:\n", json_val_result.stdout)
    if json_val_result.stderr:
        print("JSON Validator stderr:\n", json_val_result.stderr)
        
    if json_val_result.returncode != 0:
        print("ERROR: Parity validation failed on JSON dataset file!")
        sys.exit(json_val_result.returncode)

    print(f"ALL AUDITS PASSED: 0 errors! agent_{agent_id}.json is fully certified!")
    
    # Approximate token count (roughly 4 chars per token)
    approx_tokens = char_count // 4
    print(f"Character Count: {char_count:,}")
    print(f"Approx Token Count: {approx_tokens:,}")
    print(f"Agent ID: agent_{agent_id}")

if __name__ == "__main__":
    main()
