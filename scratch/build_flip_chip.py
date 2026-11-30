#!/usr/bin/env python3
"""
scratch/build_flip_chip.py
Assembles all phases for FB_Semiconductor_FlipChip_ThermoCompressionBonder,
validates code parity and character count (STRICTLY between 250,000 and 450,000 chars),
and saves to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess

sys.path.insert(0, os.path.abspath("."))
sys.path.insert(0, os.path.abspath("scratch"))

from flipchip_p1_vars import generate_vars
from flipchip_p2_tmr import generate_tmr
from flipchip_p3_observer import generate_observer
from flipchip_p4_mpc import generate_mpc
from flipchip_p5_fsm import generate_fsm
from flipchip_p6_alarms import generate_alarms
from flipchip_p7_safety import generate_safety
from flipchip_p8_telemetry import generate_telemetry

def main():
    print("================================================================================")
    print("LUMINA CYBER-PHYSICAL SYNTHETIC DATASET ENGINE — SEMICONDUCTOR ADVANCED PACKAGING")
    print("FB_Semiconductor_FlipChip_ThermoCompressionBonder Assembly & Validation")
    print("================================================================================")

    print("Generating Phase 1: Header & VAR Declarations...")
    p1 = generate_vars()
    print(f"  -> Phase 1: {len(p1):,} characters")

    print("Generating Phase 2: Multi-Channel 2oo3 TMR Voting Logic...")
    p2 = generate_tmr()
    print(f"  -> Phase 2: {len(p2):,} characters")

    print("Generating Phase 3: First-Principles Observer & Solder Wetting Mechanics...")
    p3 = generate_observer()
    print(f"  -> Phase 3: {len(p3):,} characters")

    print("Generating Phase 4: Receding-Horizon MPC Optimization...")
    p4 = generate_mpc()
    print(f"  -> Phase 4: {len(p4):,} characters")

    print("Generating Phase 5: 16-Stage PackML Finite State Machine...")
    p5 = generate_fsm()
    print(f"  -> Phase 5: {len(p5):,} characters")

    print("Generating Phase 6: ANSI/ISA-18.2 Process Alarms...")
    p6 = generate_alarms()
    print(f"  -> Phase 6: {len(p6):,} characters")

    print("Generating Phase 7: ISO 13849-1 Cat 4 PL e Safety Interlocks...")
    p7 = generate_safety()
    print(f"  -> Phase 7: {len(p7):,} characters")

    print("Generating Phase 8: 32-Bit Telemetry, Diagnostics & Real-Time SPC Cpk Engine...")
    p8 = generate_telemetry()
    print(f"  -> Phase 8: {len(p8):,} characters")

    code_st = "\n".join([p1, p2, p3, p4, p5, p6, p7, p8])
    total_chars = len(code_st)
    print("--------------------------------------------------------------------------------")
    print(f"Total Assembled IEC 61131-3 ST Length: {total_chars:,} characters")
    print("--------------------------------------------------------------------------------")

    min_required = 250_000
    max_allowed = 450_000
    if total_chars < min_required:
        print(f"ERROR: Character count {total_chars:,} is below minimum requirement of {min_required:,}!")
        sys.exit(1)
    if total_chars > max_allowed:
        print(f"ERROR: Character count {total_chars:,} exceeds maximum threshold of {max_allowed:,}!")
        sys.exit(1)

    user_prompt = """# MISSION: GENERATE MASSIVE 250,000 - 450,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Electronics & Semiconductor Packaging (Advanced Flip-Chip & 2.5D/3D Heterogeneous Packaging)
- **Target System**: High-Speed Automated Thermo-Compression Flip-Chip Die Bonder (3-Axis Sub-Micron Dual Gantry, +/- 0.5 um placement accuracy) with Dynamic Closed-Loop Bond Force Voice Coil Actuator (0.5 N to 500 N), 400 deg C / sec Fast Ceramic Pulse Heating Ramp, Machine Vision Dual-Optics Die-to-Substrate Sub-Pixel Fiducial Alignment, Real-Time Micro-Gap Solder Collapse Displacement Observer (15..80 um standoff height), and Inert Formic Acid / Nitrogen Reflow Atmosphere Shroud (< 10 ppm O2).
- **Target Function Block**: `FB_Semiconductor_FlipChip_ThermoCompressionBonder`
- **MANDATORY VOLUME**: **250,000 to 450,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: Over 250 typed inputs, outputs, state variables with bracketed SI units `[um]`, `[nm]`, `[N]`, `[mN]`, `[deg C]`, `[V]`, `[A]`, `[bar]`, `[l/min]`, `[ppm]`, `[ms]`, `[%]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 5 sensor triads (Bond Head Voice Coil Piezo Force Load Cells, Z-Axis Linear Optical Glass Scale Encoders, Pulse Heater Ceramic Thermocouples, Vacuum Collet Pressure Transducers, Formic Acid / N2 Gas Concentration Analyzers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k + D*u_k), molten micro-bump solder squeeze capillary wetting mechanics (Stefan squeeze flow equation), ceramic pulse heater transient thermal conduction, silicon die thermal expansion deformation ($dr = \\alpha_{Si} r \\Delta T$), and sub-pixel optical fiducial coordinate transformation matrix.
4. **Phase 3: Receding-Horizon MPC Optimization**: Horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with voice coil current and ceramic heater power thyristor clamping.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Wafer Ring Indexing, Die Ejector Needle Lift, Vacuum Collet Die Pickup, Dual-Optics In-Flight Alignment, Substrate Table Pre-Heat (80 C), Nitrogen/Formic Acid Chamber Enclosure Purge, High-Speed Z Approach (500 mm/s), Soft Touch Contact Detection (0.5 N), Initial Bond Force Ramp (15 N), Fast Ceramic Pulse Heating Ramp to 300 C (400 C/s), Solder Liquidus Phase Hold, Solder Solidification Controlled Cool, Collet Vacuum Release & Air Puff, Bond Head Z Lift-Off, Substrate Indexing Handshake, Emergency Thermal Abort PL e Trip.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL alarms with deadband hysteresis on bond force overshoot (> 450 N), post-bond coplanarity tilt error (> 2.0 um), collet vacuum loss, pulse heater temperature lag, oxygen breakthrough in reflow shroud (> 15 ppm).
7. **Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel safety enclosure hood switches (< 15 ms), bond head fast electromagnetic retract (< 3 ms), formic acid vapor scrubber exhaust fail-safe, emergency stop circuit.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Real-Time SPC Cpk**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and real-time Cpk statistical process control metrics across post-bond die standoff height and X/Y placement accuracy."""

    assistant_content = f"```iec-st\n{code_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    os.makedirs("data/swarm_raw", exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    json_path = f"data/swarm_raw/agent_{agent_id}.json"

    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Saved dataset JSON record to: {json_path}")

    # Run validation via validate_iec.py
    print(f"Running rigorous validation on {json_path}...")
    val_cmd = [sys.executable, "validate_iec.py", json_path, "--min-chars", "200000"]
    res = subprocess.run(val_cmd, capture_output=True, text=True)
    print(res.stdout)
    if res.stderr:
        print("Validation STDERR:", res.stderr)

    if res.returncode != 0:
        print(f"FATAL: Validation failed with exit code {res.returncode}")
        sys.exit(1)

    print(f"SUCCESS: Generated dataset verified with 0 errors! Total character count: {total_chars:,}")
    return json_path, total_chars, agent_id

if __name__ == "__main__":
    main()
