"""
Shared configuration and formatting helpers for FB_Automotive_EV_BatteryPack_LaserBusbarWelding_Dispensing
"""

FB_NAME = "FB_Automotive_EV_BatteryPack_LaserBusbarWelding_Dispensing"

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and electric vehicle battery manufacturing automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Automotive & Commercial Vehicles (EV Battery Module Laser Busbar Welding & Thermal Paste Dispensing Cell)
- **Target Asset**: Automated EV Battery Pack High-Speed Laser Busbar Welding & Gap Filler Thermal Paste Dispensing Station (High-Power Fiber Laser 6 kW @ 1070 nm, 3D Galvanometer Scan Head with Dynamic Focal Shift, Coaxial Melt Pool Pyrometer & Optical Keyhole Depth Sensing, Dual-Component Polyurethane Gap Filler Extrusion Pumps with Dynamic Servo Pressure Regulation, 6-Axis Articulated Dispensing Robot Synchronization, Pneumatic Module Clamping Tooling with 2oo3 TMR LVDT Clamp Position Voting, and ISO 13849-1 Cat 4 PL e Laser Enclosure Safety Interlocks).
- **Target Function Block**: `FB_Automotive_EV_BatteryPack_LaserBusbarWelding_Dispensing`
- **Output Target**: **350,000 to 480,000 characters** (representing 80,000 to 100,000 tokens) of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. Zero summaries, zero placeholders, zero ellipsis comments (`// ... rest of code`).

### ARCHITECTURAL RULES:
1. TRIPLE backticks with `iec-st`: ```` ```iec-st ````
2. Exact parity: Every `IF` must have `END_IF;`, every `CASE` must have `END_CASE;`, every `FOR` must have `END_FOR;`.
3. First line: `FUNCTION_BLOCK FB_Automotive_EV_BatteryPack_LaserBusbarWelding_Dispensing`, Last line: `END_FUNCTION_BLOCK`.
4. Embed bracketed engineering physical units across declarations and comments (`[bar]`, `[kW]`, `[mm]`, `[um]`, `[deg C]`, `[J]`, `[kN]`, `[ms]`, `[%]`).
5. Complete cyber-physical mathematics: 8x8 discrete State-Space matrices ($A, B, C, D$), unrolled receding-horizon MPC ($N=8$), 2oo3 TMR voting logic, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, and 32-bit telemetry with rolling 50-module SPC $C_{pk}$ buffers."""


def banner(title: str, subtitle: str = "") -> str:
    lines = [
        "(* ============================================================================================================ *)",
        f"(* {title:<106} *)",
    ]
    if subtitle:
        lines.append(f"(* {subtitle:<106} *)")
    lines.append("(* ============================================================================================================ *)")
    return "\n".join(lines) + "\n"
