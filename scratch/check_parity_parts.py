import sys, re
sys.path.append('scratch')
import extruder_p1_vars, extruder_p2_tmr, extruder_p3_observer, extruder_p4_mpc
import extruder_p5_fsm, extruder_p6_alarms, extruder_p7_safety, extruder_p8_telemetry

generators = [
    ('p1_vars', extruder_p1_vars.generate_p1_vars),
    ('p2_tmr', extruder_p2_tmr.generate_p2_tmr),
    ('p3_observer', extruder_p3_observer.generate_p3_observer),
    ('p4_mpc', extruder_p4_mpc.generate_p4_mpc),
    ('p5_fsm', extruder_p5_fsm.generate_p5_fsm),
    ('p6_alarms', extruder_p6_alarms.generate_p6_alarms),
    ('p7_safety', extruder_p7_safety.generate_p7_safety),
    ('p8_telemetry', extruder_p8_telemetry.generate_p8_telemetry)
]

for name, gen in generators:
    code = gen()
    no_comments = re.sub(r'\(\*[\s\S]*?\*\)', ' ', code)
    clean = re.sub(r"'[^']*'", "''", no_comments)
    ifs = len(re.findall(r'\b(?<!END_)(?<!ELS)IF\b', clean, re.IGNORECASE))
    end_ifs = len(re.findall(r'\bEND_IF\b', clean, re.IGNORECASE))
    print(f'{name}: IF={ifs}, END_IF={end_ifs}, diff={ifs - end_ifs}')
