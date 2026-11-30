"""
scratch/waferclean/package_dataset.py
Packages the validated Structured Text into data/swarm_raw/agent_2eb6ebc4.json
and runs final validation checks.
"""

import os
import json
import uuid
import sys
from pathlib import Path

# Add project root and scratch/waferclean to sys.path
sys.path.insert(0, os.path.abspath("."))
sys.path.insert(0, os.path.abspath("scratch/waferclean"))

from assemble_waferclean import assemble
from validate_iec import check_parity, validate_json_file

def package_and_verify():
    agent_id = "2eb6ebc4"
    out_json = f"data/swarm_raw/agent_{agent_id}.json"
    
    print("Assembling IEC 61131-3 Structured Text Block...")
    st_code = assemble()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    print(f"ST Code Character Count: {char_count:,}")
    print(f"ST Code Line Count:      {line_count:,}")
    
    # 1. Run parity check on raw ST code
    parity_res = check_parity(st_code, min_chars=350000, max_chars=500000)
    print("Parity Check Result:", parity_res["verdict"])
    if parity_res["errors"]:
        print("Parity Errors:", parity_res["errors"])
        sys.exit(1)
    if parity_res["warnings"]:
        print("Parity Warnings:", parity_res["warnings"])
        
    prompt_content = """# MISSION: GENERATE MASSIVE 350,000 - 480,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Electronics & Semiconductor Manufacturing (300 mm Single-Wafer Chemical Wet Cleaning & Megasonic Surface Preparation)
- **Target Asset**: Automated 300 mm Single-Wafer Megasonic Wet Cleaning Chamber (Front-Opening Unified Pod FOUP Interface, Dual-Arm EFEM Atmospheric Robot Transfer, Magnetic Levitation High-Speed Spindle 0–4,500 rpm) with Multi-Frequency Megasonic Acoustic Piezo Transducer (0.9 MHz / 2.0 MHz, Acoustic Cavitation Streaming Force Control < 5 nm Particle Removal Efficiency PRE > 99.2%), Multi-Chemical Dispense Swing Arms (SC1: NH4OH/H2O2/H2O, SC2: HCl/H2O2/H2O, DHF: 1:100 Dilute HF Oxide Etch, UPW: Deaerated Ultra-Pure Water Rinse, DIO3: Ozonated Deionized Water), Dynamic Boundary Layer Viscous Liquid Film Thickness & Marangoni Surface Tension Gradient Observer, Rotational N2/IPA Surface Drying Chamber, and Category 4 PL e Toxic Acid/Ozone Gas Scrubber Interlocks.
- **Target Function Block**: `FB_Semiconductor_300mmWafer_SingleWaferMegasonicClean`
- **MANDATORY VOLUME**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: Over 350 typed inputs, outputs, state variables with bracketed SI units `[rpm]`, `[ml/min]`, `[deg C]`, `[W/cm2]`, `[MHz]`, `[mbar]`, `[um]`, `[nm]`, `[ppm]`, `[bar]`, `[ms]`, `[%]`, `[mN/m]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 7 sensor triads (Mag-lev Chuck Speed Optical Resolvers, Wafer Surface Infrared Pyrometers, Megasonic RF Forward Power Directional Couplers, Megasonic RF Reflected Power Couplers, Chemical Line Flowmeters, Chamber Exhaust Ozone Gas Sensors, Chamber Static Pressure & Vacuum Transducers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication (x_{k+1} = A*x_k + B*u_k, y_k = C*x_k), Von Karman swirling liquid film boundary layer flow equations, Rayleigh-Plesset transient acoustic cavitation bubble dynamics and Schlichting acoustic streaming force, Langmuir-Hinshelwood chemical surface oxide etch kinetics in dilute HF, and Marangoni surface tension gradient meniscus force (F_M = 2*pi*r * dgamma/dr).
4. **Phase 3: Receding-Horizon MPC Optimization**: Horizon N=8, unrolled forward state trajectories, quadratic state/actuator weights (Q, R, P), backward adjoint costate recursion (lambda_k), projected gradient descent (PGD) with spindle torque, RF power amplifier, chemical flow control valve, and IPA vapor mass flow clamping.
5. **Phase 4: 17-Stage Deterministic Production PackML FSM**: 17 states with 12 unrolled single-wafer processing phases: FOUP Wafer Transfer & Chuck Vacuum Lock, Pre-Rinse UPW Wetting, Chemical Arm 1 SC1 Megasonic Particle Strip, UPW Intermediate High-Speed Cascade Rinse, Chemical Arm 2 DHF Native Oxide Etch, UPW Final Acid Decontamination Rinse, Ozonated Water Passivation, Arm Retract & Cup Diverter Position Shift, High-Speed Spin Acceleration 3,500 rpm, N2 / IPA Marangoni Drying Sweep, Wafer Static Charge De-Ionization Air Knife, Chuck Decel & Robotic Transfer Outfeed Handshake.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL alarms with deadband hysteresis on reflected RF power (> 25 W), wafer surface over-temperature, DHF starvation (< 800 ml/min), exhaust ozone leak (> 0.100 ppm), chamber pressure deficit, spindle vibration (> 15 um), and boundary layer dry-spot dewetting risk.
7. **Phase 6: Safety Instrumented System (SIS / SIF) ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel chamber door safety interlocks (< 30 ms), chemical manifold fail-closed dump valves (< 30 ms), ozone generator high-voltage crowbar trip (< 5 ms), Safe Torque Off (STO) mag-lev spindle drive pulse inhibit.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry, Diagnostics & Real-Time SPC Cpk**: `dwStatusWord1..4`, `dwAlarmWord1..8`, and rolling 50-wafer statistical process control (SPC) for etch depth and particle removal efficiency (PRE > 99.2%) Mean, Standard Deviation, and Cpk capability index."""

    assistant_content = f"```iec-st\n{st_code}\n```"
    
    dataset_record = {
        "domain": "semiconductor",
        "subdomain": "single_wafer_wet_clean",
        "system": "FB_Semiconductor_300mmWafer_SingleWaferMegasonicClean",
        "char_count": char_count,
        "verification": {
            "verdict": parity_res["verdict"],
            "counts": parity_res["counts"],
            "errors": parity_res["errors"],
            "warnings": parity_res["warnings"]
        },
        "messages": [
            {
                "role": "user",
                "content": prompt_content
            },
            {
                "role": "assistant",
                "content": assistant_content
            }
        ]
    }
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(dataset_record, f, indent=2, ensure_ascii=False)
        
    print(f"Successfully packaged and written to: {out_json}")
    file_size_bytes = os.path.getsize(out_json)
    print(f"File Size: {file_size_bytes:,} bytes")
    
    # 2. Run validate_json_file on the written file
    print("Running JSON dataset validation via validate_json_file...")
    json_errs = validate_json_file(out_json, min_chars=350000, max_chars=500000)
    if json_errs:
        print("JSON Validation Errors:")
        for err in json_errs:
            print(" -", err)
        sys.exit(1)
    else:
        print("JSON DATASET VALIDATION PASSED WITH 0 ERRORS!")

if __name__ == "__main__":
    package_and_verify()
