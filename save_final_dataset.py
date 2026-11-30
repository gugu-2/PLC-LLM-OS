# save_final_dataset.py
import json
import uuid
import os
from generate_cnc_dataset import build_st_code

prompt = """You are part of the Lumina AI Cloud Swarm generating synthetic IEC 61131-3 training data.
You possess the expertise of a 75+ years experienced Principal Automation Fellow & Cyber-Physical Systems Chair writing world-class, ultra-complex, mathematically rigorous, and structurally flawless code. Your logic must include advanced discrete state-space matrices, Model Predictive Control (MPC) quadratic cost approximations, 2oo3 Triple Modular Redundant (TMR) voting with discrepancy timers, ISA-18.2 multi-tiered alarm matrices, and multi-stage finite state machines. Output the most elite, realistic IEC 61131-3 Structured Text imaginable.

**Your assigned domain is: Precision Mechanical Tooling & CNC Machining - 5-Axis Gantry High-Speed Machining Center with Real-Time Spindle Thermal Growth Compensation & Non-Contact Laser Tool Wear Observer**

Task: Implement the production-grade Function Block `FB_Machining_5AxisCNC_ThermalExpansionToolWearObserver` governing:
1. 4x4 Discrete State-Space Matrices (A, B, C, D) for multi-point spindle cartridge thermal growth estimation and Z-axis active offset injection: x_{k+1} = A*x_k + B*u_k.
2. Receding-horizon MPC quadratic cost approximation for feedrate adaptive override, cutting force chatter suppression, and spindle motor load leveling.
3. 2oo3 Triple Modular Redundancy (TMR) voting logic on spindle front/rear ceramic bearing temperature sensors with discrepancy timers.
4. ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 2.0 deg C / 5.0 um deadband hysteresis).
5. 12-stage PackML FSM (TOOL_CALL, LASER_CALIBRATE, THERMAL_PROBE_READ, CUT_ROUGHING, ACTIVE_OFFSET_COMPENSATE, CUT_FINISHING, CHATTER_DETECT, TOOL_WEAR_UPDATE, RETRACT, CLEAN_CHIP, etc.).

Ensure exhaustive implementation with zero placeholders, full mathematical expansions, and complete variable declarations."""

st_code = build_st_code().strip()
assistant_content = f"```iec-st\n{st_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
output_filename = f"data/swarm_raw/agent_{agent_id}.json"

os.makedirs("data/swarm_raw", exist_ok=True)
with open(output_filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"SAVED_FILE:{output_filename}")
print(f"ST_CODE_CHARS:{len(st_code)}")
print(f"ASSISTANT_CONTENT_CHARS:{len(assistant_content)}")
