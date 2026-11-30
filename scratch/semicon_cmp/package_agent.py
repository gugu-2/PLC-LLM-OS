"""
scratch/semicon_cmp/package_agent.py
Packages the assembled Structured Text Function Block into data/swarm_raw/agent_<uuid>.json
and verifies it using validate_iec.py.
"""

import json
import uuid
import sys
from pathlib import Path

# Add repo root to sys.path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent.parent))
from validate_iec import validate_json_file

def package():
    prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and semiconductor wafer manufacturing automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Semiconductor & Electronics (300mm Silicon Wafer Chemical Mechanical Planarization)
- **Target Asset**: 300mm Silicon Wafer Chemical Mechanical Planarization (CMP) Polishing Station (Multi-Zone Carrier Head with 5-Zone Membrane Backpressure Regulators, Platen Rotary Direct-Drive with Slurry Flow & Temperature Balancing, Real-Time In-Situ Eddy Current & Optical Reflectometry Film Thickness Endpoint Detection, Diamond Conditioner Arm Dynamic Oscillation & Pad Wear Profiling, and ISO 13849-1 Cat 4 PL e Safety Interlocks).
- **Target Function Block**: `FB_Semiconductor_CMP_MultiZone_EddyCurrentEndpoint`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Semiconductor_CMP_MultiZone_EddyCurrentEndpoint`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[kPa]`, `[hPa]`, `[rpm]`, `[nm]`, `[A/min]`, `[mL/min]`, `[deg C]`, `[N]`, `[um]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-wafer SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/semicon_cmp/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

    st_path = Path("scratch/semicon_cmp/test_cmp.st")
    with open(st_path, "r", encoding="utf-8") as f:
        st_code = f.read()

    # Wrap inside ```iec-st and ```
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    # Save to data/swarm_raw/agent_<uuid>.json
    data_dir = Path("data/swarm_raw")
    data_dir.mkdir(parents=True, exist_ok=True)
    
    agent_id = uuid.uuid4().hex[:8]
    out_file = data_dir / f"agent_{agent_id}.json"
    
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"Dataset saved to: {out_file}")
    print(f"Assistant code character length: {len(assistant_content):,}")
    print(f"Raw Structured Text length:      {len(st_code):,}")
    
    # Validate the generated json file
    errors = validate_json_file(out_file, min_chars=350000, max_chars=480000)
    if errors:
        print("VALIDATION FAILED on JSON:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    else:
        print("JSON VALIDATION PASSED 100% PERFECTLY!")
        return str(out_file), agent_id, len(st_code)

if __name__ == "__main__":
    package()
