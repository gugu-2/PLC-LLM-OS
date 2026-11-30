"""
Configuration and formatting definitions for FB_Automotive_EV_Battery_CellToPack_LaserWelding_OCT
"""

FB_NAME = "FB_Automotive_EV_Battery_CellToPack_LaserWelding_OCT"

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and electric vehicle battery cell-to-pack laser welding automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & EV Battery Manufacturing (Cell-to-Pack Laser Busbar Welding & In-Line OCT Inspection)
- **Target Asset**: Automated High-Speed EV Battery Cell-to-Pack (CTP) Laser Busbar Welding Station (6 kW Single-Mode Fiber Laser Optics, 2D High-Speed Galvanometer Scanner with Multi-Pattern Wobble Trajectory Generation up to 1 kHz, Coaxial Optical Coherence Tomography OCT System for Real-Time 50 kHz Keyhole Vapor Capillary Depth & Joint Penetration Profilometry, Multi-Zone Pneumatic Clamping Matrix with Independent Strain-Gauge Force Feedback, Dual In-Line Infrared Pyrometers for Spatter & Thermal Ejection Detection, Argon/Nitrogen Shielding Gas Flow Pressure Regulation, and ISO 13849-1 Cat 4 PL e Laser Safety Enclosure Interlocks).
- **Target Function Block**: `FB_Automotive_EV_Battery_CellToPack_LaserWelding_OCT`
- **Output Requirements**:
  1. Work in dedicated scratch directory `scratch/battery_ctp_laser_oct/`.
  2. Write modular Python builder scripts (e.g., `gen_p0_declarations.py`, `gen_p1_tmr.py`, `gen_p2_statespace.py`, `gen_p3_mpc.py`, `gen_p4_fsm.py`, `gen_p5_alarms.py`, `gen_assemble.py`).
  3. Synthesize the complete IEC 61131-3 Structured Text Function Block.
  4. CRITICAL TOKEN TARGET: Final ST code character count MUST be strictly between **350,000 and 480,000 characters** (representing 80,000 to 100,000 tokens). Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`). Every equation, matrix entry, PackML transition, alarm, and bit-packed telemetry word must be 100% written out.
  5. Exact Parity Rules: First line `FUNCTION_BLOCK FB_Automotive_EV_Battery_CellToPack_LaserWelding_OCT`, last line `END_FUNCTION_BLOCK`. Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
  6. Package into `data/swarm_raw/agent_<uuid>.json` containing `{"messages": [{"role": "user", "content": "..."}, {"role": "assistant", "content": "```iec-st\\n...\\n```"}]}`.
  7. Validate the output file using `python validate_iec.py data/swarm_raw/agent_<uuid>.json --min-chars 350000 --max-chars 480000`.
  8. Report back with the generated JSON file path, exact ST character count, line count, parity check, and validation results."""


def banner(title: str, subtitle: str = "") -> str:
    lines = [
        "(* ============================================================================================================ *)",
        f"(* {title:<106} *)",
    ]
    if subtitle:
        lines.append(f"(* {subtitle:<106} *)")
    lines.append("(* ============================================================================================================ *)")
    return "\n".join(lines) + "\n"
