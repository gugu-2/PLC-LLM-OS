#!/usr/bin/env python3
import sys
import os
import json
import uuid

# Ensure root directory is on sys.path
sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..")))
from scripts.build_injection_molding import build_code

prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: Plastics & Polymer Processing
- Specific System: 1,200-Ton All-Electric Multi-Cavity Injection Molding Machine with Cavity Pressure V/P Transfer & Dynamic Mold Core Pulling
- Target Function Block: `FB_Plastics_InjectionMolding_CavityPressureVPOvershoot`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for melt front velocity propagation, screw position, and melt compression: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for velocity-to-pressure (V/P) transfer switchover and multi-step pack/hold pressure profiles.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on piezoelectric mold cavity pressure sensors with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 2.0 bar / 1.0 mm deadband hysteresis).
   - 12-stage PackML FSM (CLAMP_LOCK, CORE_IN, INJECTION_VELOCITY, VP_TRANSFER, PACK_HOLD, SCREW_RECOVERY, DECOMPRESSION, COOLING, CLAMP_OPEN, EJECT, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[bar]`, `[mm]`, `[mm/s]`, `[deg C]`, `[kN]`, `[rpm]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Plastics_InjectionMolding_CavityPressureVPOvershoot`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 75,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

raw_code = build_code()
assistant_content = f"```iec-st\n{raw_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

agent_id = uuid.uuid4().hex[:8]
filename = f"data/swarm_raw/agent_{agent_id}.json"
with open(filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"SAVED_FILE:{filename}")
print(f"RAW_ST_CHARS:{len(raw_code)}")
print(f"ASSISTANT_CONTENT_CHARS:{len(assistant_content)}")
