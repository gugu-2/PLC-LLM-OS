"""
package_json.py — Package FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding
into data/swarm_raw/agent_<uuid>.json and run final JSON validation.
"""

import json
import uuid
from pathlib import Path

def main():
    st_path = Path("scratch/hairpin_stator/FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding.st")
    st_code = st_path.read_text(encoding="utf-8")

    prompt = """# MISSION: GENERATE MASSIVE 350,000 - 480,000 CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (EV Drive Motor Stator Hairpin Laser Stripping & Winding Cell)
- **Target System**: Automated EV Traction Motor Stator Hairpin 3D CNC Forming, Laser Insulation Stripping & Automated Winding Insertion Station (Dual-Head Scanning CO2/Fiber Laser Insulation Ablation < 50 ms/pin, Multi-Axis Servo Wire Forming & 3D Crowning Bending Mandrels, High-Force 48-Slot Dual-Stage Axial Stator Basket Insertion Press 80 kN, Laser Triangulation Weld Seam Alignment & Pin Gap Observer, and ISO 13849-1 Cat 4 PL e Dual Safety Zone Interlocks).
- **Target Function Block**: `FB_Automotive_EV_Motor_HairpinStator_LaserStripping_Winding`
- **MANDATORY VOLUME**: **350,000 to 480,000 characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES
1. **VAR Declarations**: Strongly typed inputs, outputs, and internal matrices with bracketed SI units `[bar]`, `[kN]`, `[mm]`, `[um]`, `[deg]`, `[W]`, `[deg C]`, `[ms]`, `[%]`, `[V]`, `[N]`, `[Nm]`, `[m3/h]`, `[l/min]`, `[Pa]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 6 critical sensor triads (80 kN Insertion Press Load Cells, Dual-Head Laser Power Monitors, 405nm Triangulation Pin-Tip Z-Height Profilers, Cross-Jet Assist Gas Pressure Transmitters, 3D Crowning Mandrel Encoders, Laser Head Cooling Loop RTDs) with pairwise discrepancy timers and bumpless 2oo2/1oo1 degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrices (A, B, C, D, L) with explicit Luenberger/Kalman innovation update, temperature-compensated copper wire springback model, dual-head CO2/Fiber laser fluence calculation, and 48-slot insertion contact stiffness dF/dz estimation.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon N=8, unrolled forward state prediction, quadratic cost weights (Q, R, R_du, P) + physical force/thermal constraint barriers, backward co-state adjoint recursion, 2-sweep Projected Gradient Descent (PGD), box projection, and slew-rate clamping.
5. **Phase 4: 17-State Deterministic PackML FSM**: Full ISA-TR88.00.02 PackML state machine (0..17) with an 18-step Execute production sub-sequencer covering stator RFID/liner check, wire tensioning, 3D CNC crowning, <50 ms/pin CO2+Fiber laser ablation, 405nm triangulation inspection, 48-slot x 8-layer basket indexing, 80 kN dual-stage insertion press, and SPC commit.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: 24 process channels with HH, H, L, LL limits, deadband hysteresis, ON/OFF debounce timers, state-based shelving masks, latching, and first-out root-cause identification.
7. **Phase 6: Safety SIS / SIF ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel E-Stop, Class 4 laser enclosure & dual beam shutter proofing, 80 kN press Type 4 AOPD light curtains & two-hand/STO, fume extraction safe interlock, rotary basket lock pin & SOS, EDM contactor proofing, and hard safe-state gating.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry & SPC**: `dwStatusWord_1`, `dwStatusWord_2`, `dwAlarmWord_1`, `dwAlarmWord_2`, `dwSafetyDiagWord`, rolling 50-stator Cpk engine across 6 CTQ metrics, and overall OEE calculation."""

    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset to: {out_file}")
    print(f"Raw ST char count: {len(st_code):,}")
    print(f"JSON file size   : {out_file.stat().st_size:,} bytes")

if __name__ == "__main__":
    main()
