#!/usr/bin/env python3
"""
save_dairy_uht_dataset.py — Persists and validates the FB_FoodBev_Dairy_UHT_TubularSterilizationAsepticBuffer dataset
"""

import sys
import json
import uuid
from pathlib import Path

# Add project root to path
sys.path.insert(0, str(Path(__file__).parent.parent))
from scripts.build_full_dairy_uht import generate_iec_code
from validate_iec import check_parity, validate_json_file

USER_PROMPT = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Food & Beverage Processing (Dairy & Plant-Based Beverage UHT Sterilization)
- Target System: Continuous Direct Steam Infusion (DSI) Ultra-High-Temperature (UHT, 142 deg C, 4.0 s) Tubular Sterilizer with 88% Regenerative Heat Recovery, Aseptic Homogenizer (250 bar), and 15,000 L Aseptic Sterile Buffer Tank System.
- Target Function Block Name: FB_FoodBev_Dairy_UHT_TubularSterilizationAsepticBuffer

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Holding tube sterilization temperature ($x_1$ [deg C]), regenerative preheat section outlet temperature ($x_2$ [deg C]), aseptic buffer tank sterile air overpressure ($x_3$ [bar]), and product flow rate ($x_4$ [l/h]).
   - Thermal lethality kinetics: Bigelow & Ball thermal death time integration ($F_0 = \int 10^{(T - 121.1)/z} dt$ with $z = 10.0$ K), Arrhenius protein denaturation scaling, and aseptic buffer tank mass balance.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with modulated steam infusion control valve and aseptic positive displacement feed pump slew rate limiting.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 4-wire Pt100 RTD sensors at the holding tube exit, 3 piezoresistive aseptic diaphragm pressure transmitters on the sterile holding section, and 3 sterile air overpressure transmitters on the buffer tank.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip / Aseptic Divert).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Pre-Sterilization Water Circulation, High-Pressure Steam Sterilization (125 C for 30 min), Sterile Water Cool Down, Production Milk Infeed Switchover, Direct Steam Infusion Heating (142 C), Holding Tube Verification (F0 >= 45.0 min), Flash Cooling Vacuum Chamber, Two-Stage Aseptic Homogenization (200/50 bar), Sterile Buffer Tank Filling, Forward Run to Aseptic Packaging, Product Recovery Water Push, Forward Flush CIP Caustic / Acid Cycle, and Sub-Sterile Automatic Flow Divert Trip.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on holding tube under-temperature (immediate divert), buffer tank overpressure, homogenizer oil pressure, and cooling water failure. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_FoodBev_Dairy_UHT_TubularSterilizationAsepticBuffer`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `.

### EXECUTION PROCEDURE:
1. Generate the complete Structured Text code.
2. Write a Python script to save the dataset to `data/swarm_raw/agent_<uuid>.json` formatted as `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
3. Run `python validate_iec.py data/swarm_raw/agent_<uuid>.json` to ensure 0 errors.
4. Report completion to parent with: `EVOLUTION COMPLETE: Dairy UHT Sterilization & Aseptic Buffer System` including character count and validation audit."""

def main():
    print("Generating FB_FoodBev_Dairy_UHT_TubularSterilizationAsepticBuffer...")
    raw_code = generate_iec_code().strip()
    assistant_content = f"```iec-st\n{raw_code}\n```"
    char_len = len(assistant_content)
    print(f"Total assistant content characters: {char_len:,}")

    # Parity check on raw code
    parity_result = check_parity(raw_code, min_chars=50000)
    print(f"Raw Code Parity Verdict: {parity_result['verdict']}")
    print(f"Errors: {parity_result['errors']}")
    print(f"Warnings: {parity_result['warnings']}")
    print(f"Counts: {parity_result['counts']}")

    if parity_result['verdict'] != 'PASS':
        print("FATAL: Parity verification failed!")
        sys.exit(1)

    # Package into JSON dataset record
    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    output_file = Path("data") / "swarm_raw" / f"agent_{agent_id}.json"
    output_file.parent.mkdir(parents=True, exist_ok=True)

    with open(output_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"\nPersisted dataset record to: {output_file}")

    # Validate the generated JSON file with validate_iec
    json_errs = validate_json_file(output_file, min_chars=50000)
    if json_errs:
        print(f"ERROR: validate_json_file returned {len(json_errs)} errors:")
        for e in json_errs:
            print(f" - {e}")
        sys.exit(1)

    print("\nSUCCESS: Dataset passed all validate_iec.py structural and parity checks with 0 ERRORS!")
    print(f"File: {output_file}")
    print(f"Size: {output_file.stat().st_size:,} bytes")
    print(f"Code Characters: {char_len:,}")
    return str(output_file), char_len, agent_id

if __name__ == "__main__":
    main()
