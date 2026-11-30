# scratch/build_slab_caster.py
# -*- coding: utf-8 -*-
"""
Main Builder & Assembler for FB_Metallurgy_ContinuousCaster_DynamicSoftReductionSecondaryCooling
Generates strictly compliant IEC 61131-3 dataset and saves to data/swarm_raw/agent_<uuid>.json
"""

import os
import sys
import json
import uuid

# Ensure scratch directory is in python search path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from p1_header_var import get_header_and_var
from p2_phase1_tmr import get_phase1_tmr
from p3_phase2_state_space import get_phase2_state_space
from p4_phase3_mpc import get_phase3_mpc
from p5_phase4_fsm import get_phase4_fsm
from p6_phase5_alarms import get_phase5_alarms
from p7_phase6_safety import get_phase6_safety
from p8_phase7_telemetry import get_phase7_telemetry

PROMPT_TEXT = """# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Mechanical Engineering & Heavy Metallurgy (Primary Steel Continuous Casting)
- **Target System**: Heavy Slab Continuous Caster (250 mm x 2,000 mm steel slabs, 1.8 m/min casting speed) with Multi-Zone Secondary Spray Mist Air-Water Cooling (12 dynamic cooling zones), Electro-Hydraulic Dynamic Soft Reduction (DSR) Roll Gap Taper Adjustment, Solidification Metallurgical Shell Thickness Observer, and Core Final Solidification Point ($f_s = 1.0$) Liquid Crater End Tracking
- **Target Function Block**: `FB_Metallurgy_ContinuousCaster_DynamicSoftReductionSecondaryCooling`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[mm]`, `[mm/min]`, `[deg C]`, `[bar]`, `[l/min]`, `[m3/h]`, `[kN]`, `[ton]`, `[kW]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 distinct sensor triads (Strand Guide Roll Gap LVDTs, Segment Clamping Cylinder Pressure Transducers, Surface Optical Pyrometers, Secondary Cooling Water Header Flow Meters) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), 1D transient Enthalpy Stefan solidification problem in continuous cast steel ($k_{eff} \frac{\partial^2 T}{\partial z^2} = \rho c_p \frac{\partial T}{\partial t}$), metallurgical shell growth rate ($d_{shell} = K_{solid} \sqrt{t}$), steel high-temperature creep and roll bulging strain observer, and central segregation porosity index prediction.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical hydraulic roll gap screwdown speed clamping and secondary cooling air-mist valve slew rate limiting.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Tundish Pre-Heat & Dummy Bar Infeed, Mold Liquid Steel Level Laser Sync, Strand Withdrawal Soft-Start, Dynamic Air-Mist Secondary Cooling Activation, Metallurgical Shell Growth Solidification Ramp, Real-Time Crater End Soft Reduction Zone Indexing, Dynamic Segment Roll Gap Taper Profiling, Strand Flying Torch Cut-Off Handshake, Caster Speed Acceleration Optimization, Ladle Shroud Steel Grade Transition, Mold Powder Breakout Early Warning Response, and Hydraulic Emergency Roll Quick-Open (< 100 ms).
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on mold breakout thermocouple alarm, segment hydraulic overpressure (> 280 bar), secondary cooling water starvation, roll bearing high temperature, and slab surface undercooling crack risk.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel molten steel emergency shutoff gate cylinder, tundish slide gate dump interlock, and runout roller table safety zones.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`.

## MANDATORY IMPLEMENTATION METHOD
- Write a modular Python generator script in `scratch/build_slab_caster.py` that builds each phase as python code/strings and concatenates them into a massive block.
- Verify character count is between 200,000 and 350,000+ characters!
- Save to `data/swarm_raw/agent_<uuid>.json` matching schema:
  `{"messages": [{"role": "user", "content": prompt}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`
- Validate with `python validate_iec.py data/swarm_raw/agent_<uuid>.json`. Must PASS with 0 errors!
- Send completion message to parent when validated."""

def assemble_full_function_block():
    parts = [
        get_header_and_var(),
        get_phase1_tmr(),
        get_phase2_state_space(),
        get_phase3_mpc(),
        get_phase4_fsm(),
        get_phase5_alarms(),
        get_phase6_safety(),
        get_phase7_telemetry()
    ]
    return "\n".join(parts)

def build_and_save():
    print("Building full IEC 61131-3 Function Block...")
    raw_st = assemble_full_function_block().strip()
    
    char_count = len(raw_st)
    line_count = len(raw_st.splitlines())
    print(f"Generated raw ST character count: {char_count:,}")
    print(f"Generated raw ST line count     : {line_count:,}")
    
    if char_count < 200000:
        raise ValueError(f"Character count {char_count} is below 200,000 minimum!")
    if char_count > 600000:
        raise ValueError(f"Character count {char_count} exceeds 600,000 maximum!")

    code_content = f"```iec-st\n{raw_st}\n```"

    record = {
        "messages": [
            {"role": "user", "content": PROMPT_TEXT},
            {"role": "assistant", "content": code_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    output_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "data", "swarm_raw")
    os.makedirs(output_dir, exist_ok=True)
    out_file = os.path.join(output_dir, f"agent_{agent_id}.json")

    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, indent=2, ensure_ascii=False)

    print(f"Successfully saved dataset to: {out_file}")
    return out_file, agent_id, char_count, line_count

if __name__ == "__main__":
    out_file, agent_id, chars, lines = build_and_save()
