# scratch/thermoforming_multistation/gen_assemble.py
"""
Master Assembler & Validator for High-Speed Multi-Station Inline Thermoforming Machine Function Block
Block Name: FB_Plastics_Thermoforming_MultiStation_InlineTrim_ServoPlug
Domain: Plastics & Polymer Processing
"""

import os
import sys
import json
import uuid
import re
import subprocess

# Ensure local modules are importable
current_dir = os.path.dirname(os.path.abspath(__file__))
if current_dir not in sys.path:
    sys.path.insert(0, current_dir)

import gen_p0_declarations
import gen_p1_tmr
import gen_p2_statespace
import gen_p3_mpc
import gen_p4_fsm
import gen_p5_thermal_pids
import gen_p6_alarms
import gen_p7_safety
import gen_p8_telemetry

def main():
    print("================================================================================")
    print("LUMINA SYNTHETIC DATA ARCHITECT — IEC 61131-3 DATASET SYNTHESIS")
    print("Domain: Plastics & Polymer Processing (High-Speed Rotary / Multi-Station Inline Thermoforming)")
    print("Block:  FB_Plastics_Thermoforming_MultiStation_InlineTrim_ServoPlug")
    print("================================================================================")

    print("Generating Part 0 (Header & Declarations)...")
    p0 = gen_p0_declarations.generate_part0()
    print(f"  Part 0: {len(p0):,} characters")

    print("Generating Part 1 (Phase 1: 2oo3 TMR Voting)...")
    p1 = gen_p1_tmr.generate_part1()
    print(f"  Part 1: {len(p1):,} characters")

    print("Generating Part 2 (Phase 2: First-Principles State-Space Observer)...")
    p2 = gen_p2_statespace.generate_part2()
    print(f"  Part 2: {len(p2):,} characters")

    print("Generating Part 3 (Phase 3: Receding MPC Optimization)...")
    p3 = gen_p3_mpc.generate_part3()
    print(f"  Part 3: {len(p3):,} characters")

    print("Generating Part 4 (Phase 4: 16-Stage PackML FSM)...")
    p4 = gen_p4_fsm.generate_part4()
    print(f"  Part 4: {len(p4):,} characters")

    print("Generating Part 5 (Phase 5: 32 Zone Ceramic IR PIDs)...")
    p5 = gen_p5_thermal_pids.generate_part5()
    print(f"  Part 5: {len(p5):,} characters")

    print("Generating Part 6 (Phase 6: ANSI/ISA-18.2 Process Alarms)...")
    p6 = gen_p6_alarms.generate_part6()
    print(f"  Part 6: {len(p6):,} characters")

    print("Generating Part 7 (Phase 7: Safety SIF Cat 4 PL e Interlocks)...")
    p7 = gen_p7_safety.generate_part7()
    print(f"  Part 7: {len(p7):,} characters")

    print("Generating Part 8 (Phase 8: Telemetry & OEE Diagnostics)...")
    p8 = gen_p8_telemetry.generate_part8()
    print(f"  Part 8: {len(p8):,} characters")

    all_parts = [p0, p1, p2, p3, p4, p5, p6, p7, p8]
    full_st_code = "\n".join(all_parts)
    total_chars = len(full_st_code)
    total_lines = full_st_code.count("\n") + 1

    print("=" * 80)
    print(f"TOTAL ASSEMBLED FUNCTION BLOCK:")
    print(f"  Total Character Count: {total_chars:,} characters")
    print(f"  Total Line Count:      {total_lines:,} lines")
    print("=" * 80)

    # Parity Pre-Check
    clean_code = re.sub(r'\(\*[\s\S]*?\*\)', ' ', full_st_code)
    clean_code = re.sub(r'\'[^\']*\'', "''", clean_code)

    ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.IGNORECASE))
    end_ifs = len(re.findall(r'\bEND_IF\b', clean_code, re.IGNORECASE))
    cases = len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.IGNORECASE))
    end_cases = len(re.findall(r'\bEND_CASE\b', clean_code, re.IGNORECASE))
    fors = len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.IGNORECASE))
    end_fors = len(re.findall(r'\bEND_FOR\b', clean_code, re.IGNORECASE))
    fbs = len(re.findall(r'\b(?<!END_)FUNCTION_BLOCK\b', clean_code, re.IGNORECASE))
    end_fbs = len(re.findall(r'\bEND_FUNCTION_BLOCK\b', clean_code, re.IGNORECASE))
    comments_open = full_st_code.count("(*")
    comments_close = full_st_code.count("*)")

    print(f"PARITY AUDIT:")
    print(f"  IF: {ifs} | END_IF: {end_ifs} -> {'MATCH' if ifs == end_ifs else 'MISMATCH'}")
    print(f"  CASE: {cases} | END_CASE: {end_cases} -> {'MATCH' if cases == end_cases else 'MISMATCH'}")
    print(f"  FOR: {fors} | END_FOR: {end_fors} -> {'MATCH' if fors == end_fors else 'MISMATCH'}")
    print(f"  FB: {fbs} | END_FB: {end_fbs} -> {'MATCH' if fbs == end_fbs else 'MISMATCH'}")
    print(f"  COMMENTS: (* ({comments_open}) vs *) ({comments_close}) -> {'MATCH' if comments_open == comments_close else 'MISMATCH'}")

    if ifs != end_ifs or cases != end_cases or fors != end_fors or fbs != end_fbs or comments_open != comments_close:
        print("ERROR: Structural parity check failed! Please review.")
        sys.exit(1)

    if total_chars < 350000 or total_chars > 480000:
        print(f"ERROR: Character count {total_chars:,} outside strict window [350,000, 480,000]!")
        sys.exit(1)

    user_prompt = """# MISSION: GENERATE ULTRA-MASSIVE 350,000 - 480,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Plastics & Polymer Processing (High-Speed Rotary / Multi-Station Inline Thermoforming Machine)
- **Target Asset**: High-Speed Multi-Station Continuous Inline Thermoforming Packaging Machine (16-Zone Top/Bottom Ceramic IR Heating Bank with Closed-Loop Infrared Sheet Pyrometer Temperature Profile Control, Servo-Electric Dynamic Toggle Mold Clamping Press with 800 kN Clamping Force, Multi-Axis Independent Servo Plug-Assist Deep-Draw Motion Profiling, High-Speed Vacuum & Pressure Forming Air Sequence with Proportional Cavity Pressure Regulation, In-Mold / Post-Mold Servo Punch Trim Station, and Cat 4 PL e Interlocks).
- **Target Function Block**: `FB_Plastics_Thermoforming_MultiStation_InlineTrim_ServoPlug`
- **MANDATORY VOLUME**: Strictly between **350,000 and 480,000 characters** of production-grade IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[bar]`, `[kN]`, `[mm]`, `[mm/s]`, `[deg C]`, `[L/min]`, `[N]`, `[N*m]`, `[kW]`, `[ms]`, `[s]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 6 sensor triads (Top Sheet Pyrometer, Mold Clamping Force, Cavity Dynamic Air Pressure, Servo Plug Linear Encoder, Sheet Sag Laser Triangulation, Pin Chain Index Registration) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space model ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), 8x4 Kalman innovation gain ($L$), coupled Stefan-Boltzmann radiant heat transfer & Fourier transient conduction through sheet thickness, Mooney-Rivlin & Ogden non-linear hyperelastic polymer biaxial stretching, and 5-point double toggle kinematic force amplification curve.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Unrolled Horizon $N = 8$ forward state prediction, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical actuator bounds and rate-of-change slew rate limiting.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Stopped/Abort, Heater Pre-Warm Bakeout, Thermal Stabilization, Sheet Feed Entry Jog, Radiant Thermal Soaking with Dynamic Anti-Sag Cushion, Pin Chain High-Speed Index Stroke, Mold Platen Rapid Close & LPMP, Mold Toggle 800 kN Tonnage Lockup, Pre-Blow Billow Air Doming, Servo Plug-Assist Deep Draw, High-Pressure Vacuum & Air Forming Blast, In-Mold Contact Chill Cooling Dwell, Mold Rapid Vent & Platen Open, Index to Trim Station, Servo Punch Shear Cut & Skeletal Chopping, Robotic Pick-and-Place Stacker Collation & Discharge.
6. **Phase 5: 32 Independent Ceramic IR Zone Closed-Loop PID Controllers**: 16 Top zones and 16 Bottom zones with digital PID, anti-windup clamping, filtered derivative, feedforward line speed compensation, and time-proportioned SSR PWM modulation.
7. **Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis and debounce timers across 16 critical process parameters.
8. **Phase 7: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: SIF-01 to SIF-08 dual-channel monitored safety doors, drop bars, dump valves, STO drive handshakes with 50 ms discrepancy timers.
9. **Phase 8: 32-Bit Bit-Packed Industrial Telemetry & OEE Diagnostics**: `dwStatusWord1..8`, `dwAlarmWord1..12`, cycle metrics, scrap rate, and power metering."""

    assistant_content = f"```iec-st\n{full_st_code}\n```"

    record = {
        "instruction": "Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Plastics & Polymer Processing: High-Speed Multi-Station Continuous Inline Thermoforming Packaging Machine with 16-Zone Top/Bottom Ceramic IR Heating Bank, Closed-Loop Infrared Sheet Pyrometer Temperature Profile Control, Servo-Electric Dynamic Toggle Mold Clamping Press with 800 kN Clamping Force, Multi-Axis Independent Servo Plug-Assist Deep-Draw Motion Profiling, High-Speed Vacuum & Pressure Forming Air Sequence with Proportional Cavity Pressure Regulation, In-Mold / Post-Mold Servo Punch Trim Station, and Cat 4 PL e Interlocks.",
        "input": "",
        "output": assistant_content,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    raw_dir = os.path.abspath(os.path.join(current_dir, "..", "..", "data", "swarm_raw"))
    os.makedirs(raw_dir, exist_ok=True)
    out_file = os.path.join(raw_dir, f"agent_{uuid.uuid4().hex[:8]}.json")

    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully packaged and written to:\n  {out_file}")
    print(f"File size on disk: {os.path.getsize(out_file):,} bytes")

    # Run validation script
    validate_script = os.path.abspath(os.path.join(current_dir, "..", "..", "validate_iec.py"))
    cmd = [sys.executable, validate_script, out_file, "--min-chars", "350000", "--max-chars", "480000"]
    print(f"\nRunning validation command:\n  {' '.join(cmd)}")
    result = subprocess.run(cmd, capture_output=True, text=True)
    print("Validator Output:")
    print(result.stdout)
    if result.stderr:
        print("Validator Stderr:")
        print(result.stderr)

    if result.returncode == 0:
        print("\nSUCCESS: All parity, syntax, and size-gate checks PASSED!")
    else:
        print(f"\nFAILED: Validator exited with code {result.returncode}")
        sys.exit(result.returncode)

    return out_file, total_chars, total_lines

if __name__ == "__main__":
    main()
