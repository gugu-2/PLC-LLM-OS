#!/usr/bin/env python3
"""
scratch/battery_formation/assemble_and_save.py
Assembles all phases into the complete IEC 61131-3 Structured Text Function Block FB_Automotive_EV_BatteryCell_FormationGradingCycler,
validates syntax, parity, and character bounds, and exports to data/swarm_raw/agent_<uuid>.json.
"""

import sys
import os
import uuid
import json
from pathlib import Path

# Add scratch/battery_formation to sys.path
script_dir = Path(__file__).resolve().parent
sys.path.insert(0, str(script_dir))
sys.path.insert(0, str(script_dir.parent.parent))

import p1_vars
import p2_tmr
import p3_observer
import p4_mpc
import p5_fsm
import p6_alarms
import p7_safety
import p8_telemetry
from validate_iec import check_parity, validate_json_file

def assemble_st_code() -> str:
    sections = [
        p1_vars.generate_phase1_vars(),
        p2_tmr.generate_phase2_tmr(),
        p3_observer.generate_phase3_observer(),
        p4_mpc.generate_phase4_mpc(),
        p5_fsm.generate_phase5_fsm(),
        p6_alarms.generate_phase6_alarms(),
        p7_safety.generate_phase7_safety(),
        p8_telemetry.generate_phase8_telemetry(),
        "END_FUNCTION_BLOCK"
    ]
    return "\n".join(sections)

def main():
    print("=== Assembling IEC 61131-3 Structured Text Function Block ===")
    st_code = assemble_st_code()
    char_count = len(st_code)
    lines_count = len(st_code.splitlines())
    print(f"Generated ST Function Block: {char_count:,} characters, {lines_count:,} lines.")

    # Parity check on raw code
    print("\n=== Running Parity and Syntax Verification ===")
    parity_res = check_parity(st_code, min_chars=350000, max_chars=480000)
    print(f"Verdict: {parity_res['verdict']}")
    print(f"Errors: {parity_res['errors']}")
    print(f"Warnings: {parity_res['warnings']}")
    print(f"Counts: {parity_res['counts']}")

    if parity_res['verdict'] != 'PASS':
        print("PARITY VERIFICATION FAILED! Aborting save.")
        sys.exit(1)

    # Format into Assistant response
    assistant_content = f"```iec-st\n{st_code}\n```"

    user_prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and electric vehicle battery manufacturing automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & Commercial Vehicles (EV Battery Manufacturing & Cell Quality Testing)
- **Target Asset**: High-Density EV Lithium-Ion Battery Cell Formation & Aging Grading Cycler System (512 Parallel Power Inverter Channels, Bidirectional Active DC-Bus Energy Regeneration > 88%, High-Precision Constant Current / Constant Voltage CC-CV Charging/Discharging ±0.02% F.S., Multi-Frequency Electrochemical Impedance Spectroscopy (EIS) In-Situ Pulse Injection, Cell Internal Resistance dV/dI Extraction, Real-Time Cell Temperature Mapping via Automated Contact Needle Beds, and Automated Thermal Runaway Isolation with Automated CO2/Aqueous Fire Quench Hoods).
- **Target Function Block**: `FB_Automotive_EV_BatteryCell_FormationGradingCycler`
- **Output Target**: 350,000 to 480,000 characters (representing 80,000 to 100,000 tokens) of pure, unrolled, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (// ... rest of code).
- **Target File**: Save the finalized dataset JSON to data/swarm_raw/agent_<uuid>.json (generate a unique 8-character hex UUID).

### CYBER-PHYSICAL & MATHEMATICAL RIGOR:
1. P1 (Header & Variables): >= 350 declared variables (VAR_INPUT, VAR_OUTPUT, VAR_IN_OUT, VAR) with explicit bracketed physical engineering units [V], [mV], [A], [mA], [mOhm], [deg C], [Ah], [Wh], [kW], [ms], [%], [bar].
2. P2 (2oo3 TMR Voting & Discrepancy Filtering): Multi-channel 2oo3 Triple Modular Redundancy for DC bus voltage (3x transducers), master safety thermocouple bank (3x RTD grids per tray), fire-suppression optical IR/UV flame sensors (3x heads), tray pneumatic clamping pressure (3x transmitters), and exhaust duct VOC / off-gas sensors (3x electrochemical). Dynamic deviation thresholds, discrepancy timers, bumpless failover, degradation alarm flags.
3. P3 (8x8 Discrete State-Space & Cyber-Physical Observer): State-space propagation x[k+1] = A*x[k] + B*u[k] unrolled with full matrices for: battery cell SoC, SoH, bulk electrolyte core temperature, SEI growth rate, internal charge-transfer resistance R_ct, double-layer capacitance C_dl, DC-bus regenerative energy balance, and tray thermal dissipation flux. Randles equivalent circuit electrochemical observer, Butler-Volmer electrochemical reaction kinetics, Arrhenius thermal degradation equations.
4. P4 (Receding-Horizon Model Predictive Control - MPC): Horizon N=8, unrolled forward state trajectories, backward adjoint costate recursion (lambda_k), projected gradient descent control updates for 512-channel high-frequency SiC MOSFET switching duty cycles, active liquid cooling chiller valves, and regenerative DC-DC bus booster converters. Current slew rate limiters (dI/dt < 50 A/s), cell voltage ceiling anti-overcharge (V_cell <= 4.250 V), cell temperature derating, and quadratic cost penalty matrices Q, R, P.
5. P5 (Deterministic PackML Finite State Machine): 17-state deterministic PackML FSM (CASE ePackMLState OF): STOPPED, STARTING, IDLE, SUSPENDING, SUSPENDED, UNSUSPENDING, HOLDING, HELD, UNHOLDING, EXECUTE (with 12 unrolled formation/grading phases: Tray Infeed Conveyor Docking, 512-Point Pneumatic Contact Probe Clamping, Contact Resistance OCV Check, Pre-Charging Low-Current SEI Formation, Main Constant-Current CC Fast Charge, Constant-Voltage CV Taper Charge, High-Temperature Soak Aging Dwell, Constant-Current CC Discharge Capacity Grading, EIS Pulse Impedance Scan, Post-Discharge Storage Voltage Trim, Contact Probe Retract, Tray Transfer Outfeed).
6. P6 (ANSI/ISA-18.2 Multi-Tier Alarm Matrix): Exhaustive High-High (HH), High (H), Low (L), Low-Low (LL) limit evaluations with deadband hysteresis and debounce timers for cell over-voltage (> 4.280 V), under-voltage (< 2.500 V), cell over-temperature (> 55 deg C), temperature differential (Delta T > 5 deg C), high internal resistance (> 15 mOhm), and smoke/gas detection.
7. P7 (ISO 13849-1 Cat 4 PL e / SIL 3 Safety Instrumented Functions): Dual-channel E-Stop loops, tray thermal runaway automatic inert gas / water deluge flood firing (< 200 ms), DC bus pyrotechnic emergency disconnector, cell bay fire doors drop guillotine interlocks, and STO tray elevator conveyor drives.
8. P8 (32-Bit Telemetry, SPC & Circular Quality Buffering): Packed bitfield status words (dwStatusWord1..4, dwAlarmWord1..8), rolling 512-channel statistical process control (SPC) for discharge capacity Mean, Standard Deviation, and Cpk, OEE totalizers, and Ah efficiency metrics."""

    agent_uuid = uuid.uuid4().hex[:8]
    json_filename = f"agent_{agent_uuid}.json"
    output_dir = Path("data/swarm_raw")
    output_dir.mkdir(parents=True, exist_ok=True)
    output_path = output_dir / json_filename

    record = {
        "domain": "automotive_ev",
        "subdomain": "battery_cell_formation_grading",
        "system": "FB_Automotive_EV_BatteryCell_FormationGradingCycler",
        "char_count": char_count,
        "verification": {
            "verdict": parity_res["verdict"],
            "counts": parity_res["counts"]
        },
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    print(f"\n=== Saving to {output_path} ===")
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(record, f, indent=2, ensure_ascii=False)
    print(f"Saved successfully: {os.path.getsize(output_path):,} bytes.")

    print("\n=== Validating Saved JSON File via validate_iec.py ===")
    json_errs = validate_json_file(output_path, min_chars=350000, max_chars=500000)
    if json_errs:
        print(f"VALIDATION FAILED on JSON file: {json_errs}")
        sys.exit(1)
    else:
        print("PERFECT VALIDATION: JSON file passed all structural and character gates with 0 errors!")

    print(f"\nFinal File: {output_path.resolve()}")
    print(f"Agent UUID: {agent_uuid}")

if __name__ == "__main__":
    main()
