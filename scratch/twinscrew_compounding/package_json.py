"""package_json.py: Packages FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer into
data/swarm_raw/agent_<uuid>.json and runs validation using validate_iec.py.
"""

import json
import uuid
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
ROOT_DIR = SCRIPT_DIR.parents[1]
sys.path.insert(0, str(ROOT_DIR))
import validate_iec

ST_FILE = SCRIPT_DIR / "FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer.st"
OUT_DIR = ROOT_DIR / "data" / "swarm_raw"

USER_PROMPT = """You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience in industrial PLC engineering and heavy plastics compounding extrusion automation.

### MANDATE & SPECIFICATION:
Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:
- **Commercial Domain**: Plastics & Polymer Processing (High-Torque Co-Rotating Twin-Screw Compounding Extruder & Underwater Pelletizer)
- **Target Asset**: Industrial 12-Barrel Co-Rotating Twin-Screw Compounding Extruder System (1,200 rpm High-Torque AC Permanent Magnet Main Drive with Active Torque-Density Monitoring, 6 Gravimetric Loss-in-Weight Multi-Component Feeders with Dynamic Screw Decoupling, 12 Independent Electric Heater / Closed-Loop Softened Water Cooling Barrel Zones with Deep-Well Melt Thermocouples, Dual Multi-Stage High-Vacuum Degassing Ports, Positive Displacement Melt Gear Pump Pressure Cascade, Continuous Dual-Piston Hydraulic Screen Changer, and Multi-Blade Underwater Die-Face Pelletizer with Temperature-Regulated Process Water Loop).
- **Target Function Block**: `FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer`
- **Output Requirements**:
  1. Complete variable declarations with SI units in brackets ([bar], [deg C], [kg/h], [rpm], [Nm/cm3], [kW], [m3/h], [mbar], [s], [%]).
  2. Multi-Channel 2oo3 Triple Modular Redundancy (TMR) sensor voting with NAMUR NE43 out-of-range diagnostics, pairwise discrepancy timers, and bumpless degradation across 6 critical process triads.
  3. First-principles 8x8 Discrete State-Space Luenberger Observer (x[k+1] = A*x[k] + B*u[k] + L*(y[k] - y_hat[k])) coupled with Cross-Carreau shear-thinning viscosity, Arrhenius thermal shift, viscous dissipation, Specific Mechanical Energy (SME), Online MFI, and underwater pelletizer Antoine cavitation index / NPSH margin.
  4. Unrolled Receding-Horizon Model Predictive Control (N=8) using explicit forward rollout, discrete adjoint co-state backpropagation, and Projected Gradient Descent (PGD) with torque-envelope and cavitation projections.
  5. 12-Zone split-range thermal PID with anti-flash-steam high-pressure cooling water solenoids.
  6. 6-Component gravimetric Loss-in-Weight PID mass flow control with dynamic screw speed decoupling and volumetric refill hold.
  7. Positive displacement melt gear pump pressure cascade (suction & discharge closed loops).
  8. Continuous dual-piston hydraulic screen changer with pre-fill de-airing and auto-indexing.
  9. Two-stage vacuum devolatilization control with vent-stuffing melt rise protection.
  10. Underwater pelletizer tempered process water circulation loop, plate heat exchanger PID, cutter speed synchronization, and proportional hydraulic contact pressure with blade wear compensation.
  11. Complete 17-state deterministic PackML (ISA-TR88.00.02) Finite State Machine with cold-slug breakaway torque test, diverter purge-to-pelletize sequencing, and safe abort.
  12. ANSI/ISA-18.2 multi-tiered alarm matrix (HH, H, L, LL) with deadband hysteresis, on-delay debounce, operator acknowledge latching, and 15-minute shelving manager.
  13. ISO 13849-1 Category 4 / PL e dual-channel safety interlocks (E-Stop, Guard Lock, Die Rupture Disc, Gearbox Shear-Pin, Water-Hammer Diverter Interlock, Vacuum LEL/O2 N2 Flood, STO EDM verification).
  14. 32-bit bit-packed industrial telemetry registers and 50-batch rolling quality SPC Cpk buffers.
  15. Zero placeholders, zero ellipses, fully unrolled mathematical terms, exact parity."""


def main():
    if not ST_FILE.exists():
        print(f"Error: Structured text file {ST_FILE} does not exist. Run gen_assemble.py first.")
        sys.exit(1)

    st_code = ST_FILE.read_text(encoding="utf-8").strip()
    st_len = len(st_code)

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": USER_PROMPT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    agent_id = uuid.uuid4().hex[:8]
    out_file = OUT_DIR / f"agent_{agent_id}.json"

    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print("=" * 70)
    print("DATASET PACKAGING & VALIDATION AUDIT")
    print("=" * 70)
    print(f"Agent UUID        : {agent_id}")
    print(f"Target JSON File  : {out_file}")
    print(f"File Size on Disk : {out_file.stat().st_size:,d} bytes")
    print(f"Raw ST Characters : {st_len:,d} chars")
    line_count = len(st_code.splitlines())
    print(f"Raw ST Lines      : {line_count:,d} lines")
    print(f"Estimated Tokens  : ~{st_len // 4:,d} tokens")
    print("-" * 70)

    # Parity check
    parity = validate_iec.check_parity(st_code, min_chars=350_000, max_chars=480_000)
    print(f"check_parity Verdict : {parity['verdict']}")
    print(f"Parity Errors        : {parity['errors']}")
    print(f"Parity Warnings      : {parity['warnings']}")
    print(f"Parity Counts        : {parity['counts']}")

    # JSON dataset validation
    json_errs = validate_iec.validate_json_file(out_file, min_chars=350_000, max_chars=480_000)
    if json_errs:
        print(f"FAIL: JSON Validation Errors: {json_errs}")
        sys.exit(1)
    else:
        print("validate_json_file   : PASS (0 errors)")

    print("=" * 70)
    print("EVOLUTION COMPLETE: FB_Plastics_TwinScrew_Compounding_UnderwaterPelletizer")
    print("=" * 70)


if __name__ == "__main__":
    main()
