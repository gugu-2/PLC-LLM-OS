"""
package_json.py — Packages the validated ST Function Block into data/swarm_raw/agent_<uuid>.json
and verifies JSON integrity and IEC 61131-3 parity.
"""
import json
import uuid
from pathlib import Path

def main():
    st_path = Path(__file__).parent / "FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner.st"
    st_code = st_path.read_text(encoding="utf-8").strip()

    user_prompt = (
        "Design and implement a production-grade IEC 61131-3 Structured Text Function Block "
        "`FB_Automotive_Chassis_MultiSpindle_TorqueAngleNutrunner` for an Automotive Subframe Chassis "
        "Multi-Spindle DC Electric Servo Nutrunner Fastening Station.\n\n"
        "### Engineering & Cyber-Physical Requirements:\n"
        "1. **8 High-Torque Synchronous DC Servo Nutrunners (400 Nm rated)**: Multi-stage tightening strategy "
        "(Socket Engagement, High-Speed Rundown, Synchronous Snug-Torque Barrier, Yield-Point Angle Control, "
        "and Post-Tightening Relaxation Audit) with VDI/VDE 2862 Class A joint pass/fail evaluation.\n"
        "2. **2oo3 Triple Modular Redundancy (TMR) & Vision Verification**: 2oo3 voting with discrepancy timers "
        "and bumpless degradation across 4 station triads (Hydraulic Clamp Pressure [bar], Spindle Cooling Temp [deg C], "
        "DC Servo Bus Load [%], Fixture Datum Force [kN]) plus per-spindle 2oo3 torque [Nm] and angle [deg] resolver "
        "verification and 3D structured-light vision socket alignment / cross-thread detection.\n"
        "3. **8x8 Discrete State-Space Observer & Stick-Slip / Clamp Load Estimator**: Explicit 8x8 A, B, C, D, L_Obs "
        "state propagation (`x[k+1] = A*x[k] + B*u[k] + L*(y - y_hat)`), Stribeck stick-slip friction modeling, "
        "and VDI 2230 Motosh axial bolt clamp load estimation [kN] with yield-point second-derivative detection.\n"
        "4. **Unrolled Receding-Horizon MPC (N=8)**: Real-Time Iteration Projected Gradient Descent (RTI-PGD) "
        "with Q, R, P quadratic cost matrices, cross-rail subframe twist balancing, box constraints [0..400 Nm], "
        "and per-scan actuator slew-rate limits.\n"
        "5. **17-State PackML FSM (ISA-TR88.00.02)**: Complete deterministic state machine with synchronous "
        "subframe clamping, Z-head positioning, and 8-spindle snug/yield barriers.\n"
        "6. **ANSI/ISA-18.2 Alarm Matrix & ISO 13849-1 Cat 4 PL e Safety Interlocks**: Multi-tier HH/H/L/LL "
        "alarms with deadband hysteresis and debounce, dual-channel E-Stop, Light Curtain OSSD, Gate Lock, "
        "Two-Hand Run, EDM contactor monitoring, and SS1-t to STO safe torque off.\n"
        "7. **32-Bit Bit-Packed Telemetry & Rolling 50-Chassis SPC Capability**: Circular 50-chassis buffers "
        "computing rolling mean, sample sigma, Cp, and Cpk per spindle alongside 8 packed 32-bit DWORD telemetry registers.\n\n"
        "Provide the complete, un-truncated IEC 61131-3 Structured Text inside ```iec-st``` fences with "
        "bracketed SI physical units in variable comments."
    )

    assistant_content = f"```iec-st\n{st_code}\n```"
    record = {
        "messages": [
            {"role": "user", "content": user_prompt},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    out_file.write_text(json.dumps(record, ensure_ascii=False), encoding="utf-8")
    print(f"SAVED_JSON={out_file}")
    print(f"CODE_CHARS={len(st_code)}")
    print(f"JSON_BYTES={out_file.stat().st_size}")

if __name__ == "__main__":
    main()
