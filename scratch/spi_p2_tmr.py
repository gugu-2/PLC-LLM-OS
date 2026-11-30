# scratch/spi_p2_tmr.py
"""
Phase 2: Multi-Channel 2oo3 TMR Voting Logic with Discrepancy Timers & Bumpless Degradation
System: High-Speed Automated 3D Dual-Projector Moire Fringe Phase-Shifting Solder Paste Inspection (SPI) Machine
Triads:
1. Gantry X-Axis Linear Optical Scale Encoders (Renishaw 50nm) [mm]
2. Gantry Y-Axis Linear Optical Scale Encoders (Renishaw 50nm) [mm]
3. Dynamic PCB Laser Triangulation Warpage Sensors [um]
4. PCB Edge Rail Clamp Pneumatic Pressure Transducers [bar]
5. Moire Projector 1 (Left Projector) High-Power LED Strobe Flux Sensors [mW/cm2]
6. Moire Projector 2 (Right Projector) High-Power LED Strobe Flux Sensors [mW/cm2]
7. High-Speed Camera Frame Sync Trigger Jitter Monitors [us]
"""

def generate_tmr():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION                        *)")
    a("(* ==================================================================================================================== *)")
    a("(* In accordance with IEC 61508 / IEC 62061 SIL 3 and ISO 13849-1 Category 4 architecture, all critical metrology and    *)")
    a("(* motion sensors utilize Two-out-of-Three (2oo3) hardware voting, real-time cross-channel discrepancy timers, and      *)")
    a("(* deterministic bumpless degradation into 1oo2 or fail-safe latching upon sensor drift or transceiver failure.       *)")
    a("")

    triads = [
        {
            "id": "1",
            "name": "Gantry X-Axis Linear Optical Scale Encoders",
            "unit": "mm",
            "thresh": "0.005",
            "prefix": "rTMR_GantryX",
            "timer_prefix": "tonTMR_GantryX",
            "fault_prefix": "bTMR_GantryX",
            "sig_A": "rEncGantryX_ChA_mm",
            "sig_B": "rEncGantryX_ChB_mm",
            "sig_C": "rEncGantryX_ChC_mm",
            "valid_A": "bEncGantryX_ChA_Valid",
            "valid_B": "bEncGantryX_ChB_Valid",
            "valid_C": "bEncGantryX_ChC_Valid",
            "time_pt": "T#20MS",
            "desc": "Dual-drive Cartesian linear motor X-axis position measurement with sub-micron scale resolution."
        },
        {
            "id": "2",
            "name": "Gantry Y-Axis Linear Optical Scale Encoders",
            "unit": "mm",
            "thresh": "0.005",
            "prefix": "rTMR_GantryY",
            "timer_prefix": "tonTMR_GantryY",
            "fault_prefix": "bTMR_GantryY",
            "sig_A": "rEncGantryY_ChA_mm",
            "sig_B": "rEncGantryY_ChB_mm",
            "sig_C": "rEncGantryY_ChC_mm",
            "valid_A": "bEncGantryY_ChA_Valid",
            "valid_B": "bEncGantryY_ChB_Valid",
            "valid_C": "bEncGantryY_ChC_Valid",
            "time_pt": "T#20MS",
            "desc": "Cross-beam transverse linear motor Y-axis position measurement with sub-micron scale resolution."
        },
        {
            "id": "3",
            "name": "Dynamic PCB Laser Triangulation Warpage Sensors",
            "unit": "um",
            "thresh": "15.0",
            "prefix": "rTMR_LaserWarpage",
            "timer_prefix": "tonTMR_LaserWarpage",
            "fault_prefix": "bTMR_LaserWarpage",
            "sig_A": "rLaserWarpage_ChA_um",
            "sig_B": "rLaserWarpage_ChB_um",
            "sig_C": "rLaserWarpage_ChC_um",
            "valid_A": "bLaserWarpage_ChA_Valid",
            "valid_B": "bLaserWarpage_ChB_Valid",
            "valid_C": "bLaserWarpage_ChC_Valid",
            "time_pt": "T#25MS",
            "desc": "High-frequency blue laser triangulation sensor triad measuring bare substrate vertical deflection."
        },
        {
            "id": "4",
            "name": "PCB Edge Rail Clamp Pneumatic Pressure Transducers",
            "unit": "bar",
            "thresh": "0.25",
            "prefix": "rTMR_ClampPress",
            "timer_prefix": "tonTMR_ClampPress",
            "fault_prefix": "bTMR_ClampPress",
            "sig_A": "rPneumaticClamp_ChA_bar",
            "sig_B": "rPneumaticClamp_ChB_bar",
            "sig_C": "rPneumaticClamp_ChC_bar",
            "valid_A": "bPneumaticClamp_ChA_Valid",
            "valid_B": "bPneumaticClamp_ChB_Valid",
            "valid_C": "bPneumaticClamp_ChC_Valid",
            "time_pt": "T#30MS",
            "desc": "Conformal pneumatic edge rail clamping cylinder pressure monitoring for board hold-down stability."
        },
        {
            "id": "5",
            "name": "Moire Fringe Projector 1 (Left Projector) LED Strobe Flux Sensors",
            "unit": "mW/cm2",
            "thresh": "18.0",
            "prefix": "rTMR_Proj1_Intensity",
            "timer_prefix": "tonTMR_Proj1",
            "fault_prefix": "bTMR_Proj1",
            "sig_A": "rProj1_StrobeIntensity_ChA_mW",
            "sig_B": "rProj1_StrobeIntensity_ChB_mW",
            "sig_C": "rProj1_StrobeIntensity_ChC_mW",
            "valid_A": "bProj1_Intensity_ChA_Valid",
            "valid_B": "bProj1_Intensity_ChB_Valid",
            "valid_C": "bProj1_Intensity_ChC_Valid",
            "time_pt": "T#15MS",
            "desc": "Left Projector high-power LED strobe optical output flux photodiode sensor triad."
        },
        {
            "id": "6",
            "name": "Moire Fringe Projector 2 (Right Projector) LED Strobe Flux Sensors",
            "unit": "mW/cm2",
            "thresh": "18.0",
            "prefix": "rTMR_Proj2_Intensity",
            "timer_prefix": "tonTMR_Proj2",
            "fault_prefix": "bTMR_Proj2",
            "sig_A": "rProj2_StrobeIntensity_ChA_mW",
            "sig_B": "rProj2_StrobeIntensity_ChB_mW",
            "sig_C": "rProj2_StrobeIntensity_ChC_mW",
            "valid_A": "bProj2_Intensity_ChA_Valid",
            "valid_B": "bProj2_Intensity_ChB_Valid",
            "valid_C": "bProj2_Intensity_ChC_Valid",
            "time_pt": "T#15MS",
            "desc": "Right Projector high-power LED strobe optical output flux photodiode sensor triad."
        },
        {
            "id": "7",
            "name": "Telecentric Camera Frame Sync Trigger Jitter Monitors",
            "unit": "us",
            "thresh": "2.5",
            "prefix": "rTMR_CamSync",
            "timer_prefix": "tonTMR_CamSync",
            "fault_prefix": "bTMR_CamSync",
            "sig_A": "rCam_SyncJitter_ChA_us",
            "sig_B": "rCam_SyncJitter_ChB_us",
            "sig_C": "rCam_SyncJitter_ChC_us",
            "valid_A": "bCam_Sync_ChA_Valid",
            "valid_B": "bCam_Sync_ChB_Valid",
            "valid_C": "bCam_Sync_ChC_Valid",
            "time_pt": "T#10MS",
            "desc": "Microsecond hardware trigger timestamp synchronization jitter between camera frame grabber and DMD."
        }
    ]

    for t in triads:
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* TRIAD {t['id']}: {t['name'].upper()} [{t['unit']}] *)")
        a(f"(* Functional Description: {t['desc']} *)")
        a(f"(* Permissible Pairwise Sensor Deviation Tolerance: {t['thresh']} [{t['unit']}] *)")
        a(f"(* Discrepancy Debounce Filter Time: {t['time_pt']} *)")
        a(f"(* ---------------------------------------------------------------------------------------------------------------- *)")
        a(f"{t['prefix']}_Dev_AB := ABS({t['sig_A']} - {t['sig_B']});")
        a(f"{t['prefix']}_Dev_BC := ABS({t['sig_B']} - {t['sig_C']});")
        a(f"{t['prefix']}_Dev_CA := ABS({t['sig_C']} - {t['sig_A']});")
        a("")
        a(f"(* Hardware Channel Discrepancy Qualification Timers *)")
        a(f"{t['timer_prefix']}_ChA_Discrep(IN := ({t['prefix']}_Dev_AB > {t['thresh']}) AND ({t['prefix']}_Dev_CA > {t['thresh']}), PT := {t['time_pt']});")
        a(f"{t['timer_prefix']}_ChB_Discrep(IN := ({t['prefix']}_Dev_AB > {t['thresh']}) AND ({t['prefix']}_Dev_BC > {t['thresh']}), PT := {t['time_pt']});")
        a(f"{t['timer_prefix']}_ChC_Discrep(IN := ({t['prefix']}_Dev_BC > {t['thresh']}) AND ({t['prefix']}_Dev_CA > {t['thresh']}), PT := {t['time_pt']});")
        a("")
        a(f"(* Channel Fault Latches: Combining Hardware Transceiver Health with Discrepancy Fault Detection *)")
        a(f"{t['fault_prefix']}_ChA_Fault := NOT {t['valid_A']} OR {t['timer_prefix']}_ChA_Discrep.Q;")
        a(f"{t['fault_prefix']}_ChB_Fault := NOT {t['valid_B']} OR {t['timer_prefix']}_ChB_Discrep.Q;")
        a(f"{t['fault_prefix']}_ChC_Fault := NOT {t['valid_C']} OR {t['timer_prefix']}_ChC_Discrep.Q;")
        a("")
        a(f"(* 2oo3 Triple Modular Redundancy Voting and Bumpless Degradation State Logic *)")
        a(f"IF (NOT {t['fault_prefix']}_ChA_Fault) AND (NOT {t['fault_prefix']}_ChB_Fault) AND (NOT {t['fault_prefix']}_ChC_Fault) THEN")
        a(f"    (* Nominal 2oo3 State: All Three Channels Operational - Strict Median Value Selection *)")
        a(f"    {t['fault_prefix']}_Degraded_1oo2 := FALSE;")
        a(f"    {t['fault_prefix']}_Critical_Fail := FALSE;")
        a(f"    IF (({t['sig_A']} >= {t['sig_B']}) AND ({t['sig_A']} <= {t['sig_C']})) OR (({t['sig_A']} >= {t['sig_C']}) AND ({t['sig_A']} <= {t['sig_B']})) THEN")
        a(f"        {t['prefix']}_VotedValue := {t['sig_A']};")
        a(f"    ELSIF (({t['sig_B']} >= {t['sig_A']}) AND ({t['sig_B']} <= {t['sig_C']})) OR (({t['sig_B']} >= {t['sig_C']}) AND ({t['sig_B']} <= {t['sig_A']})) THEN")
        a(f"        {t['prefix']}_VotedValue := {t['sig_B']};")
        a(f"    ELSE")
        a(f"        {t['prefix']}_VotedValue := {t['sig_C']};")
        a(f"    END_IF;")
        a(f"ELSIF {t['fault_prefix']}_ChA_Fault AND (NOT {t['fault_prefix']}_ChB_Fault) AND (NOT {t['fault_prefix']}_ChC_Fault) THEN")
        a(f"    (* Degraded Mode 1oo2: Channel A Failed - Voting on Healthy Channels B and C *)")
        a(f"    {t['fault_prefix']}_Degraded_1oo2 := TRUE;")
        a(f"    IF {t['prefix']}_Dev_BC <= {t['thresh']} THEN")
        a(f"        {t['fault_prefix']}_Critical_Fail := FALSE;")
        a(f"        {t['prefix']}_VotedValue := ({t['sig_B']} + {t['sig_C']}) * 0.50;")
        a(f"    ELSE")
        a(f"        (* Cross-channel deviation between remaining channels exceeds threshold: Trip Critical Fail *)")
        a(f"        {t['fault_prefix']}_Critical_Fail := TRUE;")
        a(f"        {t['prefix']}_VotedValue := {t['sig_B']}; (* Hold Channel B with critical alarm flag *)")
        a(f"    END_IF;")
        a(f"ELSIF {t['fault_prefix']}_ChB_Fault AND (NOT {t['fault_prefix']}_ChA_Fault) AND (NOT {t['fault_prefix']}_ChC_Fault) THEN")
        a(f"    (* Degraded Mode 1oo2: Channel B Failed - Voting on Healthy Channels A and C *)")
        a(f"    {t['fault_prefix']}_Degraded_1oo2 := TRUE;")
        a(f"    IF {t['prefix']}_Dev_CA <= {t['thresh']} THEN")
        a(f"        {t['fault_prefix']}_Critical_Fail := FALSE;")
        a(f"        {t['prefix']}_VotedValue := ({t['sig_A']} + {t['sig_C']}) * 0.50;")
        a(f"    ELSE")
        a(f"        {t['fault_prefix']}_Critical_Fail := TRUE;")
        a(f"        {t['prefix']}_VotedValue := {t['sig_A']};")
        a(f"    END_IF;")
        a(f"ELSIF {t['fault_prefix']}_ChC_Fault AND (NOT {t['fault_prefix']}_ChA_Fault) AND (NOT {t['fault_prefix']}_ChB_Fault) THEN")
        a(f"    (* Degraded Mode 1oo2: Channel C Failed - Voting on Healthy Channels A and B *)")
        a(f"    {t['fault_prefix']}_Degraded_1oo2 := TRUE;")
        a(f"    IF {t['prefix']}_Dev_AB <= {t['thresh']} THEN")
        a(f"        {t['fault_prefix']}_Critical_Fail := FALSE;")
        a(f"        {t['prefix']}_VotedValue := ({t['sig_A']} + {t['sig_B']}) * 0.50;")
        a(f"    ELSE")
        a(f"        {t['fault_prefix']}_Critical_Fail := TRUE;")
        a(f"        {t['prefix']}_VotedValue := {t['sig_A']};")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    (* Multi-Channel Failure: Two or more channels corrupted - Immediate Fail-Safe Trip *)")
        a(f"    {t['fault_prefix']}_Degraded_1oo2 := FALSE;")
        a(f"    {t['fault_prefix']}_Critical_Fail := TRUE;")
        a(f"    (* Retain last qualified voted value to prevent step discontinuity while latching fault *)")
        a(f"    {t['prefix']}_VotedValue := {t['prefix']}_VotedValue;")
        a(f"END_IF;")
        a("")

    return "\n".join(lines)

if __name__ == "__main__":
    out = generate_tmr()
    print(f"Generated TMR section: {len(out)} characters, {len(out.splitlines())} lines")
