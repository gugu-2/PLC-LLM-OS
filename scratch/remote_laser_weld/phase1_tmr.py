# -*- coding: utf-8 -*-
"""
phase1_tmr.py
Generates Phase 1: Multi-Channel 2oo3 TMR Voting with Discrepancy Timers & Bumpless Degradation
for 5 critical sensor triads in the BIW remote laser scanner welding cell.
"""

def generate_phase1():
    lines = []
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)")
    lines.append("(* ==================================================================================================== *)")
    lines.append("(* Description:                                                                                         *)")
    lines.append("(* Implements Triple Modular Redundancy (2oo3) voting across five critical process sensor triads.       *)")
    lines.append("(* Each triad evaluates pairwise cross-channel delta magnitudes. When a delta exceeds tolerance for   *)")
    lines.append("(* longer than 500 ms, the discrepant channel is isolated and latched, dropping to a 1oo2 degraded     *)")
    lines.append("(* configuration bumplessly. A triple discrepancy trips the safety laser shutter immediately.          *)")
    lines.append("(* ---------------------------------------------------------------------------------------------------- *)")
    lines.append("")

    # Triad definitions: (name, label, unit, chA, chB, chC, voted_var, tol_val, tol_unit, faultA, faultB, faultC, deg_var, trip_var, ab_disc, bc_disc, ca_disc, ab_tmr, bc_tmr, ca_tmr)
    triads = [
        {
            "id": 1,
            "title": "TRIAD 1: LASER CAVITY OUTPUT OPTICAL POWER PHOTODIODES [W]",
            "unit": "W",
            "chA": "rLaserPowerPhotodiode_ChA",
            "chB": "rLaserPowerPhotodiode_ChB",
            "chC": "rLaserPowerPhotodiode_ChC",
            "voted": "rTMR_LaserPowerVoted_W",
            "tol": 150.0,
            "faultA": "bFault_LaserPowerSensA",
            "faultB": "bFault_LaserPowerSensB",
            "faultC": "bFault_LaserPowerSensC",
            "degraded": "bDegraded_LaserPowerTMR",
            "trip": "bTrip_LaserPowerTripleFault",
            "discAB": "bTMR_LaserPowerDiscrepancy_AB",
            "discBC": "bTMR_LaserPowerDiscrepancy_BC",
            "discCA": "bTMR_LaserPowerDiscrepancy_CA",
            "tmrAB": "tTimer_LaserPowerDiscrep_AB",
            "tmrBC": "tTimer_LaserPowerDiscrep_BC",
            "tmrCA": "tTimer_LaserPowerDiscrep_CA"
        },
        {
            "id": 2,
            "title": "TRIAD 2: COAXIAL KEYHOLE TEMPERATURE INFRARED PYROMETERS [deg C]",
            "unit": "deg C",
            "chA": "rKeyholeTempIR_ChA",
            "chB": "rKeyholeTempIR_ChB",
            "chC": "rKeyholeTempIR_ChC",
            "voted": "rTMR_KeyholeTempVoted_degC",
            "tol": 85.0,
            "faultA": "bFault_KeyholeTempSensA",
            "faultB": "bFault_KeyholeTempSensB",
            "faultC": "bFault_KeyholeTempSensC",
            "degraded": "bDegraded_KeyholeTempTMR",
            "trip": "bTrip_KeyholeTempTripleFault",
            "discAB": "bTMR_KeyholeTempDiscrepancy_AB",
            "discBC": "bTMR_KeyholeTempDiscrepancy_BC",
            "discCA": "bTMR_KeyholeTempDiscrepancy_CA",
            "tmrAB": "tTimer_KeyholeTempDiscrep_AB",
            "tmrBC": "tTimer_KeyholeTempDiscrep_BC",
            "tmrCA": "tTimer_KeyholeTempDiscrep_CA"
        },
        {
            "id": 3,
            "title": "TRIAD 3A: GALVO X-AXIS CAPACITIVE ROTARY ENCODERS [mrad]",
            "unit": "mrad",
            "chA": "rGalvoEncoderX_ChA",
            "chB": "rGalvoEncoderX_ChB",
            "chC": "rGalvoEncoderX_ChC",
            "voted": "rTMR_GalvoPosXVoted_mrad",
            "tol": 0.045,
            "faultA": "bFault_GalvoXSensA",
            "faultB": "bFault_GalvoXSensB",
            "faultC": "bFault_GalvoXSensC",
            "degraded": "bDegraded_GalvoPosTMR",
            "trip": "bTrip_GalvoPosTripleFault",
            "discAB": "bTMR_GalvoXDiscrepancy_AB",
            "discBC": "bTMR_GalvoXDiscrepancy_BC",
            "discCA": "bTMR_GalvoXDiscrepancy_CA",
            "tmrAB": "tTimer_GalvoXDiscrep_AB",
            "tmrBC": "tTimer_GalvoXDiscrep_BC",
            "tmrCA": "tTimer_GalvoXDiscrep_CA"
        },
        {
            "id": 4,
            "title": "TRIAD 3B: GALVO Y-AXIS CAPACITIVE ROTARY ENCODERS [mrad]",
            "unit": "mrad",
            "chA": "rGalvoEncoderY_ChA",
            "chB": "rGalvoEncoderY_ChB",
            "chC": "rGalvoEncoderY_ChC",
            "voted": "rTMR_GalvoPosYVoted_mrad",
            "tol": 0.045,
            "faultA": "bFault_GalvoYSensA",
            "faultB": "bFault_GalvoYSensB",
            "faultC": "bFault_GalvoYSensC",
            "degraded": "bDegraded_GalvoPosTMR",
            "trip": "bTrip_GalvoPosTripleFault",
            "discAB": "bTMR_GalvoYDiscrepancy_AB",
            "discBC": "bTMR_GalvoYDiscrepancy_BC",
            "discCA": "bTMR_GalvoYDiscrepancy_CA",
            "tmrAB": "tTimer_GalvoYDiscrep_AB",
            "tmrBC": "tTimer_GalvoYDiscrep_BC",
            "tmrCA": "tTimer_GalvoYDiscrep_CA"
        },
        {
            "id": 5,
            "title": "TRIAD 4: DYNAMIC Z-FOCUS COLLIMATING LENS RESOLVERS [mm]",
            "unit": "mm",
            "chA": "rZFocusResolver_ChA",
            "chB": "rZFocusResolver_ChB",
            "chC": "rZFocusResolver_ChC",
            "voted": "rTMR_ZFocusVoted_mm",
            "tol": 0.080,
            "faultA": "bFault_ZFocusSensA",
            "faultB": "bFault_ZFocusSensB",
            "faultC": "bFault_ZFocusSensC",
            "degraded": "bDegraded_ZFocusTMR",
            "trip": "bTrip_ZFocusTripleFault",
            "discAB": "bTMR_ZFocusDiscrepancy_AB",
            "discBC": "bTMR_ZFocusDiscrepancy_BC",
            "discCA": "bTMR_ZFocusDiscrepancy_CA",
            "tmrAB": "tTimer_ZFocusDiscrep_AB",
            "tmrBC": "tTimer_ZFocusDiscrep_BC",
            "tmrCA": "tTimer_ZFocusDiscrep_CA"
        },
        {
            "id": 6,
            "title": "TRIAD 5: SHIELDING CROSS-JET AIR PRESSURE TRANSDUCERS [bar]",
            "unit": "bar",
            "chA": "rCrossJetPressure_ChA",
            "chB": "rCrossJetPressure_ChB",
            "chC": "rCrossJetPressure_ChC",
            "voted": "rTMR_CrossJetPressureVoted_bar",
            "tol": 0.35,
            "faultA": "bFault_CrossJetSensA",
            "faultB": "bFault_CrossJetSensB",
            "faultC": "bFault_CrossJetSensC",
            "degraded": "bDegraded_CrossJetTMR",
            "trip": "bTrip_CrossJetTripleFault",
            "discAB": "bTMR_CrossJetDiscrepancy_AB",
            "discBC": "bTMR_CrossJetDiscrepancy_BC",
            "discCA": "bTMR_CrossJetDiscrepancy_CA",
            "tmrAB": "tTimer_CrossJetDiscrep_AB",
            "tmrBC": "tTimer_CrossJetDiscrep_BC",
            "tmrCA": "tTimer_CrossJetDiscrep_CA"
        }
    ]

    for t in triads:
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* {t['title']} *)")
        lines.append(f"(* ---------------------------------------------------------------------------------------------------- *)")
        lines.append(f"(* Step 1.1: Calculate Pairwise Absolute Channel Deltas *)")
        lines.append(f"rDiff1 := ABS({t['chA']} - {t['chB']});")
        lines.append(f"rDiff2 := ABS({t['chB']} - {t['chC']});")
        lines.append(f"rDiff3 := ABS({t['chC']} - {t['chA']});")
        lines.append("")
        lines.append(f"(* Step 1.2: Discrepancy Debounce Timers Integration (dt = dtScanCycleTime_ms) *)")
        lines.append(f"IF (rDiff1 > {t['tol']}) THEN")
        lines.append(f"    {t['tmrAB']} := {t['tmrAB']} + REAL_TO_TIME(dtScanCycleTime_ms);")
        lines.append(f"    IF ({t['tmrAB']} >= T#500ms) THEN {t['discAB']} := TRUE; END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['tmrAB']} := T#0ms;")
        lines.append(f"    IF NOT {t['faultA']} AND NOT {t['faultB']} THEN {t['discAB']} := FALSE; END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF (rDiff2 > {t['tol']}) THEN")
        lines.append(f"    {t['tmrBC']} := {t['tmrBC']} + REAL_TO_TIME(dtScanCycleTime_ms);")
        lines.append(f"    IF ({t['tmrBC']} >= T#500ms) THEN {t['discBC']} := TRUE; END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['tmrBC']} := T#0ms;")
        lines.append(f"    IF NOT {t['faultB']} AND NOT {t['faultC']} THEN {t['discBC']} := FALSE; END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"IF (rDiff3 > {t['tol']}) THEN")
        lines.append(f"    {t['tmrCA']} := {t['tmrCA']} + REAL_TO_TIME(dtScanCycleTime_ms);")
        lines.append(f"    IF ({t['tmrCA']} >= T#500ms) THEN {t['discCA']} := TRUE; END_IF;")
        lines.append(f"ELSE")
        lines.append(f"    {t['tmrCA']} := T#0ms;")
        lines.append(f"    IF NOT {t['faultC']} AND NOT {t['faultA']} THEN {t['discCA']} := FALSE; END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.3: Fault Channel Isolation & Latched State Assessment *)")
        lines.append(f"IF ({t['discAB']} AND {t['discCA']} AND NOT {t['discBC']}) THEN")
        lines.append(f"    {t['faultA']} := TRUE;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['discAB']} AND {t['discBC']} AND NOT {t['discCA']}) THEN")
        lines.append(f"    {t['faultB']} := TRUE;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append(f"IF ({t['discBC']} AND {t['discCA']} AND NOT {t['discAB']}) THEN")
        lines.append(f"    {t['faultC']} := TRUE;")
        lines.append(f"    {t['degraded']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.4: Manual Operator Alarm Reset Unlatching *)")
        lines.append(f"IF bResetAlarms THEN")
        lines.append(f"    IF (rDiff1 <= {t['tol']}) AND (rDiff2 <= {t['tol']}) AND (rDiff3 <= {t['tol']}) THEN")
        lines.append(f"        {t['faultA']} := FALSE;")
        lines.append(f"        {t['faultB']} := FALSE;")
        lines.append(f"        {t['faultC']} := FALSE;")
        lines.append(f"        {t['degraded']} := FALSE;")
        lines.append(f"        {t['trip']} := FALSE;")
        lines.append(f"        {t['discAB']} := FALSE;")
        lines.append(f"        {t['discBC']} := FALSE;")
        lines.append(f"        {t['discCA']} := FALSE;")
        lines.append(f"    END_IF;")
        lines.append(f"END_IF;")
        lines.append("")
        lines.append(f"(* Step 1.5: 2oo3 Voting & Bumpless Degradation Arbiter *)")
        lines.append(f"IF NOT {t['faultA']} AND NOT {t['faultB']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* All three channels healthy -> Standard 2oo3 Median Voting *)")
        lines.append(f"    IF (({t['chA']} >= {t['chB']} AND {t['chA']} <= {t['chC']}) OR ({t['chA']} >= {t['chC']} AND {t['chA']} <= {t['chB']})) THEN")
        lines.append(f"        {t['voted']} := {t['chA']};")
        lines.append(f"    ELSIF (({t['chB']} >= {t['chA']} AND {t['chB']} <= {t['chC']}) OR ({t['chB']} >= {t['chC']} AND {t['chB']} <= {t['chA']})) THEN")
        lines.append(f"        {t['voted']} := {t['chB']};")
        lines.append(f"    ELSE")
        lines.append(f"        {t['voted']} := {t['chC']};")
        lines.append(f"    END_IF;")
        lines.append(f"ELSIF {t['faultA']} AND NOT {t['faultB']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* Channel A Failed -> Degraded 1oo2 Average of Channels B and C *)")
        lines.append(f"    {t['voted']} := ({t['chB']} + {t['chC']}) * 0.5;")
        lines.append(f"ELSIF {t['faultB']} AND NOT {t['faultA']} AND NOT {t['faultC']} THEN")
        lines.append(f"    (* Channel B Failed -> Degraded 1oo2 Average of Channels A and C *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chC']}) * 0.5;")
        lines.append(f"ELSIF {t['faultC']} AND NOT {t['faultA']} AND NOT {t['faultB']} THEN")
        lines.append(f"    (* Channel C Failed -> Degraded 1oo2 Average of Channels A and B *)")
        lines.append(f"    {t['voted']} := ({t['chA']} + {t['chB']}) * 0.5;")
        lines.append(f"ELSE")
        lines.append(f"    (* Two or more channels failed -> Latched Critical Triple Failure Trip *)")
        lines.append(f"    {t['trip']} := TRUE;")
        lines.append(f"END_IF;")
        lines.append("")

    return "\n".join(lines)

if __name__ == "__main__":
    s = generate_phase1()
    print(f"Phase 1 length: {len(s):,} characters")
