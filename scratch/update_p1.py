import re

with open('scratch/spotweld/spotweld_p1_vars.py', 'r', encoding='utf-8') as f:
    p1 = f.read()

with open('scratch/spotweld/spotweld_p1b_init.py', 'r', encoding='utf-8') as f:
    p1b = f.read()

target_marker = 'dwAlarmWord4_QualityWarnings     : DWORD := 16#00000000; (* 32-bit packed quality tolerance warning word 4 [bitmask] *)'

missing_vars_appends = """    lines.append("    (* --- Added Hardware Safe Interference Zone Grants --- *)")
    lines.append("    bRobot1_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 1 side outer entry [bool] *)")
    lines.append("    bRobot2_ZoneGrantSideOuter       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 2 side outer entry [bool] *)")
    lines.append("    bRobot3_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 3 underbody entry [bool] *)")
    lines.append("    bRobot4_ZoneGrantUnderbody       : BOOL := FALSE;    (* Hardware safe zone grant for Robot 4 underbody entry [bool] *)")
    lines.append("    (* --- Additional 32-bit Telemetry and Diagnostic Alarm Words --- *)")
    lines.append("    dwAlarmWord5_SafetyInterlocks    : DWORD := 16#00000000; (* 32-bit packed safety interlock alarm word 5 [bitmask] *)")
    lines.append("    dwAlarmWord6_CapDresserFaults    : DWORD := 16#00000000; (* 32-bit packed electrode dresser alarm word 6 [bitmask] *)")
    lines.append("    dwAlarmWord7_InverterThermalTrips: DWORD := 16#00000000; (* 32-bit packed inverter thermal trip alarm word 7 [bitmask] *)")
    lines.append("    dwAlarmWord8_FieldbusDiagnostics : DWORD := 16#00000000; (* 32-bit packed fieldbus comm diagnostics alarm word 8 [bitmask] *)")"""

# Look for the line containing dwAlarmWord4_QualityWarnings
lines = p1.splitlines()
out_lines = []
inserted = False
for line in lines:
    out_lines.append(line)
    if 'dwAlarmWord4_QualityWarnings' in line and not inserted:
        out_lines.append(missing_vars_appends)
        inserted = True

p1_updated = "\n".join(out_lines)
print(f"Inserted missing variables: {inserted}")

# Append generate_cold_start_init
init_func = p1b[p1b.find('def generate_cold_start_init'):]
combined = p1_updated + "\n\n" + init_func

with open('scratch/spotweld_p1_vars.py', 'w', encoding='utf-8') as f:
    f.write(combined)

print("scratch/spotweld_p1_vars.py updated successfully!")
