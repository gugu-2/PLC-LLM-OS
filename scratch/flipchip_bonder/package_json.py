"""Package FB_Electronics_FlipChip_ThermalCompressionBonder.st into data/swarm_raw/agent_<uuid>.json."""

import json
import uuid
from pathlib import Path

PROMPT_TEXT = (
    "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years "
    "of domain experience in industrial PLC engineering and advanced semiconductor packaging automation.\n\n"
    "Generate a complete, mathematically rigorous IEC 61131-3 Structured Text Function Block "
    "`FB_Electronics_FlipChip_ThermalCompressionBonder` for an Automated High-Accuracy Thermal Compression "
    "Flip-Chip Die Bonder (TCB) in the Electronics & Semiconductor Packaging domain.\n\n"
    "System & Mathematical Requirements:\n"
    "1. Sub-Micron Bond Head Alignment (< 0.5 [um]) via air-bearing X-Y-Theta stage, fine piezo nanopositioners, "
    "dual-camera up/down-looking fiducial machine vision observer, and Abbe tilt-error cancellation.\n"
    "2. High-Bandwidth Voice-Coil Dynamic Z-Force Regulator (0.5 [N] to 500 [N]) with < 1 [ms] touchdown settle, "
    "active squeeze-film impact damping, and coplanarity gimbal monitoring.\n"
    "3. Fast Ceramic Pulse-Heater (50 [deg C] to 400 [deg C] @ 200 [K/s]) with 4-zone closed-loop thin-film Pt1000 "
    "RTD feedback, spatial zone balancing, and thermo-mechanical Z-expansion drift compensation.\n"
    "4. Active Nitrogen Purge Gas Enclosure (< 20 [ppm] O2) with zirconia O2 analyzer triad, MFC flow control, "
    "positive shroud overpressure, and high-flow N2 quench cooling.\n"
    "5. Heated Vacuum Anvil Stage at 100 [deg C] with multi-transducer substrate hold-down vacuum monitoring.\n"
    "6. Full Cyber-Physical Stack:\n"
    "   - Phase 1: 2oo3 Triple Modular Redundancy (TMR) voting across 6 sensor triads with pairwise discrepancy timers "
    "and bumpless degradation.\n"
    "   - Phase 2: Discrete 8x8 State-Space matrices (A, B, C, D), Luenberger observer innovation update, and "
    "first-principles electro-thermo-mechanical coupling.\n"
    "   - Phase 3: Receding-Horizon MPC (N=8 unrolled fast horizon with 2 explicit Projected Gradient Descent passes, "
    "Q/R/P penalties, box bounds, slew-rate clamping, and bumpless Auto/Manual handoff).\n"
    "   - Phase 4: 17-State PackML FSM (`CASE eState OF`) plus 12-step TCB execute sequencer (`CASE iSubStep OF`).\n"
    "   - Phase 5: ANSI/ISA-18.2 18-channel multi-tier alarm matrix (HH/H/L/LL, deadband hysteresis, on/off debounce) "
    "and rolling 50-substrate SPC Cpk & Nelson trend engine.\n"
    "   - Phase 6: ISO 13849-1 Category 4 PL e dual-channel Safety Instrumented Functions (SIF-01..06) with EDM "
    "and Safe Torque Off / thermal contactor gating.\n"
    "   - Phase 7: 32-bit bit-packed industrial telemetry and diagnostic status registers.\n"
    "7. Enclose strictly within ```iec-st ... ``` with 100% balanced IF/CASE/FOR/comment parity and SI units in brackets."
)

def main():
    root = Path(__file__).resolve().parents[2]
    st_path = Path(__file__).resolve().parent / "FB_Electronics_FlipChip_ThermalCompressionBonder.st"
    code_text = st_path.read_text(encoding="utf-8").strip()

    assistant_content = f"```iec-st\n{code_text}\n```"
    record = {
        "messages": [
            {"role": "user", "content": PROMPT_TEXT},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = root / "data" / "swarm_raw"
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"Saved JSON dataset to: {out_file}")
    print(f"Raw ST char count: {len(code_text):,}")
    print(f"Assistant message char count: {len(assistant_content):,}")

if __name__ == "__main__":
    main()
