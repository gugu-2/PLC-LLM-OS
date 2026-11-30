"""
package_json.py
Packages FB_FoodBev_Aseptic_EBeamSterilizer_RotaryMonoblock.st into
data/swarm_raw/agent_<uuid>.json in conversational messages format and verifies it.
"""

import json
import uuid
from pathlib import Path

def main():
    st_path = Path(__file__).parent / "FB_FoodBev_Aseptic_EBeamSterilizer_RotaryMonoblock.st"
    st_code = st_path.read_text(encoding="utf-8").strip()

    prompt = (
        "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair "
        "with 75+ years of domain experience in industrial PLC engineering and aseptic beverage packaging automation.\n\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text Function Block "
        "`FB_FoodBev_Aseptic_EBeamSterilizer_RotaryMonoblock` for a Food & Beverage Processing High-Speed Rotary "
        "Bottle Electron-Beam (E-Beam) Sterilizer & Aseptic Monoblock (48,000 Bottles/hour, Dual Low-Energy Electron "
        "Emitters 200 keV with Real-Time Dosimetry & Bethe-Bloch Penetration Depth Observer, Sterile Air Overpressure "
        "Isolator Enclosure with Micro-Pressure Differential Cascade > 40 Pa, Rotary Rinsing Nozzle Carousel with "
        "Aseptic Water Disinfection, Automated 5-Stage Vaporized Hydrogen Peroxide VHP Isolator Bio-Decontamination "
        "Cycle, and ISO 13849-1 Cat 4 PL e Radiation Shielding & High-Voltage Interlocks).\n\n"
        "Requirements:\n"
        "- Enclose the entire Function Block inside triple backticks with `iec-st`.\n"
        "- Strongly typed VAR_INPUT, VAR_OUTPUT, and VAR with bracketed physical units ([kGy], [keV], [mA], [bph], [Pa], [bar], [ppm], [deg C], [ms], [%]).\n"
        "- Phase 1: 7-triad 2oo3 TMR sensor voting with discrepancy timers and bumpless degradation.\n"
        "- Phase 2: 8x8 discrete state-space propagation and Luenberger observer with penetration depth & log-reduction kinetics.\n"
        "- Phase 3: Receding-horizon Model Predictive Control (MPC, N=8) with explicitly unrolled rollout, backward adjoint costate, and projected gradient descent.\n"
        "- Phase 4: Complete 17-state ISA-88/PackML FSM, 5-stage VHP bio-decontamination sub-FSM, and 60-station rotary bottle pocket tracking matrix.\n"
        "- Phase 5: 24-point ANSI/ISA-18.2 multi-tier alarm matrix with deadband hysteresis and debounce.\n"
        "- Phase 6: ISO 13849-1 Category 4 PL e dual-channel safety interlocks.\n"
        "- Phase 7: 50-batch rolling SPC Cpk engine with Nelson run rules and 32-bit bit-packed telemetry registers."
    )

    assistant_content = f"```iec-st\n{st_code}\n```"

    record = {
        "messages": [
            {"role": "user", "content": prompt},
            {"role": "assistant", "content": assistant_content},
        ]
    }

    out_dir = Path("data/swarm_raw")
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"agent_{uuid.uuid4().hex[:8]}.json"
    with out_file.open("w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"SAVED_JSON={out_file.as_posix()}")
    print(f"ST_CHARS={len(st_code)}")
    print(f"ASSISTANT_CHARS={len(assistant_content)}")
    print(f"FILE_BYTES={out_file.stat().st_size}")

if __name__ == "__main__":
    main()
