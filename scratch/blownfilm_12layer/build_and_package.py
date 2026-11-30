import sys, os, json, uuid
sys.path.append(os.path.abspath('.'))
sys.path.append(os.path.abspath('scratch/blownfilm_12layer'))
from validate_iec import check_parity, validate_json_file
import p1_vars, p2_tmr_2oo3, p3_state_space, p4_mpc, p5_packml_fsm, p6_alarms_safety_telemetry

def main():
    print("Assembling IEC 61131-3 Structured Text for FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff...")
    parts = [
        p1_vars.generate_p1_vars(),
        p2_tmr_2oo3.generate_p2_tmr_2oo3(),
        p3_state_space.generate_p3_state_space(),
        p4_mpc.generate_p4_mpc(),
        p5_packml_fsm.generate_p5_packml_fsm(),
        p6_alarms_safety_telemetry.generate_p6_alarms_safety_telemetry()
    ]
    full_st = '\n\n'.join(parts)
    st_len = len(full_st)
    print(f"Total Structured Text character count: {st_len:,} chars")

    # Save raw ST
    st_path = "scratch/blownfilm_12layer/FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff.st"
    with open(st_path, "w", encoding="utf-8") as f:
        f.write(full_st)
    print(f"Saved raw ST to {st_path}")

    # Validate ST parity
    print("Running check_parity on raw ST...")
    parity_res = check_parity(full_st, min_chars=350_000, max_chars=480_000)
    print(f"Parity Verdict: {parity_res['verdict']}")
    print(f"Errors: {parity_res['errors']}")
    print(f"Warnings: {parity_res['warnings']}")
    print(f"Counts: {parity_res['counts']}")
    if parity_res['verdict'] != 'PASS':
        sys.exit(1)

    # Package into JSON
    prompt = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and high-barrier blown film extrusion automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Plastics & Polymer Processing (12-Layer Barrier Blown Film Co-Extrusion)
- **Target Asset**: 12-Layer High-Barrier Blown Film Co-Extrusion Line (Internal Bubble Cooling IBC Dynamic Ultrasonic Cage Airflow Balancing, 12-Extruder Loss-in-Weight Continuous Gravimetric Dosing, Non-Contact Capacitive / Gamma Gauge Scanner with Multi-Zone Auto-Profile Cooling Ring, and 360-Degree Oscillating Reversing Haul-Off with Dynamic Web Tension Balancing).
- **Target Function Block**: `FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[um]`, `[mm]`, `[m/min]`, `[bar]`, `[deg C]`, `[kg/h]`, `[mbar]`, `[N]`, `[rpm]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-roll SPC $C_{pk}$ buffers.
6. Execution Workflow: Build modular generation scripts in `scratch/blownfilm_12layer/`, assemble the full `.st` file, validate with `python validate_iec.py <file> --min-chars 350000 --max-chars 480000`, package into `data/swarm_raw/agent_<uuid>.json` (with conversational `messages` format: user prompt and assistant code), and validate the JSON.
7. CRITICAL: Do NOT upload or push to GitHub (local save only). Report completion when done."""

    code_content = f"```iec-st\n{full_st}\n```"
    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": code_content}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    json_path = f"data/swarm_raw/agent_{agent_id}.json"
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    print(f"Saved dataset JSON to {json_path} (size: {os.path.getsize(json_path):,} bytes)")

    # Validate JSON
    print(f"Running validate_json_file on {json_path}...")
    json_errors = validate_json_file(json_path, min_chars=350_000, max_chars=480_000)
    print(f"JSON Validation Errors: {json_errors}")
    if json_errors:
        print("FAIL: JSON validation encountered errors!")
        sys.exit(1)

    print("\n========================================================")
    print("ALL VALIDATION CHECKS PASSED PERFECTLY!")
    print(f"Asset: 12-Layer Barrier Blown Film Line FB_Plastics_BlownFilm_12Layer_IBC_OscillatingHaulOff")
    print(f"Character Count: {st_len:,}")
    print(f"Token Count (est): ~{st_len // 4:,}")
    print(f"JSON File: {json_path}")
    print(f"Agent ID: {agent_id}")
    print("========================================================")

if __name__ == "__main__":
    main()
