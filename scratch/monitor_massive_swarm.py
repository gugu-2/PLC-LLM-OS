import glob, json, os, time

fleet = [
    ("Agent #01", "8c13ca87", "Food & Beverage / Biopharma", "Aseptic Rotary eBeam Carton Filling", "FB_FoodBev_AsepticCarton_eBeamSterilizationCarousel"),
    ("Agent #02", "f3307f97", "Automotive & Commercial Vehicles", "BIW Roller Hemming & Framing Station", "FB_Automotive_BIW_RollerHemmingFramingStation"),
    ("Agent #03", "d9ecca5d", "Electronics & Semiconductor", "Thermosonic Wire Bonder 120kHz PLL", "FB_Semiconductor_WireBonding_ThermosonicTransducerControl"),
    ("Agent #04", "9bc4fc94", "Heavy Metallurgy & Metals", "160-Ton EAF 3-Phase Arc Regulator", "FB_Metallurgy_EAF_3PhaseElectrodeImpedanceRegulator"),
    ("Agent #05", "c91db49b", "Plastics & Polymer Processing", "4,500-Ton Injection Molding V/P Switch", "FB_Plastics_InjectionMolding_4500TonMultiCavityPressureVP"),
    ("Agent #06", "66cef49c", "Automotive / EV Powertrain", "EV Heavy Truck 800V SiC Dual Inverter", "FB_Automotive_EV_HeavyTruck_DualInverterTractionControl")
]

print("=== MASSIVE 200k-400k+ CHAR SWARM STATUS ===")
for label, aid, sector, system_name, fb in fleet:
    matches = glob.glob(f"C:/Users/majip/.gemini/antigravity/brain/{aid}*/.system_generated/logs/transcript.jsonl")
    if not matches:
        print(f"{label} [{aid[:8]}] | {sector[:25]:<25} | [SPAWNED]")
        continue
    
    with open(matches[0], "r", encoding="utf-8") as f:
        lines = f.readlines()
    if not lines:
        print(f"{label} [{aid[:8]}] | {sector[:25]:<25} | [INITIALIZING]")
        continue
        
    last = json.loads(lines[-1])
    idx = last.get("step_index", 0)
    
    latest_action = "Thinking"
    for l in reversed(lines):
        d = json.loads(l)
        if d.get("tool_calls"):
            c = d["tool_calls"][0]
            name = c.get("name")
            args = c.get("args", {})
            cmd = args.get("CommandLine") or args.get("Path") or str(args)[:35]
            latest_action = f"{name}: {cmd[:45]}"
            break
        elif d.get("type") == "GENERIC" and d.get("content"):
            c_text = d.get("content")
            if "Command output:" in c_text:
                out = c_text.split("Command output:")[-1].strip().replace("\n", " ")[:45]
                latest_action = f"Output: {out}"
                break

    print(f"{label} [{aid[:8]}] | {sector[:25]:<25} | Step {idx:<3} | {latest_action}")

total_files = len(glob.glob("data/swarm_raw/agent_*.json"))
print(f"\nTotal datasets in data/swarm_raw/: {total_files}")
