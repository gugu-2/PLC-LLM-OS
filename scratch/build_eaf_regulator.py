# scratch/build_eaf_regulator.py
"""
Lumina IEC 61131-3 Synthetic Data Generator
Domain: Mechanical Engineering & Heavy Metallurgy (Electric Arc Steelmaking)
Target System: 160-Ton AC Electric Arc Furnace (140 MVA transformer) with 3-Phase Dynamic Graphite Electrode
               Hydraulic Mast Positioning Regulation, Real-Time High-Frequency Arc Impedance Observer (Z_arc = V_arc / I_arc),
               Fast Flicker / Total Harmonic Distortion (THD) Current Resonance Suppression, and Acoustic Emission /
               Optical Pyrometer Foamy Slag Height & Basicity Estimator.
Target Block: FB_Metallurgy_EAF_3PhaseElectrodeImpedanceRegulator
Volume Target: 200,000 to 350,000+ characters of strictly compliant IEC 61131-3 Structured Text.
"""

import os
import sys
import json
import uuid
import subprocess

# Ensure current directory is in sys.path
sys.path.append(os.path.abspath("."))

import scratch.eaf_part1_header_io as p1
import scratch.eaf_part2_tmr_and_observer as p2
import scratch.eaf_part3_mpc_fsm_alarms as p3

def assemble_eaf_code():
    l1 = p1.get_part1_lines()
    l2 = p2.get_part2_lines()
    l3 = p3.get_part3_lines()
    return "\n".join(l1 + l2 + l3)

def build_dataset_and_save():
    iec_st_code = assemble_eaf_code()
    char_count = len(iec_st_code)
    print(f"Generated IEC-ST Function Block Length: {char_count:,} characters")

    user_prompt = """# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Mechanical Engineering & Heavy Metallurgy (Electric Arc Steelmaking)
- **Target System**: 160-Ton AC Electric Arc Furnace (EAF, 140 MVA furnace transformer) with 3-Phase Dynamic Graphite Electrode Hydraulic Mast Positioning Regulation, Real-Time High-Frequency Arc Impedance Observer ($Z_{arc} = V_{arc} / I_{arc}$), Fast Flicker / Total Harmonic Distortion (THD) Current Resonance Suppression, and Acoustic Emission / Optical Pyrometer Foamy Slag Height & Basicity Estimator
- **Target Function Block**: `FB_Metallurgy_EAF_3PhaseElectrodeImpedanceRegulator`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[kA]`, `[V]`, `[Ohm]`, `[mOhm]`, `[MW]`, `[MVAR]`, `[mm]`, `[m/s]`, `[bar]`, `[deg C]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 sensor triads (Rogowski Coil Arc Current Sensors, Secondary Busbar Voltage Dividers, Hydraulic Mast Cylinder LVDT Position Encoders, Water-Cooled Roof Panel Heat Flux RTDs) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Cassie-Mayr non-linear dynamic electric arc plasma conductance differential equation, scrap cave-in sudden short-circuit / open-circuit arc extinction observer, and acoustic resonance frequency spectral decomposition of foamy slag bubble expansion.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical hydraulic proportional servo valve flow clamping and electrode mast acceleration slew rate limiting ($d^2z/dt^2 \le 4.5$ m/s2).
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Scrap Basket Charge Infeed Verify, Roof Swing & Delta Closure Lock, Transformer Tap-Changer Setting Selection, Soft-Arc Ignition Scratch Boring Pass, Main Meltdown Full-Power Boredown (85 MW), Foamy Slag Carbon/Oxygen Lance Dynamic Injection, Refining Desulfurization & Deoxidation Hold, Temperature & Chemistry Celox Sampler Handshake, EBT (Eccentric Bottom Tapping) Tilt Preparation, Slag Door Deslagging, Roof Swing Refractory Gun Maintenance, and Category 4 PL e Scrap Cave-In Fast Electrode Lift Trip (< 18 ms).
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on transformer secondary overcurrent (> 65 kA), delta roof panel cooling water boiling burnout, hydraulic mast pressure loss, harmonic flicker voltage distortion, and electrode breakage mechanical strain trip.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel vacuum circuit breaker (VCB) fast trip interlocks, furnace tilt hydraulic safety lock valves, and high-voltage substation perimeter interlock keys.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`."""

    assistant_content = f"```iec-st\n{iec_st_code}\n```"

    record = {
        "instruction": "Synthesize an ultra-dense, mathematically complete, production-grade IEC 61131-3 Function Block dataset for Mechanical Engineering & Heavy Metallurgy (Electric Arc Steelmaking): 160-Ton AC Electric Arc Furnace with 3-Phase Dynamic Graphite Electrode Hydraulic Mast Positioning Regulation, Real-Time High-Frequency Arc Impedance Observer, Fast Flicker/THD Resonance Suppression, and Acoustic/Optical Foamy Slag Height & Basicity Estimator.",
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
    cmd = [sys.executable, "validate_iec.py", filename]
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
