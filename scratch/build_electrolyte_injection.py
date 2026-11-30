# scratch/build_electrolyte_injection.py
"""
Lumina IEC 61131-3 Synthetic Data Generator - Master Assembly & Validation
Target: FB_Automotive_EV_BatteryCell_VacuumElectrolyteInjection
System: Automated EV Prismatic/Pouch Battery Cell Vacuum Electrolyte Injection & High-Pressure Soaking Carousel
Domain: Automotive & Commercial Vehicles (EV Battery Pack & Cell Manufacturing)
"""

import os
import sys
import json
import uuid
import subprocess

# Ensure current directory is in sys.path
sys.path.append(os.path.abspath("."))

import scratch.electrolyte_p1_vars as p1
import scratch.electrolyte_p2_tmr as p2
import scratch.electrolyte_p3_observer as p3
import scratch.electrolyte_p4_mpc as p4
import scratch.electrolyte_p5_fsm as p5
import scratch.electrolyte_p6_alarms as p6
import scratch.electrolyte_p7_safety as p7
import scratch.electrolyte_p8_telemetry as p8

def assemble_electrolyte_code():
    l1 = p1.get_part1_lines()
    l2 = p2.get_part2_lines()
    l3 = p3.get_part3_lines()
    l4 = p4.get_part4_lines()
    l5 = p5.get_part5_lines()
    l6 = p6.get_part6_lines()
    l7 = p7.get_part7_lines()
    l8 = p8.get_part8_lines()
    
    all_lines = l1 + l2 + l3 + l4 + l5 + l6 + l7 + l8
    code = "\n".join(all_lines)
    return code, len(all_lines)

def build_dataset_and_save():
    iec_st_code, line_count = assemble_electrolyte_code()
    char_count = len(iec_st_code)
    print(f"Generated IEC-ST Function Block: {line_count:,} lines, {char_count:,} characters")

    # Strict bounds check
    if char_count < 250_000:
        print(f"ERROR: Character count {char_count:,} is below mandatory minimum of 250,000!")
        sys.exit(1)
    if char_count > 450_000:
        print(f"ERROR: Character count {char_count:,} exceeds mandatory maximum of 450,000!")
        sys.exit(1)

    user_prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (EV Battery Pack & Cell Manufacturing)
- **Target System**: Automated EV Prismatic/Pouch Battery Cell Vacuum Electrolyte Injection & High-Pressure Soaking Carousel (16-position rotary indexing table) with Dual Coriolis Mass Flow Metering (+/- 0.05 g accuracy), 4-Stage Cascaded Deep Vacuum Chamber Pressure Control (100 mbar -> 10 mbar -> 1 mbar -> 0.05 mbar), Dynamic Wetting Impedance Spectroscopy (Zcell = R0 + Rct at 1 kHz), Ultrasonic Bubble Degassing Purge, Pre-Weld Cap Degassing, and SIF Category 4 PL e Glovebox Argon Inert Atmosphere (O2 < 1 ppm, H2O < 1 ppm) Interlocks.
- **Target Function Block**: `FB_Automotive_EV_BatteryCell_VacuumElectrolyteInjection`
- **MANDATORY VOLUME**: **250,000 to 450,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: 250+ typed inputs, outputs, state variables with bracketed SI units `[mbar]`, `[bar]`, `[g]`, `[mg]`, `[g/s]`, `[mOhm]`, `[deg C]`, `[ppm]`, `[kHz]`, `[ms]`, `[V]`, etc.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 sensor triads (Chamber Deep Vacuum Capacitance Manometers, Dual Coriolis Liquid Mass Flow, Cell Wetting EIS Impedance, Glovebox O2 Analyzer, Glovebox H2O Dewpoint) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Lucas-Washburn porous electrode capillary pore electrolyte wetting diffusion kinetics, gas bubble cavitation dissolution dynamics, and dynamic mass balance.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/actuator weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with proportional vacuum valve conductance and micro-dispense piezo valve stroke clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Cell Infeed Tare, Chamber Seal Clamp, 4-Stage Cascaded Roughing/Deep Vacuum Pull, Electrolyte Precision Coriolis Dosing, Pressure Soak Hold 1, Ultrasonic Degassing Pulse, Positive Pressure Infiltration Hold 2, Degas Venting, Cap Pre-Weld Insertion, O2/Moisture Glovebox Verify, Discharging Indexing Handshake.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on injection weight error (> +/- 0.1 g), vacuum leak rate, glovebox moisture breakthrough (> 5 ppm), glovebox oxygen rise (> 5 ppm), electrolyte tank level, soaking impedance out of spec.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Toxic electrolyte vapor scrubber bypass damper trip, glovebox overpressure relief lock, chamber door mechanical anti-crush sensors, emergency dry-powder fire suppression trip.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics."""

    assistant_content = f"```iec-st\n{iec_st_code}\n```"

    record = {
        "instruction": "Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Automotive EV Battery Manufacturing: Automated Prismatic/Pouch Cell Vacuum Electrolyte Injection & High-Pressure Soaking Carousel with Dual Coriolis Flow Metering (+/- 0.05 g), 4-Stage Cascaded Deep Vacuum Control (100 mbar to 0.05 mbar), Dynamic Wetting EIS Impedance, Ultrasonic Bubble Degassing, and ISO 13849-1 Cat 4 PL e Glovebox Safety Interlocks.",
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

    # Run verification with validate_iec.py
    cmd = [sys.executable, "validate_iec.py", filename, "--min-chars", "200000"]
    res = subprocess.run(cmd, capture_output=True, text=True)
    print("--- Validation STDOUT ---")
    print(res.stdout)
    if res.stderr:
        print("--- Validation STDERR ---")
        print(res.stderr)

    if res.returncode == 0:
        print(f"VERIFICATION SUCCESSFUL: {filename} PASSED all parity & structural checks with 0 errors!")
        return filename, char_count, agent_uuid, True
    else:
        print(f"VERIFICATION FAILED: returncode {res.returncode}")
        return filename, char_count, agent_uuid, False

if __name__ == "__main__":
    build_dataset_and_save()
