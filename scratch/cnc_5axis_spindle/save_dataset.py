"""
scratch/cnc_5axis_spindle/save_dataset.py
Formats the assembled ST code into the production JSON record and saves to data/swarm_raw/agent_<uuid>.json.
Runs validation with validate_iec.py.
"""
import os, sys, json, uuid
sys.path.insert(0, os.getcwd())

from scratch.cnc_5axis_spindle.assemble import assemble_full_fb
from validate_iec import check_parity, validate_json_file

def save_dataset():
    st_code = assemble_full_fb()
    char_count = len(st_code)
    print(f"Structured Text raw characters: {char_count:,}")
    
    # Run parity verification
    parity_res = check_parity(st_code, min_chars=350000, max_chars=480000)
    print("Parity verification result:", parity_res["verdict"])
    if parity_res["verdict"] != "PASS":
        print("Parity errors:", parity_res["errors"])
        sys.exit(1)
        
    print("Counts:")
    for k, v in parity_res["counts"].items():
        print(f"  {k}: {v}")
        
    user_prompt = (
        "Generate an ultra-exhaustive, mathematically complete, production-grade IEC 61131-3 Structured Text FUNCTION_BLOCK "
        "named FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation for a 5-Axis Gantry High-Speed Machining Center "
        "milling monolithic aerospace titanium Ti-6Al-4V airframe components. The controller must strictly implement:\n"
        "1. Minimum 350 strongly typed variables across VAR_INPUT, VAR_OUTPUT, and VAR with explicit bracketed engineering units "
        "([um], [mm], [deg], [deg C], [rpm], [Nm], [N], [mm/min], [Hz], [bar], [g], [%]).\n"
        "2. Multi-channel 2oo3 Triple Modular Redundancy (TMR) voting across 20 sensor triads (linear optical scales X/Y1/Y2/Z, "
        "rotary encoders A/C, spindle fiber-optic FBG temperature triads, bearing vibration accelerometers, drawbar clamping force sensors, "
        "chiller refrigeration pressures, cutting torque transducers, pneumatic purge pressure) with pairwise discrepancy qualification "
        "debounce timers, latched channel health, and bumpless slew-rate limiting.\n"
        "3. First-principles 8x8 discrete cyber-physical state-space observer with unrolled A(8x8), B(8x4), C(4x8), D(4x4), and "
        "Kalman observer gain L(8x4), integrating multi-point spindle fiber-optic thermal growth compensation (< 1.0 um), "
        "5-node lumped thermal network, Kienzle cutting force mechanics, Altintas-Budak regenerative chatter stability lobes, "
        "Kramer-Usui flank wear mechanics, and piezoelectric fast-tool deflection cancellation.\n"
        "4. Model Predictive Control (MPC) with unrolled N=8 receding horizon, forward state prediction, backward adjoint costate recursion, "
        "and Projected Gradient Descent (PGD) with actuator box constraints and slew rate limits.\n"
        "5. 17-state deterministic PackML finite state machine with 12 fully unrolled aerospace monolithic machining subphases in EXECUTE, "
        "integrating 5-axis kinematic RTCP (Rotation Tool Center Point) dynamic geometric vector transformations and laser tool setter / touch probe handshakes.\n"
        "6. ANSI/ISA-18.2 multi-tier process alarms with deadband hysteresis and debounce qualification across 32 distinct trip points.\n"
        "7. ISO 13849-1 Category 4 Performance Level e / SIL 3 Safety Instrumented Functions (SIF 1 to 8) with dual-channel cross-monitoring, "
        "Safe Operational Stop (SOS), Safe Limited Speed (SLS), Safe Stop 1 (SS1), Safe Torque Off (STO), and Safe Brake Test (SBT).\n"
        "8. 32-bit bit-packed industrial telemetry registers, hybrid ceramic bearing defect frequency monitoring (BPFO, BPFI, BSF, FTF), "
        "rolling 50-part Statistical Process Control (SPC) Gaussian capability analytics (Cp, Cpk), and ISO 22400 OEE engine."
    )
    
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "domain": "heavy_machinery",
        "subdomain": "5axis_cnc_machining",
        "system": "FB_Machinery_5AxisCNC_ActiveThermalSpindleCompensation",
        "char_count": char_count,
        "verification": parity_res,
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    # Generate unique 8-character hex uuid
    uid = uuid.uuid4().hex[:8]
    json_path = f"data/swarm_raw/agent_{uid}.json"
    while os.path.exists(json_path):
        uid = uuid.uuid4().hex[:8]
        json_path = f"data/swarm_raw/agent_{uid}.json"
        
    os.makedirs("data/swarm_raw", exist_ok=True)
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
        
    print(f"Successfully saved dataset to {json_path}")
    print(f"File size on disk: {os.path.getsize(json_path):,} bytes")
    
    # Run validate_json_file
    json_errs = validate_json_file(json_path, min_chars=350000, max_chars=480000)
    if json_errs:
        print("JSON validation FAILED:", json_errs)
        sys.exit(1)
    else:
        print("JSON validation PASSED PERFECTLY with 0 errors!")
        
    return uid, json_path, char_count, parity_res

if __name__ == "__main__":
    save_dataset()
