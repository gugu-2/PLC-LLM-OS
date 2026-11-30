# Script to save dataset and validate it
import os, sys, json, uuid
sys.path.append(".")
from scratch.test_assemble import assemble
from validate_iec import validate_json_file

def save_and_validate():
    code_text = assemble()
    code_block = f"```iec-st\n{code_text}\n```"
    
    prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### DOMAIN ASSIGNMENT:
- Sector: Automotive & Commercial Vehicles (Automated Body-in-White Coating & Paint Shop)
- Target System: Continuous Cathodic Electrodeposition (KTL / CED / E-Coat) Immersion Tank (450 m3) with Multi-Zone DC Rectifier Thyristor Voltage Profiling, Dynamic Anolyte Dialysis Cell Conductivity Regulation, and 4-Stage Ultrafiltration Permeate Cascade Rinse.
- Target Function Block Name: FB_Automotive_PaintShop_CathodicElectrodeposition_KTL

### MATHEMATICAL & ARCHITECTURAL SPECIFICATIONS (V7 MAX-PERSONA):
1. **Length Requirement**: Write an EXHAUSTIVE, production-grade Function Block of 75,000 to 110,000+ characters. Zero summaries, zero placeholders, zero `// ... rest of code`. Every matrix, equation, and state transition MUST be fully unrolled and written out.
2. **First-Principles Discrete State-Space Model**:
   - 4x4 state-space matrices ($A, B, C, D$) explicitly multiplied: $x[k+1] = A \cdot x[k] + B \cdot u[k]$, $y[k] = C \cdot x[k] + D \cdot u[k]$.
   - State vector: Immersion zone film electrical resistance ($x_1$ [Ohm*m2]), deposited film thickness ($x_2$ [um]), anolyte cell conductivity ($x_3$ [uS/cm]), and bath temperature ($x_4$ [deg C]).
   - Electrochemical deposition kinetics: Faraday's law of electrolysis ($m = \frac{M \cdot I \cdot t}{z \cdot F}$), dynamic film resistance growth $R(t)$, and throwing power in deep body cavities (rocker panels, A-pillars).
3. **Receding-Horizon Model Predictive Control (MPC)**:
   - Prediction horizon $N \ge 5$ with quadratic cost matrices $Q, R, P$.
   - Forward state trajectory unrolled, backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with thyristor rectifier voltage ramp slew rate limiting (0 to 380 V DC) to prevent film rupture / pinholing.
4. **2oo3 Triple Modular Redundancy (TMR) Sensor Voting**:
   - 3 glass electrode pH sensors, 3 toroidal inductive conductivity sensors, and 3 4-wire Pt100 RTD immersion bath temperature sensors.
   - Pairwise discrepancy monitors with discrepancy timers, bumpless degradation (Triplex -> Duplex -> Simplex -> Safe Trip).
5. **12-14 Stage PackML Finite State Machine (FSM)**:
   - Unrolled `CASE State OF ... END_CASE` handling Body Entry Pitch Sync, Conveyor Dip Ramp Down, Soft-Start Rectifier Zone 1 (Entry), Zone 2 High-Voltage Throwing Power, Zone 3 Final Build (350 V), Voltage Ramp Down, Lift Out Drainage Tilt, UF Permeate Cascade Spray 1, UF Permeate Spray 2, Deionized Water Final Rinse, Sludge Sedimentation Circulation, Dialysis Acid Dosing Flush, and Emergency Rectifier Arc/Short Trip.
6. **ISA-18.2 Multi-Tier Alarms & 32-Bit Bit-Packed Words**:
   - HH, H, L, LL trips with deadband hysteresis on rectifier overcurrent, bath temperature, pH drift, anolyte flow failure, rupture voltage proximity, and pump pressure. Bit-packed `dwStatusWord`, `dwAlarmWord1`, `dwAlarmWord2`.
7. **Control Structure Parity**:
   - STRICT control parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
   - First line: `FUNCTION_BLOCK FB_Automotive_PaintShop_CathodicElectrodeposition_KTL`, Last line: `END_FUNCTION_BLOCK`.
   - Wrapped in triple backticks: ` ```iec-st `."""

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": code_block}
        ]
    }
    
    agent_id = uuid.uuid4().hex[:8]
    output_filename = f"data/swarm_raw/agent_{agent_id}.json"
    
    with open(output_filename, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"Dataset successfully saved to {output_filename}")
    print(f"Assistant code character count: {len(code_text)}")
    print(f"Total JSON file size: {os.path.getsize(output_filename)} bytes")
    
    # Run validation
    errs = validate_json_file(output_filename, min_chars=50000)
    if errs:
        print("VALIDATION ERRORS:")
        for e in errs:
            print(" -", e)
        sys.exit(1)
    else:
        print("ALL VALIDATION CHECKS PASSED WITH 0 ERRORS!")
        return output_filename, agent_id, len(code_text)

if __name__ == "__main__":
    save_and_validate()
