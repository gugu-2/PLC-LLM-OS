"""Package the validated ST file into data/swarm_raw/agent_<uuid>.json."""
import json
import uuid
from pathlib import Path

def main():
    st_path = Path(__file__).parent / "FB_Steel_ElectricArcFurnace_ElectrodeImpedanceRegulator.st"
    st_code = st_path.read_text(encoding="utf-8").strip()

    user_prompt = (
        "You are a V7 Max-Persona Principal Automation Fellow & Cyber-Physical Systems Chair with 75+ years of domain experience "
        "in industrial PLC engineering and metallurgical electric arc furnace automation.\n\n"
        "### MANDATE & SPECIFICATION:\n"
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- **Commercial Domain**: Heavy Metallurgy & Metal Forming (180-Ton Electric Arc Furnace Electrode Regulator)\n"
        "- **Target Asset**: 180-Ton AC Electric Arc Furnace (EAF) Dynamic Electrode Hydraulic Impedance & Arc Length Regulator "
        "(140 MVA Furnace Transformer with 32-Step On-Load Tap Changer OLTC, 3-Phase Hydraulic Cylinder Proportional Valve Electrode "
        "Mast Positioning < 15 ms response, High-Speed Arc Voltage and Secondary Current FFT Distortion Harmonic Observer, Dynamic Foamy "
        "Slag Height & Sound Acoustic Sensor Observer, and Category 4 PL e Transformer Trip & E-Stop Interlocks).\n"
        "- **Target Function Block**: `FB_Steel_ElectricArcFurnace_ElectrodeImpedanceRegulator`\n"
        "- **Output Target**: 350,000 to 480,000 characters of pristine, un-truncated, mathematically complete IEC 61131-3 Structured Text. "
        "Zero summaries, zero placeholders, zero ellipsis comments.\n"
        "- **Cyber-Physical Rigor**: 8x8 discrete State-Space matrices (A, B, C, D, L_obs), unrolled receding-horizon MPC (N=8), "
        "12 x 2oo3 TMR voting logic with discrepancy timers, 17-state PackML FSM, ISA-18.2 multi-tiered alarm matrix, Cat 4 PL e interlocks, "
        "and 32-bit telemetry with rolling 50-heat SPC Cpk buffers."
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
    with open(out_file, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False)

    print(f"SAVED_JSON={out_file.as_posix()}")
    print(f"ST_CHARS={len(st_code)}")
    print(f"ASSISTANT_CHARS={len(assistant_content)}")
    print(f"JSON_BYTES={out_file.stat().st_size}")

if __name__ == "__main__":
    main()
