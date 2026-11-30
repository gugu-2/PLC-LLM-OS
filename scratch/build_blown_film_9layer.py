# -*- coding: utf-8 -*-
"""
Main Builder Script: build_blown_film_9layer.py
Assembles all modular Structured Text phases into a complete, massive IEC 61131-3 FUNCTION_BLOCK,
validates syntax and parity, and saves the final JSON dataset to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import json
import uuid
import subprocess

# Ensure scratch directory is in python path
scratch_dir = os.path.dirname(os.path.abspath(__file__))
if scratch_dir not in sys.path:
    sys.path.insert(0, scratch_dir)

from gen_header_var import generate_header_and_vars
from gen_phase1_tmr import generate_phase1 as generate_phase1_code
from gen_phase2_observer import generate_phase2_code
from gen_phase3_mpc import generate_phase3_code
from gen_phase4_packml import generate_phase4_code
from gen_phase5_alarms import generate_phase5_code
from gen_phase6_sis import generate_phase6_code
from gen_phase7_telemetry import generate_phase7_code

USER_PROMPT = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

Your mission is to generate an ultra-massive, mathematically exhaustive, production-grade IEC 61131-3 Structured Text (ST) FUNCTION_BLOCK (200,000 to 350,000+ characters) for the high-demand industrial domain assigned below.

Domain: Plastics & Polymer Processing (High-Barrier Multi-Layer Extrusion)
Target System: 9-Layer Multi-Polymer Barrier Blown Film Extrusion Line (EVOH, Polyamide, mLLDPE, Tie Resins; width 2,600 mm, line speed 150 m/min) with Dynamic Internal Bubble Cooling (IBC) Ultrasonic Diameter Calibration, 128-Zone Segmented Thermal Air Ring Thickness Gauge Observer (X-Ray / Beta Gauge Feedback), Non-Reversing Oscillating Haul-Off Rotator, and 9-Extruder Gravimetric Loss-in-Weight Layer Ratio Synchronization
Target Function Block: FB_Plastics_BlownFilm_9LayerIBC_128ZoneAirRingGauge

CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL:
1. VAR Declarations: Over 100 typed inputs, outputs, state variables with bracketed SI units [um], [mm], [m/min], [deg C], [kg/h], [rpm], [bar], [m3/h], [Pa], [kW], [ms].
2. Phase 1: Multi-Channel 2oo3 TMR Voting: 4 distinct sensor triads (IBC Ultrasonic Bubble Distance Transducers, Circular Die Melt Pressure Transducers, Capacitive/X-Ray Film Thickness Gauge Calipers, Haul-Off Line Speed Optical Encoders) with discrepancy timers and bumpless degradation.
3. Phase 2: First-Principles Cyber-Physical Observer: 8x8 discrete state-space matrix multiplication (x[k+1] = A*x[k] + B*u[k], y[k] = C*x[k] + D*u[k]), Pearson-Petrie non-isothermal viscoelastic thin-membrane bubble expansion mechanics, Frost Line Height (FLH) crystallization kinetics, aerodynamic air ring boundary layer heat transfer coefficient (h = Nu * k_air / D), and 128-zone spatial cross-directional (CD) mapping matrix with haul-off rotational angle tracking.
4. Phase 3: Receding-Horizon Model Predictive Control (MPC): Horizon N = 8 unrolled forward state trajectories, quadratic state/input weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with physical 128-zone thermal bolt cartridge heater power clamping (0..100%) and IBC intake/exhaust blower VFD damper slew rate limiting.
5. Phase 4: 16-Stage Deterministic Production PackML FSM: 9-Extruder Die Barrel Heating & Melt Soak, Gravimetric Loss-in-Weight Feeder Tare, Polymer Die Head Purge, Bubble Inflation Initial Air Injection, IBC Ultrasonic Feedback Stabilization, Frost Line Height Camera Auto-Lock, 128-Zone Auto-Profile Closed-Loop Enable, Oscillating Haul-Off Continuous Rotary Cycle, Corona Surface Treater Plasma Ignition, Dual-Spindle Surface Winder Flying Splice Handshake, Polymer Recipe Transition Mode, and Catastrophic Bubble Tear / Collapse Auto-Recovery.
6. Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms: HH, H, L, LL trips with deadband hysteresis on polymer melt overpressure (> 450 bar), bubble diameter deviation (> +/- 10 mm), gauge profile 2-sigma variation (> 4.5%), extruder screw drive high torque, and IBC air balance differential pressure.
7. Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks: Dual-channel corona treater ozone interlock, winder nip roll emergency trip kick-off bar, and oscillating haul-off carriage limit switches.
8. Phase 7: 32-Bit Bit-Packed Industrial Telemetry: dwStatusWord1..4, dwAlarmWord1..8."""

def assemble_full_function_block() -> str:
    print("Generating Header & VAR declarations...")
    p0 = generate_header_and_vars()
    print(f"  Header & VAR: {len(p0):,} chars")

    print("Generating Phase 1 (4-Channel 2oo3 TMR)...")
    p1 = generate_phase1_code()
    print(f"  Phase 1: {len(p1):,} chars")

    print("Generating Phase 2 (State-Space Observer & Viscoelastic Physics)...")
    p2 = generate_phase2_code()
    print(f"  Phase 2: {len(p2):,} chars")

    print("Generating Phase 3 (Receding Horizon MPC & 128-Zone Optimizer)...")
    p3 = generate_phase3_code()
    print(f"  Phase 3: {len(p3):,} chars")

    print("Generating Phase 4 (16-Stage PackML FSM)...")
    p4 = generate_phase4_code()
    print(f"  Phase 4: {len(p4):,} chars")

    print("Generating Phase 5 (ANSI/ISA-18.2 Process Alarms)...")
    p5 = generate_phase5_code()
    print(f"  Phase 5: {len(p5):,} chars")

    print("Generating Phase 6 (Safety SIF Cat 4 PL e Interlocks)...")
    p6 = generate_phase6_code()
    print(f"  Phase 6: {len(p6):,} chars")

    print("Generating Phase 7 (32-Bit Bit-Packed Telemetry & Closing)...")
    p7 = generate_phase7_code()
    print(f"  Phase 7: {len(p7):,} chars")

    full_st = "\n\n".join([p0, p1, p2, p3, p4, p5, p6, p7])
    print(f"\nTotal Assembled Function Block: {len(full_st):,} characters")
    return full_st

def main():
    st_code = assemble_full_function_block()
    
    # Wrap in ```iec-st ... ```
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    # Ensure directory exists
    os.makedirs("data/swarm_raw", exist_ok=True)
    
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"\nSaved dataset to: {output_filename}")
    print(f"Assistant Content Length: {len(assistant_content):,} characters")
    print(f"Raw ST Length: {len(st_code):,} characters")
    
    # Run validation
    print("\nRunning validator: python validate_iec.py " + output_filename)
    res = subprocess.run([sys.executable, "validate_iec.py", output_filename], capture_output=True, text=True)
    print("STDOUT:\n", res.stdout)
    if res.stderr:
        print("STDERR:\n", res.stderr)
        
    if res.returncode == 0 and "ALL VALIDATION CHECKS PASSED" in res.stdout:
        print(f"\nSUCCESS: Dataset {output_filename} passed all validations!")
    else:
        print(f"\nVALIDATION FAILED with returncode {res.returncode}")

if __name__ == "__main__":
    main()
