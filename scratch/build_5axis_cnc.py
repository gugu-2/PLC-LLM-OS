# scratch/build_5axis_cnc.py
"""
Complete Assembler and Dataset Generator for FB_Machining_5AxisCNC_GantrySpindleThermalLaserToolSettler
Domain: Mechanical Engineering & Heavy Machinery (Aerospace & Tooling 5-Axis CNC Machining)
"""

import sys
import os
import json
import uuid
from pathlib import Path

# Add scratch to sys.path
scratch_dir = Path(__file__).resolve().parent
if str(scratch_dir) not in sys.path:
    sys.path.insert(0, str(scratch_dir))

from cnc_p1_header_io import get_header_and_io
from cnc_p2_vars import get_var_block
from cnc_p3_tmr import get_tmr_block
from cnc_p4_cyber_physical import get_cyber_physical_block
from cnc_p5_mpc import get_mpc_block
from cnc_p6_fsm import get_fsm_block
from cnc_p7_alarms_sif_telemetry import get_alarms_sif_telemetry_block

def assemble_st_code():
    parts = [
        get_header_and_io(),
        get_var_block(),
        get_tmr_block(),
        get_cyber_physical_block(),
        get_mpc_block(),
        get_fsm_block(),
        get_alarms_sif_telemetry_block()
    ]
    return "\n\n".join(parts)

PROMPT_TEXT = """You are Lumina's Elite Synthetic Data Architect for IEC 61131-3 Programmable Logic Controllers (V7 Max-Persona: 75+ years Principal Automation Fellow & Cyber-Physical Systems Chair).

# MISSION: GENERATE MASSIVE 200,000 - 350,000+ CHAR PRODUCTION IEC 61131-3 DATASET (V7 MAX-PERSONA)

## TARGET SPECIFICATION
- **Domain**: Mechanical Engineering & Heavy Machinery (Aerospace & Tooling 5-Axis CNC Machining)
- **Target System**: High-Precision 5-Axis Gantry CNC Milling Center (Travel X=8,000 mm, Y=4,000 mm, Z=2,000 mm; 30,000 rpm HSK-A63 motorized spindle) with In-Process Contactless Laser Tool Setter & Wear Observer (0.1 um repeatability), Spindle Bearing Triaxial Accelerometer High-Frequency FFT Chatter/Vibration Observer, Closed-Loop Hydrostatic Guideway Oil Viscosity & Film Thickness Regulation, and 16-Zone Active Structural Thermal Expansion Compensation
- **Target Function Block**: `FB_Machining_5AxisCNC_GantrySpindleThermalLaserToolSettler`
- **MANDATORY VOLUME**: **200,000 to 350,000+ characters** of strictly compliant IEC 61131-3 Structured Text (ST). ZERO truncation comments, zero placeholders!

## CRITICAL ARCHITECTURAL PHASES TO GENERATE IN FULL
1. **VAR Declarations**: Over 100 typed inputs, outputs, state variables with bracketed SI units `[um]`, `[mm]`, `[m/min]`, `[rpm]`, `[m/s2]`, `[deg C]`, `[bar]`, `[l/min]`, `[kW]`, `[Hz]`, `[ms]`.
2. **Phase 1: Multi-Channel 2oo3 TMR Voting**: 4 distinct sensor triads (Gantry Linear Optical Absolute Encoders, Spindle Bearing 4-Wire Pt100 RTDs, Hydrostatic Rail Pressure Transducers, Laser Beam Break Receivers) with discrepancy timers and bumpless degradation.
3. **Phase 2: First-Principles Cyber-Physical Observer**: 8x8 discrete state-space matrix multiplication ($x_{k+1} = A x_k + B u_k$, $y_k = C x_k + D u_k$), Altintas-Budak dynamic regenerative tool chatter cutting force stability lobe diagram observer ($F_c = K_t b h(\phi)$), thermo-mechanical finite element spatial thermal expansion model of gantry columns and spindle rotor, and hydrostatic oil film squeeze damping dynamics.
4. **Phase 3: Receding-Horizon Model Predictive Control (MPC)**: Horizon $N = 8$ unrolled forward state trajectories, quadratic state/input weights ($Q, R, P$), backward adjoint costate recursion ($\lambda_k$), projected gradient descent (PGD) with spindle motor field-oriented current clamping and feed axis jerk slew rate limiting ($d^3x/dt^3 \le 50$ m/s3).
5. **Phase 4: 16-Stage Deterministic Production PackML FSM**: Machine Zeroing & Laser Interferometer Cal, Hydrostatic Oil Supply Warm-Up, Automatic Tool Changer (ATC) 120-Pocket Chain Carousel Sync, Contactless Laser Tool Length/Radius Multi-Point Runout Scan, Spindle Ramp-Up to 30,000 rpm, In-Cut Real-Time Adaptive Feedrate Override, High-Speed Trochoidal Roughing Pass, Active Chatter Suppressive Spindle Speed Modulation (SSV +/- 12%), Semi-Finishing 5-Axis Simultaneous Spline Profiling, In-Situ Optical Part Inspection Probe Handshake, Flood Coolant & Through-Spindle Air Blast Purge, Tool Breakage Laser Interlock Abort, and Emergency Guideway Hydrostatic Pressure Drop Trip (< 8 ms).
6. **Phase 5: ANSI/ISA-18.2 Multi-Tier Process Alarms**: HH, H, L, LL trips with deadband hysteresis on spindle bearing vibration velocity (> 4.5 mm/s RMS), thermal drift elongation (> 25 um), hydrostatic oil temperature (> 45 deg C), coolant filter differential pressure, and axis tracking lag error.
7. **Phase 6: Safety SIF / SIS ISO 13849-1 Category 4 PL e Interlocks**: Dual-channel enclosure interlock guard locks, Safe Torque Off (STO), Safe Limited Speed (SLS) during manual setup handwheel mode, and gantry hydraulic deceleration buffers.
8. **Phase 7: 32-Bit Bit-Packed Industrial Telemetry**: `dwStatusWord1..4`, `dwAlarmWord1..8`.
"""

def main():
    print("Assembling IEC 61131-3 Structured Text for FB_Machining_5AxisCNC_GantrySpindleThermalLaserToolSettler...")
    st_code = assemble_st_code()
    char_len = len(st_code)
    lines_len = len(st_code.splitlines())
    print(f"Generated Code: {lines_len} lines, {char_len:,} characters.")

    # Format assistant output
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    record = {
        "instruction": PROMPT_TEXT.strip(),
        "input": "",
        "output": assistant_content,
        "messages": [
            {"role": "user", "content": PROMPT_TEXT.strip()},
            {"role": "assistant", "content": assistant_content}
        ]
    }

    # Generate isolated file
    agent_id = uuid.uuid4().hex[:8]
    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{agent_id}.json"

    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)

    print(f"Dataset successfully saved to: {out_file}")
    print(f"Output File Size: {out_file.stat().st_size:,} bytes")
    return out_file

if __name__ == "__main__":
    out_path = main()
