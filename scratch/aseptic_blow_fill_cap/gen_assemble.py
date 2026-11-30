# -*- coding: utf-8 -*-
"""
gen_assemble.py - Assemble all phases into FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock
and generate validated JSON dataset for Lumina swarm.
"""

import os
import sys
import json
import uuid
import re
from pathlib import Path

# Add current folder to path
current_dir = Path(__file__).resolve().parent
sys.path.insert(0, str(current_dir))

import p1_declarations
import p2_tmr_voting
import p3_state_space_observer
import p4_mpc_controller
import p5_monoblock_synchronization
import p6_packml_fsm
import p7_alarms
import p8_safety_sis
import p9_spc_telemetry

def assemble_function_block() -> str:
    parts = []
    
    print("Generating Phase 0: Header & Declarations (VAR_INPUT, VAR_OUTPUT, VAR)...")
    parts.append(p1_declarations.generate_p1_declarations())
    
    print("Generating Phase 1: 2oo3 TMR Sensor Voting...")
    parts.append(p2_tmr_voting.generate_p2_tmr_voting())
    
    print("Generating Phase 2: First-Principles State-Space Model & Observer...")
    parts.append(p3_state_space_observer.generate_p3_state_space_observer())
    
    print("Generating Phase 3: Receding-Horizon MPC Controller (N=8, PGD)...")
    parts.append(p4_mpc_controller.generate_p4_mpc_controller())
    
    print("Generating Phase 4: Carousel Kinematics & Subsystem Supervision...")
    parts.append(p5_monoblock_synchronization.generate_p5_monoblock_synchronization())
    
    print("Generating Phase 5: PackML 17-State FSM & VHP Cycle...")
    parts.append(p6_packml_fsm.generate_p6_packml_fsm())
    
    print("Generating Phase 6: ANSI/ISA-18.2 Process Alarms (24 alarms)...")
    parts.append(p7_alarms.generate_p7_alarms())
    
    print("Generating Phase 7: Safety Instrumented System (SIS Cat 4 PL e)...")
    parts.append(p8_safety_sis.generate_p8_safety_sis())
    
    print("Generating Phase 8: SPC Quality Control, OEE & Telemetry...")
    parts.append(p9_spc_telemetry.generate_p9_spc_telemetry())
    
    # Append closing tag
    parts.append("END_FUNCTION_BLOCK")
    
    full_st = "\n\n".join(parts)
    return full_st

def main():
    st_code = assemble_function_block()
    char_count = len(st_code)
    line_count = len(st_code.splitlines())
    
    print("\n" + "="*80)
    print(f"FUNCTION BLOCK GENERATION COMPLETE")
    print(f"Total Character Count: {char_count:,}")
    print(f"Total Line Count:      {line_count:,}")
    print("="*80)
    
    # Parity check verification
    print("\nRunning internal structural parity verification...")
    clean_code = re.sub(r'\(\*[\s\S]*?\*\)', ' ', st_code)
    clean_code = re.sub(r'\'[^\']*\'', "''", clean_code)
    
    ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean_code, re.IGNORECASE))
    end_ifs = len(re.findall(r'\bEND_IF\b', clean_code, re.IGNORECASE))
    cases = len(re.findall(r'\b(?<!END_)CASE\b', clean_code, re.IGNORECASE))
    end_cases = len(re.findall(r'\bEND_CASE\b', clean_code, re.IGNORECASE))
    fors = len(re.findall(r'\b(?<!END_)FOR\b', clean_code, re.IGNORECASE))
    end_fors = len(re.findall(r'\bEND_FOR\b', clean_code, re.IGNORECASE))
    whiles = len(re.findall(r'\b(?<!END_)WHILE\b', clean_code, re.IGNORECASE))
    end_whiles = len(re.findall(r'\bEND_WHILE\b', clean_code, re.IGNORECASE))
    
    first_line = st_code.splitlines()[0].strip()
    last_line = st_code.splitlines()[-1].strip()
    
    print(f"First Line:        {first_line}")
    print(f"Last Line:         {last_line}")
    print(f"IF / END_IF:       {ifs} / {end_ifs} (Diff: {ifs - end_ifs})")
    print(f"CASE / END_CASE:   {cases} / {end_cases} (Diff: {cases - end_cases})")
    print(f"FOR / END_FOR:     {fors} / {end_fors} (Diff: {fors - end_fors})")
    print(f"WHILE / END_WHILE: {whiles} / {end_whiles} (Diff: {whiles - end_whiles})")
    
    assert ifs == end_ifs, f"IF/END_IF mismatch: {ifs} != {end_ifs}"
    assert cases == end_cases, f"CASE/END_CASE mismatch: {cases} != {end_cases}"
    assert fors == end_fors, f"FOR/END_FOR mismatch: {fors} != {end_fors}"
    assert whiles == end_whiles, f"WHILE/END_WHILE mismatch: {whiles} != {end_whiles}"
    assert first_line.startswith("FUNCTION_BLOCK FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock"), "First line mismatch"
    assert last_line == "END_FUNCTION_BLOCK", "Last line mismatch"
    
    assert 350000 <= char_count <= 480000, f"Character count {char_count:,} is not in [350,000, 480,000]"
    print("\nALL INTERNAL PARITY & BOUNDARY CHECKS PASSED WITH 0 ERRORS!")
    
    # Save ST to standalone file in scratch for inspection
    raw_st_path = current_dir / "FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock.st"
    with open(raw_st_path, "w", encoding="utf-8") as f:
        f.write(st_code)
    print(f"Saved raw ST file to: {raw_st_path}")
    
    # Package into data/swarm_raw/agent_<uuid>.json
    prompt_text = (
        "Generate a single, ultra-exhaustive, mathematically rigorous IEC 61131-3 Structured Text dataset for:\n"
        "- Commercial Domain: Food & Beverage Processing (High-Speed Rotary Aseptic Blow-Fill-Cap Monoblock)\n"
        "- Target Asset: High-Speed Rotary Aseptic Blow-Fill-Cap Monoblock System (60,000 bph Rotary Stretch Blow Molder "
        "with Multi-Zone IR Lamp Preform Heating, High-Pressure 40-bar Air Recovery, Vaporized Hydrogen Peroxide (VHP) & "
        "PAA Chemical Preform/Bottle Sterilization Tunnel with HEPA ISO Class 5 Laminar Airflow Isolator Positive Pressure "
        "Overpressure Cascade, 120-Valve Non-Contact Magnetic Induction / Coriolis Mass Flowmeter Aseptic Rotary Liquid Filler, "
        "Rotary Multi-Head Magnetic Hysteresis Servo Capper with Optical Cap Vision Inspection, and Cat 4 PL e Interlocks).\n"
        "- Target Function Block: FB_FoodBev_Aseptic_RotaryBlowFillCap_AsepticMonoblock\n"
        "- Requirements: 25+ VAR_INPUT, 20+ VAR_OUTPUT, Discrete State-Space (8x8), Receding-Horizon MPC unrolled N=8, "
        "2oo3 TMR voting for 4 sensor triads, 17-stage PackML FSM with VHP bio-decontamination cycle, 24 ANSI/ISA-18.2 "
        "process alarms with deadband hysteresis, ISO 13849-1 Cat 4 PL e dual-channel interlocks, and 32-bit bit-packed telemetry."
    )
    
    assistant_content = f"```iec-st\n{st_code}\n```"
    
    agent_id = uuid.uuid4().hex[:8]
    json_filename = f"agent_{agent_id}.json"
    repo_root = Path(__file__).resolve().parent.parent.parent
    swarm_raw_dir = repo_root / "data" / "swarm_raw"
    swarm_raw_dir.mkdir(parents=True, exist_ok=True)
    json_path = swarm_raw_dir / json_filename
    
    record = {
        "messages": [
            {"role": "user", "content": prompt_text},
            {"role": "assistant", "content": assistant_content}
        ]
    }
    
    with open(json_path, "w", encoding="utf-8") as f:
        json.dump(record, f, ensure_ascii=False, indent=2)
    
    print(f"\nSuccessfully created dataset record:")
    print(f"Path: {json_path}")
    print(f"JSON File Size: {json_path.stat().st_size:,} bytes")
    print(f"Agent ID: {agent_id}")
    return json_path

if __name__ == "__main__":
    main()
