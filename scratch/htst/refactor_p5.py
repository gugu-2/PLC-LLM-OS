import sys

with open('scratch/htst/htst_p5_packml.py', 'r', encoding='utf-8') as f:
    orig_lines = f.readlines()

# Let's find the boundaries of subphase case
# Line containing '10: (* EXECUTE State *)'
# Line containing 'CASE eCurrentExecuteSubPhase OF'
# Line containing 'END_CASE;' before '11: (* COMPLETING'

idx_exec = -1
idx_subcase = -1
idx_subend = -1
idx_complete = -1

for i, l in enumerate(orig_lines):
    if '10: (* EXECUTE State *)' in l:
        idx_exec = i
    if 'CASE eCurrentExecuteSubPhase OF' in l and idx_subcase == -1:
        idx_subcase = i
    if 'END_CASE;' in l and idx_subend == -1 and i > idx_subcase:
        # Check if following lines have 11: (* COMPLETING
        for j in range(i+1, min(i+10, len(orig_lines))):
            if '11: (* COMPLETING' in orig_lines[j]:
                idx_subend = i
                idx_complete = j
                break

print(f"idx_exec: {idx_exec}, idx_subcase: {idx_subcase}, idx_subend: {idx_subend}, idx_complete: {idx_complete}")

subphase_lines = orig_lines[idx_subcase:idx_subend+1]

# In subphase_lines, let's find the last line (END_CASE;) and ensure sub-phase 12 has eCurrentExecuteSubPhase := 1;
# Also let's inspect the subphase lines
new_lines = []
# 1. Everything before idx_subcase
new_lines.extend(orig_lines[:idx_subcase])

# Replace state 10 body in PackML
# Remove the old state 10 lines from idx_exec up to idx_subcase
# Wait, orig_lines[:idx_subcase] includes orig_lines[idx_exec:idx_subcase]
# Let's see what was between idx_exec and idx_subcase:
# lines.append("    10: (* EXECUTE State *)")
# lines.append("        tSubPhaseTimer := tSubPhaseTimer + tCycleScanTime;")
# So in state 10, we replace with state 10 transitions:
state10_repl = [
    '    lines.append("        bPackMLStateExecute := TRUE; (* Assert EXECUTE state active *)\\n")\n',
    '    lines.append("        IF bCmdStopSequence THEN\\n")\n',
    '    lines.append("            eCurrentPackMLState := 16; (* Transition to STOPPING *)\\n")\n',
    '    lines.append("            tPackMLStateTimer := T#0MS;\\n")\n',
    '    lines.append("        ELSIF bCmdAbortSequence OR bCriticalSafetyTripActive THEN\\n")\n',
    '    lines.append("            eCurrentPackMLState := 13; (* Transition to ABORTING *)\\n")\n',
    '    lines.append("            tPackMLStateTimer := T#0MS;\\n")\n',
    '    lines.append("        ELSIF bCmdHoldSequence OR bProcessAlarmWarningActive THEN\\n")\n',
    '    lines.append("            eCurrentPackMLState := 7; (* Transition to HOLDING *)\\n")\n',
    '    lines.append("            tPackMLStateTimer := T#0MS;\\n")\n',
    '    lines.append("        ELSIF bCmdSuspendSequence THEN\\n")\n',
    '    lines.append("            eCurrentPackMLState := 4; (* Transition to SUSPENDING *)\\n")\n',
    '    lines.append("            tPackMLStateTimer := T#0MS;\\n")\n',
    '    lines.append("        ELSIF bProductionBatchComplete THEN\\n")\n',
    '    lines.append("            eCurrentPackMLState := 11; (* Transition to COMPLETING *)\\n")\n',
    '    lines.append("            tPackMLStateTimer := T#0MS;\\n")\n',
    '    lines.append("        END_IF;\\n")\n',
    '    lines.append("\\n")\n'
]

# We construct:
# orig_lines[:idx_subcase] + state10_repl + orig_lines[idx_subend+1:]
# and then at the end before `return "\\n".join(lines)`, we append the subphase CASE wrapped in `IF eCurrentPackMLState = 10 THEN ... END_IF;`

# Let's find where the outer END_CASE is
outer_end_idx = -1
for i in range(len(orig_lines)-1, -1, -1):
    if 'END_CASE;' in orig_lines[i]:
        outer_end_idx = i
        break

print(f"outer_end_idx: {outer_end_idx}")

part1 = orig_lines[:idx_subcase]
part2 = state10_repl
part3 = orig_lines[idx_subend+1:outer_end_idx+1]

# Now the subphase part:
subphase_wrapper_start = [
    '    lines.append("(* ========================================================================================= *)\\n")\n',
    '    lines.append("(* 12 UNROLLED PRODUCTION & CIP SANITATION SUB-PHASES IN EXECUTE STATE                       *)\\n")\n',
    '    lines.append("(* ========================================================================================= *)\\n")\n',
    '    lines.append("IF eCurrentPackMLState = 10 THEN\\n")\n',
    '    lines.append("    tSubPhaseTimer := tSubPhaseTimer + tCycleScanTime; (* Advance active sub-phase timer *)\\n")\n',
]

# Modify subphase 12 in subphase_lines to add eCurrentExecuteSubPhase := 1; and bProductionBatchComplete := TRUE;
mod_subphase_lines = []
for l in subphase_lines:
    if 'eCurrentPackMLState := 11;' in l:
        mod_subphase_lines.append('                    lines.append("                    bProductionBatchComplete := TRUE;\\n")\n')
        mod_subphase_lines.append('                    lines.append("                    eCurrentExecuteSubPhase := 1; (* Reset subphase pointer *)\\n")\n')
        mod_subphase_lines.append(l)
    else:
        mod_subphase_lines.append(l)

subphase_wrapper_end = [
    '    lines.append("END_IF;\\n")\n',
    '    lines.append("\\n")\n'
]

part4 = subphase_wrapper_start + mod_subphase_lines + subphase_wrapper_end + orig_lines[outer_end_idx+1:]

assembled_lines = part1 + part2 + part3 + part4

with open('scratch/htst/htst_p5_packml.py', 'w', encoding='utf-8') as f:
    f.writelines(assembled_lines)

print("Updated htst_p5_packml.py successfully!")
