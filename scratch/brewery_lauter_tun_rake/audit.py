# scratch/brewery_lauter_tun_rake/audit.py
import json
import re
import sys
from pathlib import Path

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root))
import validate_iec

def audit():
    json_path = "data/swarm_raw/agent_a88d7143.json"
    with open(json_path, "r", encoding="utf-8") as f:
        data = json.load(f)

    prompt = data["messages"][0]["content"]
    content = data["messages"][1]["content"]

    print("=== DATASET INTEGRITY AUDIT ===")
    print(f"JSON File Path      : {json_path}")
    print(f"Prompt Length       : {len(prompt):,} chars")
    print(f"Assistant Length    : {len(content):,} chars")

    # Extract block
    blocks = re.findall(r'```(?:iec-st)?\s*([\s\S]*?)```', content)
    print(f"Code Blocks Found   : {len(blocks)}")
    code = blocks[0].strip() if blocks else content.strip()

    print(f"Structured Text Len : {len(code):,} chars")
    print(f"Structured Text Line: {len(code.splitlines()):,} lines")
    print(f"First Line          : {repr(code.splitlines()[0])}")
    print(f"Last Line           : {repr(code.splitlines()[-1])}")

    # Parity check
    parity = validate_iec.check_parity(code, min_chars=350000, max_chars=480000)
    print("\n=== PARITY & SYNTAX AUDIT ===")
    print(f"Verdict             : {parity['verdict']}")
    print(f"Errors              : {parity['errors']}")
    print(f"Warnings            : {parity['warnings']}")
    print("Token / Block Counts:")
    for k, v in parity["counts"].items():
        print(f"  {k:20s}: {v}")

    # Full validator run
    val_errs = validate_iec.validate_json_file(json_path, min_chars=350000, max_chars=480000)
    print(f"\nValidator JSON Errs : {val_errs}")
    assert parity["verdict"] == "PASS", "Parity must be PASS"
    assert len(val_errs) == 0, "Validator errors must be 0"
    print("\nALL SYSTEM VERIFICATIONS PASSED WITH ZERO DEFECTS.")

if __name__ == "__main__":
    audit()
