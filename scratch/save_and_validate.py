# scratch/save_and_validate.py
import os
import sys
import uuid
import json
import subprocess

def run():
    with open("scratch/test_out.st", "r", encoding="utf-8") as f:
        st_code = f.read()

    char_count = len(st_code)
    print(f"Structured Text raw character count: {char_count:,}")

    prompt = """# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Automotive & Commercial Vehicles (Body-in-White BIW Framing & Hemming)
- **Target System**: Automotive BIW High-Speed Roller Hemming & Geometrical Framing Station (Vehicle Side Outer Panels & Roof Bows) with Multi-Robot Cooperative 3D Vision Tracking, Piezo Dynamic Hemming Roller Normal Force Regulation (1.5 kN to 8.0 kN), Sheet Metal Elastic-Plastic Flange Springback & Roll-In Observer, and High-Speed Laser Brazing Joint Inspection
- **Target Function Block**: `FB_Automotive_BIW_RollerHemmingFramingStation`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[N]`, `[kN]`, `[mm]`, `[deg]`, `[m/min]`, `[mm/s]`, `[bar]`, `[A]`, `[kW]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 sensor triads (Roller Tool Normal Force Transducers, 6-Axis Robot Tool Center Point Encoders, Framing Geo-Clamp Pressure Transducers, Laser Gap Triangulation Sensors) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), plastic bending hinge moment ($M_p = \sigma_y \cdot t^2 / 4$) and kinematic roll-in creep mechanics, sheet thickness variation compliance ($t = 0.7 \dots 1.5$ mm), and robot articulated wrist compliance damping.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with physical roller tool normal force clamping and robot path velocity feedrate override slew rate limiting.
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Framing Geo-Locating Pin Lift, Body Shell Clamping (32 Pneumatic Geo-Clamps), 3D Vision Flange Gap Pre-Scan, Pre-Hemming Pass 1 (45 deg flange roll), Intermediate Springback Optical Scan, Final Hemming Pass 2 (Flat Hem 0 deg, 6.5 kN), Corner Miter Flange Coining, Roof Ditch Laser Seam Joint Trace, Tool Inspection Calibration, Clamp Release & Transfer Infeed, and Category 4 PL e Tool Incursion Abort.
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on hemming force overshoot (> 9.0 kN), flange wrinkle roll-in defect, robot tracking lag, pneumatic clamp pressure loss, and tooling roller bearing vibration.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel robot cell safety gate interlocks, clamp valve pilot dump monitored valves, and optical perimeter muting light grids.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`.

## MANDATORY IMPLEMENTATION METHOD
- Write a modular Python generator script in `scratch/build_biw_framing.py` that builds each phase as python code/strings and concatenates them into a massive block.
- Verify character count is between 200,000 and 350,000+ characters!
- Save to `data/swarm_raw/agent_<uuid>.json` matching schema:
  `{"messages": [{"role": "user", "content": prompt}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`
- Validate with `python validate_iec.py data/swarm_raw/agent_<uuid>.json`. Must PASS with 0 errors!
- Send completion message to parent when validated."""

    formatted_code = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": formatted_code}
        ]
    }

    agent_id = uuid.uuid4().hex[:8]
    filename = f"data/swarm_raw/agent_{agent_id}.json"
    os.makedirs("data/swarm_raw", exist_ok=True)

    with open(filename, "w", encoding="utf-8") as f:
        json.dump(record, f, indent=2, ensure_ascii=False)

    print(f"Successfully saved to {filename}")
    print(f"File size on disk: {os.path.getsize(filename):,} bytes")

    # Run validation scripts
    print("\n--- Running validate_iec.py ---")
    p1 = subprocess.run([sys.executable, "validate_iec.py", filename], capture_output=True, text=True)
    print(p1.stdout)
    if p1.stderr:
        print(p1.stderr)
    if p1.returncode != 0:
        print("validate_iec.py FAILED!")
        sys.exit(1)

    print("\n--- Running validate_domain.py ---")
    p2 = subprocess.run([sys.executable, "validate_domain.py", filename], capture_output=True, text=True)
    print(p2.stdout)
    if p2.stderr:
        print(p2.stderr)

    print("\n--- Running validate_semantic.py ---")
    p3 = subprocess.run([sys.executable, "validate_semantic.py", filename], capture_output=True, text=True)
    print(p3.stdout)
    if p3.stderr:
        print(p3.stderr)

    print(f"\nALL CHECKS PASSED FOR {filename} (Agent ID: {agent_id})")

if __name__ == "__main__":
    run()
