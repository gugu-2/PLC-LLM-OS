import json
import uuid
import os
import subprocess
import build_monoblock_full

prompt = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

### ASSIGNED COMMERCIAL INDUSTRIAL DOMAIN:
- Sector: High-Speed Packaging & Material Handling
- Specific System: High-Speed Rotary Multi-Head Spindle Liquid Fill-and-Seal Monoblock (36,000 bph) with Coriolis Mass-Flow Dynamic Metering & Screw Capper Servo Synchronizer
- Target Function Block: `FB_Packaging_LiquidMonoblock_RotaryFillAndSeal`

### MANDATORY TECHNICAL REQUIREMENTS:
1. **Mathematical Rigor**:
   - 4x4 Discrete State-Space Matrices (A, B, C, D) for rotary carousel electronic cam synchronization, Coriolis mass flow rate dosing valve dynamics, capping spindle servo torque/angle profile, and bottle conveyor pitch synchronization: x_{k+1} = A*x_k + B*u_k.
   - Receding-horizon MPC quadratic cost approximation for dynamic mass fill error minimization, capping slip torque regulation, and product frothing splash prevention.
   - 2oo3 Triple Modular Redundancy (TMR) voting logic on filling manifold header pressure transducers with discrepancy timers.
   - ISA-18.2 multi-tiered alarm management (HH, H, L, LL with 0.1 bar / 0.5 g deadband hysteresis).
   - 12-stage PackML FSM (TURRET_HOMING, BOTTLE_INFEED_SPACING, TARE_WEIGHT_CALIBRATE, FAST_MASS_FILL, TRICKLE_DRIBBLE_FILL, SNIFT_PULSE, CAPPING_CHUCK_ENGAGE, TORQUE_RAMP_TIGHTEN, VISION_CAP_SKEW_INSPECT, DISCHARGE_DIVERT, CIP_FLUSH, CYCLE_COMPLETE, etc.).
2. **SI Physical Units**:
   - Bracketed engineering units on all analog variables: `[bar]`, `[g]`, `[g/s]`, `[Nm]`, `[deg]`, `[rpm]`, `[ms]`, `[%]`.
3. **Parity & Syntax**:
   - 100% exact parity: Every IF has END_IF;, every CASE has END_CASE;, every FOR has END_FOR;.
   - First line: `FUNCTION_BLOCK FB_Packaging_LiquidMonoblock_RotaryFillAndSeal`
   - Last line: `END_FUNCTION_BLOCK`
   - Triple backticks with `iec-st`: ```iec-st
4. **Length**:
   - Target exhaustive industrial code: 45,000 to 80,000+ characters. Zero truncation, zero placeholders.
5. **Execution & Persistence**:
   - Generate the code, construct the dataset JSON object with `messages: [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]`.
   - Save to `data/swarm_raw/agent_<uuid>.json` using Python in `run_command`.
   - Validate with `python validate_iec.py <filename>`. Ensure 0 errors.
   - Report completion with exact filename, character count, and parity validation status."""

st_code = build_monoblock_full.assemble_code()
assistant_content = f"```iec-st\n{st_code}\n```"

record = {
    "messages": [
        {"role": "user", "content": prompt},
        {"role": "assistant", "content": assistant_content}
    ]
}

os.makedirs("data/swarm_raw", exist_ok=True)
agent_uuid = uuid.uuid4().hex[:8]
filename = f"data/swarm_raw/agent_{agent_uuid}.json"

with open(filename, "w", encoding="utf-8") as f:
    json.dump(record, f, ensure_ascii=False, indent=2)

print(f"SUCCESS: Saved record to {filename}")
print(f"ST Code Character Count: {len(st_code):,}")
print(f"Total Assistant Content Length: {len(assistant_content):,}")
print(f"File Size on Disk: {os.path.getsize(filename):,} bytes")

# Trigger validation
cmd = f"python validate_iec.py {filename}"
print(f"Running validation: {cmd}")
res = subprocess.run(cmd, shell=True, capture_output=True, text=True)
print("STDOUT:", res.stdout)
print("STDERR:", res.stderr)
print("Return Code:", res.returncode)
