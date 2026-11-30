#!/usr/bin/env python3
"""
assemble_and_save.py
Assembles all modules for FB_Plastics_BlowMolding_128PointWDS_Parison,
validates IEC 61131-3 syntax and parity, and saves to data/swarm_raw/agent_<uuid>.json.
"""

import os
import sys
import json
import uuid
from pathlib import Path

sys.path.append(str(Path(__file__).parent))
sys.path.append(str(Path(__file__).parent.parent.parent))
import blowmold_p1_vars
import blowmold_p1b_init
import blowmold_p2_tmr
import blowmold_p3_observer
import blowmold_p4_mpc
import blowmold_p5_fsm
import blowmold_p6_alarms
import blowmold_p7_safety
import blowmold_p8_telemetry

import validate_iec

def main():
    parts = [
        blowmold_p1_vars.generate_header_and_vars(),
        blowmold_p1b_init.generate_cold_start_init(),
        blowmold_p2_tmr.generate_phase1_tmr(),
        blowmold_p3_observer.generate_phase2_observer(),
        blowmold_p4_mpc.generate_phase3_mpc(),
        blowmold_p5_fsm.generate_phase4_packml(),
        blowmold_p6_alarms.generate_phase5_alarms(),
        blowmold_p7_safety.generate_phase6_safety(),
        blowmold_p8_telemetry.generate_phase7_telemetry(),
    ]
    st_code = "\n\n".join(parts)
    char_count = len(st_code)
    print(f"Generated Structured Text: {char_count:,} characters")

    # Parity verification
    res = validate_iec.check_parity(st_code, min_chars=350000, max_chars=480000)
    print("Parity verdict:", res["verdict"])
    if res["errors"]:
        print("ERRORS:", res["errors"])
        sys.exit(1)
    if res["warnings"]:
        print("WARNINGS:", res["warnings"])
    print("Counts:", res["counts"])

    prompt = r"""You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and plastics blow molding polymer extrusion automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Plastics & Polymer Processing (High-Capacity Industrial Blow Molding & Parison Extrusion)
- **Target Asset**: Automated 128-Point Dynamic Parison Wall Thickness Extrusion Blow Molding Machine (Multi-Layer Automotive HDPE Fuel Tanks & 220-Liter Chemical Drums, Dual-Station Shuttling Mold Platens, High-Response Radial Electro-Hydraulic Servo Tooling Die Mandrel Actuator < 8 ms response, 128-Point Axial & Radial Wall Thickness Distribution WDS/RDS Profiling) with First-Principles Non-Newtonian Polymer Parison Extrusion Sag & Viscoelastic Die Swell Observer, Multi-Stage Proportional Internal Blow Air Pressure Profiling (Low-Pressure Pre-Blow, High-Pressure 12.0 bar Main Expansion, Bottom Needle Expansion, and Chilled Nitrogen Exhaust Purge), Platen Mold Clamp High-Tonnage Hydraulic Toggling (2,500 kN), and Mold Cavity Rapid Conformal Cooling Balance.
- **Target Function Block**: `FB_Plastics_BlowMolding_128PointWDS_Parison`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).
- **Target File**: Save the finalized dataset JSON to `data/swarm_raw/agent_<uuid>.json` (generate a unique 8-character hex UUID).

### CYBER-PHYSICAL & MATHEMATICAL RIGOR:
1. **P1 (Header & Variables)**:
   - ≥350 declared variables (VAR_INPUT, VAR_OUTPUT, VAR_IN_OUT, VAR).
   - Every variable comment MUST include explicit bracketed physical engineering units: `[mm]`, `[um]`, `[bar]`, `[deg C]`, `[kN]`, `[kg/h]`, `[rpm]`, `[ms]`, `[l/min]`, `[%]`, `[MPa]`, `[m3/h]`.
2. **P2 (2oo3 TMR Voting & Discrepancy Filtering)**:
   - Multi-channel 2oo3 Triple Modular Redundancy for die mandrel hydraulic servo LVDT position transducers (3x LVDTs), accumulator head melt pressure transmitters (3x piezoresistive transmitters), mold cavity internal blow pressure (3x transducers), mold platen clamping tonnage load cells (3x strain gauge load cell triads), and mold cooling water flow/temperature sensors.
   - Dynamic deviation thresholds, discrepancy timers (`TON`), bumpless failover, degradation alarm flags.
3. **P3 (8x8 Discrete State-Space & Cyber-Physical Observer)**:
   - State-space propagation $x_{k+1} = A x_k + B u_k$ unrolled with full matrices for: parison axial length ($L_p$), parison diameter swell ratio ($B_d$), parison thickness swell ratio ($B_t$), parison gravitational sag velocity ($v_{sag}$), accumulator head melt temperature, mold cavity air pressure ($P_{cav}$), plastic skin solidification thickness ($s_{solid}$), and mold heat flux extraction.
   - Non-isothermal K-BKZ viscoelastic integral constitutive equations for polymer melt memory, Tanner die swell relation, gravity-induced parison draw-down stretching balance, and Laplace membrane expansion stress in mold cavity.
4. **P4 (Receding-Horizon Model Predictive Control - MPC)**:
   - Horizon $N=8$, unrolled forward state trajectories, backward adjoint costate recursion ($\lambda_k$), projected gradient descent control updates for servo die gap tooling actuator current setpoints, accumulator discharge hydraulic proportional valve, multi-stage blow air servo pressure regulator, and chiller circuit proportioning valves.
   - Dynamic 128-point profile synchronization with extruder screw throughput, mandrel slew rate limits, and quadratic cost penalty matrices $Q, R, P$.
5. **P5 (Deterministic PackML Finite State Machine)**:
   - 17-state deterministic PackML FSM (`CASE ePackMLState OF`): STOPPED, STARTING, IDLE, SUSPENDING, SUSPENDED, UNSUSPENDING, HOLDING, HELD, UNHOLDING, EXECUTE (with 12 unrolled blow molding phases: Die Tooling Zero-Tare & Accumulator Pre-Fill, 128-Point Synchronous Parison Extrusion with Dynamic WDS Profiling, Parison Optical Length Verification, Mold Platen High-Speed Shuttle & Close, Hydraulic Toggling Lock 2,500 kN, Pre-Blow Air Injection & Bottom Needle Pierce, High-Pressure 12 bar Main Blow Expansion, In-Mold Solidification Cooling Dwell, Nitrogen Internal Chilling Flush, Exhaust Depressurization Bleed, Mold Clamp Open & Part Strip, Robotic Part Unload & Flash Trimming Handshake).
6. **P6 (ANSI/ISA-18.2 Multi-Tier Alarm Matrix)**:
   - Exhaustive High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations with deadband hysteresis and debounce timers for parison wall thickness deficit, blow air pressure collapse (< 8.0 bar), accumulator head overpressure (> 280 bar), mold platen tilt error, hydraulic fluid over-temperature (> 60 °C), and die gap following error.
7. **P7 (ISO 13849-1 Cat 4 PL e / SIL 3 Safety Instrumented Functions)**:
   - Dual-channel mold safety gate interlocks with magnetic locking (< 15 ms), optical safety light curtains on mold platen shuttle paths, hydraulic clamp mechanical anti-drop drop-away safety pawls, emergency accumulator pressure dump, and Safe Torque Off (STO) extruder drive interlocks.
8. **P8 (32-Bit Telemetry, SPC & Circular Quality Buffering)**:
   - Packed bitfield status words (`dwStatusWord1..4`, `dwAlarmWord1..8`), rolling 50-container statistical process control (SPC) for blown container part weight Mean, Standard Deviation, and $C_p, C_{pk}$, 128-point wall thickness distribution verification buffer, and OEE totalizers."""

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "domain": "plastics_polymers",
        "subdomain": "extrusion_blow_molding",
        "system": "FB_Plastics_BlowMolding_128PointWDS_Parison",
        "char_count": char_count,
        "verification": res,
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Generate unique 8-character hex UUID
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully saved to: {output_filename}")

    # Validate saved JSON file
    json_errors = validate_iec.validate_json_file(output_filename, min_chars=350000, max_chars=480000)
    if json_errors:
        print("JSON VALIDATION ERRORS:", json_errors)
        sys.exit(1)
    else:
        print("JSON VALIDATION PASSED PERFECTLY (0 errors)!")

    return agent_id, output_filename, char_count, res

if __name__ == "__main__":
    main()
