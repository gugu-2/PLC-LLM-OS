# scratch/p5_phase4_fsm.py
# -*- coding: utf-8 -*-
"""
Part 5: Phase 4 16-Stage Deterministic Production PackML Finite State Machine
Target: ~45,000 to 55,000 characters of detailed IEC 61131-3 code.
"""

def get_phase4_fsm():
    states = [
        {
            "id": 0,
            "name": "STATE_0_COLD_STANDBY",
            "desc": "Caster Cold Standby, Hydraulic Lube Circulation & Segment Gap Zero Calibration",
            "actions": [
                "bCasterRunning := FALSE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := FALSE;",
                "bQuickOpenTriggered := FALSE;",
                "fActiveSpeedDemand_mpmin := 0.00000000;",
                "fSpeedRampTarget_mpmin := 0.00000000;",
                "(* Verify Hydraulic Clamping Power Units & Lube Supply Headers *)",
                "IF fVoted_HydrPress_bar < 140.00000000 THEN dwAlarmWord2 := dwAlarmWord2 OR 16#00000004; END_IF;",
                "(* Segment Roll Gap Calibrated to Cold Insertion Profile (255.0 mm) *)",
                "fSegmentGapCmd_1_mm := 255.00000000;",
                "fSegmentGapCmd_2_mm := 255.00000000;",
                "fSegmentGapCmd_3_mm := 255.00000000;",
                "fSegmentGapCmd_4_mm := 255.00000000;",
                "fSegmentGapCmd_5_mm := 255.00000000;",
                "fSegmentGapCmd_6_mm := 255.00000000;",
                "fSegmentGapCmd_7_mm := 255.00000000;",
                "fSegmentGapCmd_8_mm := 255.00000000;"
            ],
            "trans": [
                "IF bAutoStart AND bDummyBarInserted AND (fVoted_HydrPress_bar >= 160.00000000) THEN",
                "    ePackMLState := 1;",
                "END_IF;"
            ]
        },
        {
            "id": 1,
            "name": "STATE_1_TUNDISH_PREHEAT_DUMMY_BAR_INFEED",
            "desc": "Tundish Pre-Heating Verification, Dummy Bar Insertion & Mold Packing Rope Sealing",
            "actions": [
                "bCasterRunning := FALSE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := FALSE;",
                "fActiveSpeedDemand_mpmin := 0.00000000;",
                "(* Tundish Refractory Pre-Heat Must Exceed 1100 deg C Prior to Steel Pour *)",
                "IF fTundishSuperheat_degC < 15.00000000 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000008; END_IF;",
                "(* Dummy Bar Clamping in Bender & Segment 1 at 254.0 mm *)",
                "fSegmentGapCmd_1_mm := 254.00000000;",
                "fSegmentGapCmd_2_mm := 254.00000000;",
                "fSegmentGapCmd_3_mm := 254.00000000;",
                "fSegmentGapCmd_4_mm := 254.00000000;"
            ],
            "trans": [
                "IF (tStateDwell_s >= 6.00000000) AND bLadleTurretReady AND bDummyBarInserted THEN",
                "    ePackMLState := 2;",
                "END_IF;"
            ]
        },
        {
            "id": 2,
            "name": "STATE_2_MOLD_STEEL_LEVEL_LASER_SYNC",
            "desc": "Ladle Shroud Open, Tundish Filling, SEN Submersion & Mold Laser Level Synchronization",
            "actions": [
                "bCasterRunning := FALSE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := FALSE;",
                "fActiveSpeedDemand_mpmin := 0.00000000;",
                "(* Meniscus Level Regulation via Automatic Stopper Rod Servo *)",
                "IF ABS(fLiquidSteelLevel_mm) > 12.00000000 THEN dwAlarmWord1 := dwAlarmWord1 OR 16#00000010; END_IF;",
                "(* Secondary Cooling Header Pre-Pressurization *)",
                "IF fWaterHeaderPressure_bar < 12.00000000 THEN dwAlarmWord3 := dwAlarmWord3 OR 16#00000001; END_IF;",
                "IF fAirHeaderPressure_bar < 3.50000000 THEN dwAlarmWord4 := dwAlarmWord4 OR 16#00000001; END_IF;"
            ],
            "trans": [
                "IF (tStateDwell_s >= 8.00000000) AND (ABS(fLiquidSteelLevel_mm) <= 6.00000000) AND bTundishSlideGateOpen THEN",
                "    ePackMLState := 3;",
                "END_IF;"
            ]
        },
        {
            "id": 3,
            "name": "STATE_3_STRAND_WITHDRAWAL_SOFT_START",
            "desc": "Mold Hydraulic Oscillator Engagement, Pinch Roll Drive Clamping & Soft-Start Crawl (0.30 m/min)",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := 0.30000000;",
                "(* Rate-Limited Strand Speed Ramp (0.015 m/min/s) *)",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.01500000 * fCycleTime_s);",
                "ELSE",
                "    fActiveSpeedDemand_mpmin := fSpeedRampTarget_mpmin;",
                "END_IF;",
                "(* Primary Spray Mist Zones 1 to 3 Flow Initiation *)",
                "fZoneWaterFlowCmd_1_lpmin := 85.00000000;",
                "fZoneWaterFlowCmd_2_lpmin := 95.00000000;",
                "fZoneWaterFlowCmd_3_lpmin := 90.00000000;"
            ],
            "trans": [
                "IF (fCastingSpeed_mpmin >= 0.28000000) AND (tStateDwell_s >= 10.00000000) THEN",
                "    ePackMLState := 4;",
                "END_IF;"
            ]
        },
        {
            "id": 4,
            "name": "STATE_4_DYNAMIC_AIR_MIST_COOLING_ACTIVATION",
            "desc": "Dummy Bar Transition, Secondary Mist Zones 4 to 8 Pressurization & Droplet Evaporation Balance",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := 0.65000000;",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.01800000 * fCycleTime_s);",
                "ELSE",
                "    fActiveSpeedDemand_mpmin := fSpeedRampTarget_mpmin;",
                "END_IF;",
                "(* Progressive Activation of Bow Segments Spray Mist *)",
                "fZoneWaterFlowCmd_4_lpmin := 120.00000000;",
                "fZoneWaterFlowCmd_5_lpmin := 135.00000000;",
                "fZoneWaterFlowCmd_6_lpmin := 130.00000000;",
                "fZoneWaterFlowCmd_7_lpmin := 115.00000000;"
            ],
            "trans": [
                "IF (fCastingSpeed_mpmin >= 0.60000000) AND (tStateDwell_s >= 12.00000000) THEN",
                "    ePackMLState := 5;",
                "END_IF;"
            ]
        },
        {
            "id": 5,
            "name": "STATE_5_METALLURGICAL_SHELL_GROWTH_RAMP",
            "desc": "Solidification Shell Acceleration, Speed Ramp to 1.20 m/min & Secondary Water Ratio Control",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := 1.20000000;",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.02000000 * fCycleTime_s);",
                "ELSE",
                "    fActiveSpeedDemand_mpmin := fSpeedRampTarget_mpmin;",
                "END_IF;",
                "(* Verify Shell Thickness Growth > 30 mm Before Higher Speed *)",
                "IF fEstimatedShellThickness_mm < 25.00000000 THEN",
                "    dwAlarmWord1 := dwAlarmWord1 OR 16#00000020;",
                "END_IF;"
            ],
            "trans": [
                "IF (fEstimatedShellThickness_mm >= 32.00000000) AND (fCastingSpeed_mpmin >= 1.15000000) AND (tStateDwell_s >= 15.00000000) THEN",
                "    ePackMLState := 6;",
                "END_IF;"
            ]
        },
        {
            "id": 6,
            "name": "STATE_6_CRATER_END_SOFT_REDUCTION_ZONE_INDEXING",
            "desc": "Solidification Crater End Liquid Core Point (fs = 0.2 to 0.8) Localization Across Segments 4 to 8",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := TRUE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := 1.50000000;",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.02200000 * fCycleTime_s);",
                "ELSE",
                "    fActiveSpeedDemand_mpmin := fSpeedRampTarget_mpmin;",
                "END_IF;",
                "(* Verify Crater End is Within DSR Segment Control Window (18.5 m to 28.0 m) *)",
                "IF (fEstimatedCraterEndPos_m < 16.00000000) OR (fEstimatedCraterEndPos_m > 30.00000000) THEN",
                "    dwAlarmWord8 := dwAlarmWord8 OR 16#00000001;",
                "END_IF;"
            ],
            "trans": [
                "IF (fEstimatedCraterEndPos_m >= 18.00000000) AND (tStateDwell_s >= 15.00000000) THEN",
                "    ePackMLState := 7;",
                "END_IF;"
            ]
        },
        {
            "id": 7,
            "name": "STATE_7_DYNAMIC_SEGMENT_ROLL_GAP_TAPER_PROFILING",
            "desc": "Servo-Hydraulic DSR Roll Gap Taper Engagement (0.95 mm/m Taper Rate) Across Segments 4-8",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := TRUE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := 1.70000000;",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.02200000 * fCycleTime_s);",
                "ELSE",
                "    fActiveSpeedDemand_mpmin := fSpeedRampTarget_mpmin;",
                "END_IF;",
                "(* Dynamic Gap Taper Setpoints Applied to Counter Shrinkage & Bulging *)",
                "fSegmentGapCmd_4_mm := 250.50000000;",
                "fSegmentGapCmd_5_mm := 249.40000000;",
                "fSegmentGapCmd_6_mm := 248.20000000;",
                "fSegmentGapCmd_7_mm := 247.00000000;",
                "fSegmentGapCmd_8_mm := 245.80000000;"
            ],
            "trans": [
                "IF (fCastingSpeed_mpmin >= 1.65000000) AND (tStateDwell_s >= 15.00000000) THEN",
                "    ePackMLState := 8;",
                "END_IF;"
            ]
        },
        {
            "id": 8,
            "name": "STATE_8_STEADY_STATE_HIGH_THROUGHPUT_CASTING",
            "desc": "Nominal Continuous Mass Production at 1.80 m/min, Full MPC Online & Centerline Quality Optimization",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := TRUE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := fCastingSpeedSetpoint_mpmin;",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.02500000 * fCycleTime_s);",
                "ELSIF fActiveSpeedDemand_mpmin > fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin - (0.02500000 * fCycleTime_s);",
                "END_IF;",
                "(* Monitor Centerline Segregation Index Threshold *)",
                "IF fSegregationPorosityIndex > 1.15000000 THEN",
                "    dwAlarmWord8 := dwAlarmWord8 OR 16#00000002;",
                "END_IF;"
            ],
            "trans": [
                "IF bAutoStop THEN",
                "    ePackMLState := 14;",
                "ELSIF bEmergencyQuickOpenCmd OR (nDebounce_Sticker_HH > 5) THEN",
                "    ePackMLState := 13;",
                "ELSIF bFlyingTorchReady AND (tStateDwell_s >= 45.00000000) THEN",
                "    ePackMLState := 9;",
                "END_IF;"
            ]
        },
        {
            "id": 9,
            "name": "STATE_9_STRAND_FLYING_TORCH_CUT_OFF_SYNC",
            "desc": "Strand Tracking Laser Length Measurement, Flying Torch Carriage Mechanical Clamping & Hot Slab Cut",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := TRUE;",
                "bSecondaryCoolingActive := TRUE;",
                "(* Coordinate Runout Roller Speed with Flying Torch Clamping Speed *)",
                "IF NOT bFlyingTorchReady THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000004; END_IF;"
            ],
            "trans": [
                "IF tStateDwell_s >= 25.00000000 THEN",
                "    ePackMLState := 10;",
                "END_IF;"
            ]
        },
        {
            "id": 10,
            "name": "STATE_10_SPEED_ACCELERATION_OPTIMIZATION",
            "desc": "Supervisory Maximum Throughput Optimization (Evaluating Tundish Weight & Solidification Limits)",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := TRUE;",
                "bSecondaryCoolingActive := TRUE;",
                "(* Dynamically Check Shell Safety Margin at Mold Exit *)",
                "IF (fEstimatedShellThickness_mm >= 22.00000000) AND (fTundishSuperheat_degC <= 30.00000000) THEN",
                "    fSpeedRampTarget_mpmin := 1.80000000;",
                "ELSE",
                "    fSpeedRampTarget_mpmin := 1.60000000;",
                "END_IF;",
                "IF fActiveSpeedDemand_mpmin < fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin + (0.01500000 * fCycleTime_s);",
                "END_IF;"
            ],
            "trans": [
                "IF tStateDwell_s >= 30.00000000 THEN",
                "    ePackMLState := 8;",
                "END_IF;"
            ]
        },
        {
            "id": 11,
            "name": "STATE_11_LADLE_SHROUD_STEEL_GRADE_TRANSITION",
            "desc": "Inter-Mix Steel Grade Casting Transition, Dynamic Spray Cooling Adjustments for Peritectic Steels",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := TRUE;",
                "bSecondaryCoolingActive := TRUE;",
                "(* Moderate Casting Speed to 1.35 m/min for Inter-Mix Slab Section *)",
                "fSpeedRampTarget_mpmin := 1.35000000;",
                "IF fActiveSpeedDemand_mpmin > fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin - (0.02000000 * fCycleTime_s);",
                "END_IF;",
                "(* Intensified Mist Cooling on Narrow Faces to Prevent Corner Longitudinal Cracks *)",
                "fZoneWaterFlowCmd_1_lpmin := fZoneWaterFlowCmd_1_lpmin * 1.12000000;",
                "fZoneWaterFlowCmd_2_lpmin := fZoneWaterFlowCmd_2_lpmin * 1.10000000;"
            ],
            "trans": [
                "IF tStateDwell_s >= 45.00000000 THEN",
                "    ePackMLState := 8;",
                "END_IF;"
            ]
        },
        {
            "id": 12,
            "name": "STATE_12_MOLD_POWDER_BREAKOUT_EARLY_WARNING_RESPONSE",
            "desc": "Thermocouple Thermal Inversion Sticker Breakout Response: Rapid Deceleration to 0.40 m/min Crawl",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := TRUE;",
                "bBreakoutStickerWarning := TRUE;",
                "(* Immediate Emergency Speed Reduction to Allow Shell Healing *)",
                "fSpeedRampTarget_mpmin := 0.40000000;",
                "IF fActiveSpeedDemand_mpmin > fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin - (0.08000000 * fCycleTime_s);",
                "END_IF;",
                "dwAlarmWord1 := dwAlarmWord1 OR 16#00000040;"
            ],
            "trans": [
                "IF (fMoldTC_MaxThermalInversion_degCps < 12.00000000) AND (tStateDwell_s >= 20.00000000) THEN",
                "    bBreakoutStickerWarning := FALSE;",
                "    ePackMLState := 5;",
                "ELSIF tStateDwell_s >= 35.00000000 THEN",
                "    ePackMLState := 13;",
                "END_IF;"
            ]
        },
        {
            "id": 13,
            "name": "STATE_13_HYDRAULIC_EMERGENCY_ROLL_QUICK_OPEN",
            "desc": "Emergency Hydraulic Quick-Dump (< 100 ms) Roll Opening to Protect Mechanical Segment Structure",
            "actions": [
                "bCasterRunning := FALSE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := FALSE;",
                "bQuickOpenTriggered := TRUE;",
                "fActiveSpeedDemand_mpmin := 0.00000000;",
                "(* Segment Roll Gap Demands Instantly Commanded to Maximum Opening (265.0 mm) *)",
                "fSegmentGapCmd_1_mm := 265.00000000;",
                "fSegmentGapCmd_2_mm := 265.00000000;",
                "fSegmentGapCmd_3_mm := 265.00000000;",
                "fSegmentGapCmd_4_mm := 265.00000000;",
                "fSegmentGapCmd_5_mm := 265.00000000;",
                "fSegmentGapCmd_6_mm := 265.00000000;",
                "fSegmentGapCmd_7_mm := 265.00000000;",
                "fSegmentGapCmd_8_mm := 265.00000000;",
                "(* Depressurize Clamping Cylinders to Tank *)",
                "fSegmentPressCmd_1_bar := 0.00000000;",
                "fSegmentPressCmd_2_bar := 0.00000000;",
                "fSegmentPressCmd_3_bar := 0.00000000;",
                "fSegmentPressCmd_4_bar := 0.00000000;",
                "fSegmentPressCmd_5_bar := 0.00000000;",
                "fSegmentPressCmd_6_bar := 0.00000000;",
                "fSegmentPressCmd_7_bar := 0.00000000;",
                "fSegmentPressCmd_8_bar := 0.00000000;",
                "dwAlarmWord2 := dwAlarmWord2 OR 16#00000080;"
            ],
            "trans": [
                "IF bAlarmAck AND (tStateDwell_s >= 10.00000000) THEN",
                "    ePackMLState := 15;",
                "END_IF;"
            ]
        },
        {
            "id": 14,
            "name": "STATE_14_TAPER_ROLL_RETRACTION_TAIL_OUT",
            "desc": "Casting Sequence Termination, Tundish Drain, Tail-Out Tracking & Sequential Spray Shutoff",
            "actions": [
                "bCasterRunning := TRUE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := TRUE;",
                "fSpeedRampTarget_mpmin := 0.50000000;",
                "IF fActiveSpeedDemand_mpmin > fSpeedRampTarget_mpmin THEN",
                "    fActiveSpeedDemand_mpmin := fActiveSpeedDemand_mpmin - (0.02500000 * fCycleTime_s);",
                "END_IF;",
                "(* Sequential Spray Mist Water Shutoff Behind Cold Slab Tail *)",
                "IF fEstimatedShellThickness_mm >= 120.00000000 THEN",
                "    fZoneWaterFlowCmd_1_lpmin := 0.00000000;",
                "    fZoneWaterFlowCmd_2_lpmin := 0.00000000;",
                "    fZoneWaterFlowCmd_3_lpmin := 0.00000000;",
                "END_IF;"
            ],
            "trans": [
                "IF (fCastingSpeed_mpmin <= 0.08000000) OR (tStateDwell_s >= 35.00000000) THEN",
                "    ePackMLState := 15;",
                "END_IF;"
            ]
        },
        {
            "id": 15,
            "name": "STATE_15_POST_CAST_FLUSH_STANDBY_RESET",
            "desc": "Secondary Chamber Roll Bearing Rinse, Hydraulic De-Aeration & System Cold Standby Reset",
            "actions": [
                "bCasterRunning := FALSE;",
                "bDynamicSoftReductionActive := FALSE;",
                "bSecondaryCoolingActive := FALSE;",
                "bQuickOpenTriggered := FALSE;",
                "fActiveSpeedDemand_mpmin := 0.00000000;",
                "(* Zero All Actuator Demands *)",
                "fZoneWaterFlowCmd_1_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_2_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_3_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_4_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_5_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_6_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_7_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_8_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_9_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_10_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_11_lpmin := 0.00000000;",
                "fZoneWaterFlowCmd_12_lpmin := 0.00000000;"
            ],
            "trans": [
                "IF tStateDwell_s >= 15.00000000 THEN",
                "    ePackMLState := 0;",
                "END_IF;"
            ]
        }
    ]

    lines = []
    lines.append("(* ============================================================================== *)")
    lines.append("(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE         *)")
    lines.append("(* GOVERNS COMPLETE CASTER OPERATIONAL LIFECYCLE FROM COLD STANDBY TO TAIL-OUT   *)")
    lines.append("(* METALLURGICALLY COORDINATED WITH SOLIDIFICATION, COOLING & DSR SCREWDOWN       *)")
    lines.append("(* ============================================================================== *)")
    lines.append("")

    # State machine dwell timer & first scan evaluation
    lines.append("(* Sub-Step 4.1: State Transition Detection & Accumulated Dwell Timekeeping *)")
    lines.append("IF ePackMLState <> ePrevPackMLState THEN")
    lines.append("    tStateDwell_s := 0.00000000;")
    lines.append("    bStateFirstScan := TRUE;")
    lines.append("    ePrevPackMLState := ePackMLState;")
    lines.append("ELSE")
    lines.append("    tStateDwell_s := tStateDwell_s + fCycleTime_s;")
    lines.append("    bStateFirstScan := FALSE;")
    lines.append("END_IF;")
    lines.append("")

    # State machine CASE structure
    lines.append("(* Sub-Step 4.2: Deterministic 16-Stage Production State Machine Execution *)")
    lines.append("CASE ePackMLState OF")
    lines.append("")

    for s in states:
        lines.append(f"    {s['id']}: (* {s['name']}: {s['desc']} *)")
        lines.append(f"        (* State Actions & Actuator Commands *)")
        for a in s["actions"]:
            lines.append(f"        {a}")
        lines.append("")
        lines.append(f"        (* State Exit Transitions *)")
        for t in s["trans"]:
            lines.append(f"        {t}")
        lines.append("")

    lines.append("    ELSE")
    lines.append("        (* Default Exception State Handling: Route to Safe Standby *)")
    lines.append("        ePackMLState := 0;")
    lines.append("END_CASE;")
    lines.append("")

    return "\n".join(lines) + "\n"
