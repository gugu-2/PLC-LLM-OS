# -*- coding: utf-8 -*-
"""
assemble_lyo.py — Assembles the complete FB_Pharma_Lyophilization_SublimationChamberVacuum,
validates syntax, verifies parity, and saves to data/swarm_raw/agent_<uuid>.json
"""

import os
import sys
import json
import uuid
from pathlib import Path

# Add scratch to sys.path
sys.path.insert(0, str(Path(__file__).parent))

from lyo_header_io import get_header_io
from lyo_phase0_1 import get_phase0_1
from lyo_phase2_3 import get_phase2_3
from lyo_phase4 import get_phase4
from lyo_phase5_6 import get_phase5_6

def assemble():
    code_body = []
    code_body.append(get_header_io().strip())
    code_body.append(get_phase0_1().strip())
    code_body.append(get_phase2_3().strip())
    code_body.append(get_phase4().strip())
    code_body.append(get_phase5_6().strip())
    
    full_st_code = "\n\n".join(code_body) + "\n"
    
    print("Full Structured Text character count:", len(full_st_code))
    print("Full Structured Text line count:", len(full_st_code.splitlines()))
    
    # Verify parity using validate_iec check_parity
    sys.path.insert(0, str(Path(__file__).parent.parent))
    from validate_iec import check_parity
    
    res = check_parity(full_st_code, min_chars=50000, max_chars=700000)
    print("\nParity verification results:")
    print("Verdict:", res["verdict"])
    print("Counts:", res["counts"])
    if res["errors"]:
        print("ERRORS:")
        for e in res["errors"]:
            print(" -", e)
        return None
    if res["warnings"]:
        print("WARNINGS:")
        for w in res["warnings"]:
            print(" -", w)
            
    # Wrap in ```iec-st
    formatted_assistant_content = f"```iec-st\n{full_st_code}```"
    
    user_prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Food, Beverage & Biopharmaceutical Processing (Sterile Injectables & Vaccine Manufacturing)
- Target System: Industrial Production-Scale Biopharmaceutical Freeze Dryer (Lyophilizer, 45 m2 Shelf Area) with Dynamic Pirani vs. Capacitance Manometer Sublimation End-Point Detection, Silicone Thermal Oil Cascade Shelf Temperature Profiling, and Chamber Vacuum Pirani/Capacitance Ratio Control.
- Target Function Block Name: FB_Pharma_Lyophilization_SublimationChamberVacuum

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Chamber absolute vacuum pressure ($x_1$ [ubar]), shelf heat transfer silicone oil inlet temperature ($x_2$ [deg C]), product ice core temperature ($x_3$ [deg C]), and condenser coil surface ice sublimation load ($x_4$ [kg]).
   - Sublimation physics: Sublimation mass transfer rate through porous cake dry layer ($dm/dt = A_{vial} \cdot \\frac{P_{sub} - P_{ch}}{R_p}$), dynamic product cake resistance $R_p(L_{dry})$, and thermal heat flux from shelf through vial base.
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \\ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\\lambda_k$), projected gradient descent (PGD) with proportional nitrogen micro-bleed dosing valve and electric shelf heating/chilling thermal expansion valve slew rate limiting.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 MKS Baratron capacitance manometers, 3 thermal conductivity Pirani gauges, and 3 4-wire Pt100 product vial RTD thermocouples.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Clean-In-Place (CIP), Steam-In-Place (SIP) 121 C Sterilization, Automatic Leak Rate Vacuum Rise Test, Sterile Vial Loading, Freezing Thermal Soak (-45 C), Ice Annealing Step, Primary Drying Vacuum Evacuation, Controlled Micro-Bleed Pressure Control, Sublimation End-Point Onset (Pirani/Capacitance convergence ratio < 1.05), Secondary Drying Desorption Ramp (+25 C), Hydraulic Shelf Stoppering (Vial Sealing), Chamber Aeration with Sterile Nitrogen, and Vial Unloading.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on chamber pressure overshoot, product collapse temperature risk ($T > T_c$), condenser refrigeration high-pressure trip, leak test failure, and oil circuit differential pressure. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Pharma_Lyophilization_SublimationChamberVacuum`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `.

### EXECUTION PROCEDURE:
1. Generate the complete Structured Text code.
2. Write a Python script to save the dataset to `data/swarm_raw/agent_<uuid>.json` formatted as `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
3. Run `python validate_iec.py data/swarm_raw/agent_<uuid>.json` to ensure 0 errors.
4. Report completion to parent with: `EVOLUTION COMPLETE: Pharmaceutical Lyophilization Chamber Control` including character count and validation audit."""

    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": formatted_assistant_content}
        ]
    }
    
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"\nSuccessfully written dataset to {output_filename}")
    return output_filename

if __name__ == "__main__":
    out_file = assemble()
    if out_file:
        print(f"Done: {out_file}")
    else:
        print("Assembly failed due to parity errors.")
