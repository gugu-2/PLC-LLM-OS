"""Assembles all modular IEC 61131-3 ST sections into a single Function Block and checks character count."""

import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import importlib
m1 = importlib.import_module("01_declarations")
m2 = importlib.import_module("02_phase1_tmr")
m3 = importlib.import_module("03_phase2_statespace_moire")
m4 = importlib.import_module("04_phase3_mpc")
m5 = importlib.import_module("05_phase4_packml")
m6 = importlib.import_module("06_phase5_alarms")
m7 = importlib.import_module("07_phase6_safety")
m8 = importlib.import_module("08_phase7_telemetry_spc")

def assemble() -> str:
    parts = [
        ("01_declarations", m1.generate()),
        ("02_phase1_tmr", m2.generate()),
        ("03_phase2_statespace_moire", m3.generate()),
        ("04_phase3_mpc", m4.generate()),
        ("05_phase4_packml", m5.generate()),
        ("06_phase5_alarms", m6.generate()),
        ("07_phase6_safety", m7.generate()),
        ("08_phase7_telemetry_spc", m8.generate()),
    ]
    for name, txt in parts:
        print(f"  {name:30s}: {len(txt):>9,} chars")
    full_st = "\n".join(txt for _, txt in parts)
    print(f"  {'TOTAL ST':30s}: {len(full_st):>9,} chars")
    return full_st

if __name__ == "__main__":
    code = assemble()
    out_path = Path(__file__).parent / "FB_Electronics_SPI_DualLane_MoirePhaseProfilometry.st"
    out_path.write_text(code, encoding="utf-8")
    print(f"Wrote {out_path}")
