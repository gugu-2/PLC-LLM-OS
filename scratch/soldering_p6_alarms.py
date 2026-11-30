# scratch/soldering_p6_alarms.py
# -*- coding: utf-8 -*-
"""
Phase 6: ANSI/ISA-18.2 Multi-Tier Process Alarm Management Engine.
Target Function Block: FB_Electronics_SMT_SelectiveSoldering_DualPotNitrogenWave
"""

def generate_alarms():
    lines = []
    def a(s=""):
        lines.append(s)

    a("(* ==================================================================================================================== *)")
    a("(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE TIMERS                          *)")
    a("(* ==================================================================================================================== *)")
    a("(* Comprehensive 16-channel process alarm monitoring engine with:                                                      *)")
    a("(*   - Multi-tier thresholds: Emergency High-High (HH), Low-Low (LL), High (H), and Low (L)                             *)")
    a("(*   - Non-linear deadband hysteresis to prevent relay chattering near trip boundaries                                  *)")
    a("(*   - Individual asymmetric pickup (ON) and dropout (OFF) debounce timers                                              *)")
    a("(*   - Unacknowledged alarm latching with operator reset command arbitration                                            *)")
    a("(* ==================================================================================================================== *)")
    a("")

    alarms_cfg = [
        {
            "id": 1,
            "name": "Solder Wave Height Deviation High-High / Low-Low Critical Trip",
            "val_expr": "rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm",
            "cond_type": "dual_band",
            "hi_trip": "rAlarm_WaveHeight_HH_mm",
            "lo_trip": "rAlarm_WaveHeight_LL_mm",
            "deadband": "rAlarm_WaveHeight_Deadband_mm",
            "debounce_on": "0.100",
            "debounce_off": "0.200",
            "is_critical": True
        },
        {
            "id": 2,
            "name": "Solder Wave Height Deviation High / Low Process Warning",
            "val_expr": "rVoted_WaveHeight_mm - rSet_WaveHeightPot1_mm",
            "cond_type": "dual_band",
            "hi_trip": "rAlarm_WaveHeight_H_mm",
            "lo_trip": "rAlarm_WaveHeight_L_mm",
            "deadband": "rAlarm_WaveHeight_Deadband_mm",
            "debounce_on": "0.250",
            "debounce_off": "0.300",
            "is_critical": False
        },
        {
            "id": 3,
            "name": "Solder Pot 1 SAC305 Temperature Critical High-High / Low-Low Trip",
            "val_expr": "rVoted_Pot1_Temperature_degC",
            "cond_type": "dual_band",
            "hi_trip": "rAlarm_Pot1_Temp_HH_degC",
            "lo_trip": "rAlarm_Pot1_Temp_LL_degC",
            "deadband": "rAlarm_Pot_Temp_Deadband_degC",
            "debounce_on": "0.500",
            "debounce_off": "0.800",
            "is_critical": True
        },
        {
            "id": 4,
            "name": "Solder Pot 2 SN100C Temperature Critical High-High / Low-Low Trip",
            "val_expr": "rVoted_Pot2_Temperature_degC",
            "cond_type": "dual_band",
            "hi_trip": "rAlarm_Pot2_Temp_HH_degC",
            "lo_trip": "rAlarm_Pot2_Temp_LL_degC",
            "deadband": "rAlarm_Pot_Temp_Deadband_degC",
            "debounce_on": "0.500",
            "debounce_off": "0.800",
            "is_critical": True
        },
        {
            "id": 5,
            "name": "Nitrogen Inerting Shroud Residual Oxygen High-High Critical Trip",
            "val_expr": "rVoted_NitrogenO2_ppm",
            "cond_type": "high_only",
            "hi_trip": "rAlarm_NitrogenO2_HH_ppm",
            "deadband": "rAlarm_NitrogenO2_Deadband_ppm",
            "debounce_on": "0.400",
            "debounce_off": "0.600",
            "is_critical": True
        },
        {
            "id": 6,
            "name": "Nitrogen Gas Supply Header Pressure Low Warning",
            "val_expr": "rNitrogenSupplyHeaderPress_bar",
            "cond_type": "low_only",
            "lo_trip": "4.00",
            "deadband": "0.25",
            "debounce_on": "0.300",
            "debounce_off": "0.500",
            "is_critical": False
        },
        {
            "id": 7,
            "name": "Micro-Fluxer Delivery Line Fluid Pressure High-High / Low-Low Trip",
            "val_expr": "rVoted_FluxPressure_bar",
            "cond_type": "dual_band",
            "hi_trip": "rAlarm_FluxPressure_HH_bar",
            "lo_trip": "rAlarm_FluxPressure_LL_bar",
            "deadband": "rAlarm_FluxPressure_Deadband_bar",
            "debounce_on": "0.150",
            "debounce_off": "0.300",
            "is_critical": True
        },
        {
            "id": 8,
            "name": "Micro-Fluxer Droplet Miss / Orifice Clog Detection",
            "val_expr": "rPhys_DropletVolume_pL",
            "cond_type": "boolean_signal",
            "bool_expr": "(bDropJetEjectionEnable) AND (NOT bDropJet_OpticalDropSensorPulse) AND (rActiveStateElapsedTime_s > 1.50)",
            "debounce_on": "0.200",
            "debounce_off": "0.400",
            "is_critical": True
        },
        {
            "id": 9,
            "name": "PCB Pre-Heat Plated Barrel Thermal Lag Low-Low Insufficient Soak",
            "val_expr": "rVoted_PCBTopTemp_degC",
            "cond_type": "low_only",
            "lo_trip": "rAlarm_PCBTopTemp_LL_degC",
            "deadband": "rAlarm_PCBTopTemp_Deadband_degC",
            "debounce_on": "0.800",
            "debounce_off": "1.000",
            "is_critical": False
        },
        {
            "id": 10,
            "name": "PCB Top-Side Temperature High-High Laminate Scorching Trip",
            "val_expr": "rVoted_PCBTopTemp_degC",
            "cond_type": "high_only",
            "hi_trip": "rAlarm_PCBTopTemp_HH_degC",
            "deadband": "rAlarm_PCBTopTemp_Deadband_degC",
            "debounce_on": "0.200",
            "debounce_off": "0.500",
            "is_critical": True
        },
        {
            "id": 11,
            "name": "PCB Dynamic Warpage / Sag Laser Limit Exceedance Trip",
            "val_expr": "bPCB_WarpageLaserDistance_mm",
            "cond_type": "high_only",
            "hi_trip": "rAlarm_Warpage_HH_mm",
            "deadband": "rAlarm_Warpage_Deadband_mm",
            "debounce_on": "0.150",
            "debounce_off": "0.300",
            "is_critical": True
        },
        {
            "id": 12,
            "name": "Molten Solder Bath Low Level Float Switch Trip",
            "val_expr": "rPot1_AlloyBathLevel_mm",
            "cond_type": "low_only",
            "lo_trip": "15.0",
            "deadband": "2.0",
            "debounce_on": "0.500",
            "debounce_off": "0.800",
            "is_critical": False
        },
        {
            "id": 13,
            "name": "Solder Dross Collection Hopper Full Warning",
            "val_expr": "0.0",
            "cond_type": "boolean_signal",
            "bool_expr": "(bDrossSkimmerMotorCmd) AND (rActiveStateElapsedTime_s > 30.0)",
            "debounce_on": "0.500",
            "debounce_off": "1.000",
            "is_critical": False
        },
        {
            "id": 14,
            "name": "Fume Extraction Ventilation Differential Vacuum Draft Low Trip",
            "val_expr": "rFumeExhaustDifferentialPress_Pa",
            "cond_type": "low_only",
            "lo_trip": "120.0",
            "deadband": "20.0",
            "debounce_on": "0.350",
            "debounce_off": "0.600",
            "is_critical": True
        },
        {
            "id": 15,
            "name": "Solder Wave Impeller Pump Inverter Overcurrent / Mechanical Jam",
            "val_expr": "rPot1_PumpSpeedCmd_rpm",
            "cond_type": "boolean_signal",
            "bool_expr": "(bPot1_WaveMotorEnable) AND (rVoted_WaveHeight_mm < 0.20) AND (rActiveStateElapsedTime_s > 3.0)",
            "debounce_on": "0.300",
            "debounce_off": "0.500",
            "is_critical": True
        },
        {
            "id": 16,
            "name": "Production Sequence Timeout / SMEMA Transfer Handshake Timeout",
            "val_expr": "rActiveStateElapsedTime_s",
            "cond_type": "boolean_signal",
            "bool_expr": "bPackML_StageTimeoutFault",
            "debounce_on": "0.050",
            "debounce_off": "0.200",
            "is_critical": True
        }
    ]

    for alm in alarms_cfg:
        i = alm["id"]
        name = alm["name"]
        deb_on = alm["debounce_on"]
        deb_off = alm["debounce_off"]
        c_type = alm["cond_type"]

        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")
        a(f"(* Alarm Channel {i}: {name} *)")
        a(f"(* -------------------------------------------------------------------------------------------------------------------- *)")

        if c_type == "dual_band":
            val = alm["val_expr"]
            hi = alm["hi_trip"]
            lo = alm["lo_trip"]
            db = alm["deadband"]
            a(f"(* Dual-Band Hysteresis Evaluation *)")
            a(f"IF (({val}) > ({hi})) OR (({val}) < ({lo})) THEN")
            a(f"    bAlarm_Active_{i} := TRUE;")
            a(f"ELSIF (({val}) < (({hi}) - ({db}))) AND (({val}) > (({lo}) + ({db}))) THEN")
            a(f"    bAlarm_Active_{i} := FALSE;")
            a(f"END_IF;")
        elif c_type == "high_only":
            val = alm["val_expr"]
            hi = alm["hi_trip"]
            db = alm["deadband"]
            a(f"(* High-Trip Hysteresis Evaluation *)")
            a(f"IF (({val}) > ({hi})) THEN")
            a(f"    bAlarm_Active_{i} := TRUE;")
            a(f"ELSIF (({val}) < (({hi}) - ({db}))) THEN")
            a(f"    bAlarm_Active_{i} := FALSE;")
            a(f"END_IF;")
        elif c_type == "low_only":
            val = alm["val_expr"]
            lo = alm["lo_trip"]
            db = alm["deadband"]
            a(f"(* Low-Trip Hysteresis Evaluation *)")
            a(f"IF (({val}) < ({lo})) THEN")
            a(f"    bAlarm_Active_{i} := TRUE;")
            a(f"ELSIF (({val}) > (({lo}) + ({db}))) THEN")
            a(f"    bAlarm_Active_{i} := FALSE;")
            a(f"END_IF;")
        elif c_type == "boolean_signal":
            b_expr = alm["bool_expr"]
            a(f"(* Discrete Boolean Condition Evaluation *)")
            a(f"IF ({b_expr}) THEN")
            a(f"    bAlarm_Active_{i} := TRUE;")
            a(f"ELSE")
            a(f"    bAlarm_Active_{i} := FALSE;")
            a(f"END_IF;")

        a("")
        a(f"(* Asymmetric Debounce Filtering *)")
        a(f"IF (bAlarm_Active_{i}) THEN")
        a(f"    rAlarm_DebounceTimerOn_{i}_s := rAlarm_DebounceTimerOn_{i}_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"    rAlarm_DebounceTimerOff_{i}_s := 0.0;")
        a(f"    IF (rAlarm_DebounceTimerOn_{i}_s >= {deb_on}) THEN")
        a(f"        bAlarm_Latched_{i} := TRUE;")
        a(f"    END_IF;")
        a(f"ELSE")
        a(f"    rAlarm_DebounceTimerOff_{i}_s := rAlarm_DebounceTimerOff_{i}_s + (rControllerScanPeriodMs / 1000.0);")
        a(f"    rAlarm_DebounceTimerOn_{i}_s := 0.0;")
        a(f"    IF (rAlarm_DebounceTimerOff_{i}_s >= {deb_off}) AND (bAlarm_Ack_{i}) THEN")
        a(f"        bAlarm_Latched_{i} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")
        a(f"(* Operator Reset Command Handling *)")
        a(f"IF (bResetAllFaultsCmd) THEN")
        a(f"    bAlarm_Ack_{i} := TRUE;")
        a(f"    IF (NOT bAlarm_Active_{i}) THEN")
        a(f"        bAlarm_Latched_{i} := FALSE;")
        a(f"    END_IF;")
        a(f"END_IF;")
        a("")

    # Aggregate Master Alarm Outputs
    a("(* Step 2: Aggregate Master System Alarm & Warning Indicators *)")
    crit_ids = [alm["id"] for alm in alarms_cfg if alm["is_critical"]]
    warn_ids = [alm["id"] for alm in alarms_cfg if not alm["is_critical"]]

    a("bCriticalAlarmLatched := " + " OR ".join([f"bAlarm_Latched_{cid}" for cid in crit_ids]) + ";")
    a("")
    a("bWarningAlarmActive := " + " OR ".join([f"bAlarm_Active_{wid}" for wid in warn_ids]) + ";")
    a("")

    return "\n".join(lines)

if __name__ == "__main__":
    content = generate_alarms()
    print(f"Generated Phase 5 Alarms: {len(content):,} characters, {len(content.splitlines()):,} lines")
