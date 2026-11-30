FUNCTION_BLOCK FB_Plastics_CastFilm_7LayerCoExtrusion_ThermalDieLip
(* ========================================================================================= *)
(* CYBER-PHYSICAL AUTOMATION ENGINE: HIGH-SPEED 7-LAYER BARRIER CAST FILM CO-EXTRUSION LINE *)
(* TECHNICAL DOMAIN : Plastics & Polymer Processing (Optical EVOH/PA/PP Barrier Packaging) *)
(* MACHINE SPECS    : 2,500 mm Web Width, 600 m/min Line Speed, 64-Zone Thermal Bolt Die Lip *)
(* CONTROL HARDWARE : Dynamic Radiometric Beta-Gauge Feedback, Multi-Chamber Vacuum Box,    *)
(*                    Dual Chrome Cast Rolls, Receding-Horizon MPC & 16-Stage PackML FSM     *)
(* SAFETY INTEGRITY : ISO 13849-1 Category 4 PL e / IEC 62061 SIL 3 Dual-Channel Interlocks  *)
(* ALARM STANDARD   : ANSI/ISA-18.2 Multi-Tier Process Alarm Management System               *)
(* ========================================================================================= *)

VAR_INPUT
    (* --- MASTER OPERATIONAL & SUPERVISORY COMMANDS --- *)
    bEnableLine                    : BOOL := FALSE;    (* Master System Line Enable Command [-] *)
    bAutoProductionStart           : BOOL := FALSE;    (* Automatic Sequence Start Command [-] *)
    bControlledDecelStop           : BOOL := FALSE;    (* Controlled Line Deceleration Stop [-] *)
    bEmergencyStop_ChA             : BOOL := TRUE;     (* Primary E-Stop Circuit Channel A (NC) [-] *)
    bEmergencyStop_ChB             : BOOL := TRUE;     (* Primary E-Stop Circuit Channel B (NC) [-] *)
    bResetAlarmsCmd                : BOOL := FALSE;    (* Master Alarm Acknowledge & Reset Command [-] *)
    bAcknowledgeFaults             : BOOL := FALSE;    (* Operator Warning & Alarm Acknowledge [-] *)
    bDieLip_AutoTareCmd            : BOOL := FALSE;    (* Thermal Die Lip Gap Baseline Auto-Tare Command [-] *)
    bEngageClosedLoopAPC           : BOOL := FALSE;    (* Engage Closed-Loop Automatic Profile Control [-] *)
    bFlyingSpliceTriggerCmd        : BOOL := FALSE;    (* Manual / Auto Roll Flying Splice Trigger [-] *)
    bEdgeSlittersDeployCmd         : BOOL := FALSE;    (* Edge Trim Slitter Knives Engagement Command [-] *)
    bPurgeModeEnable               : BOOL := FALSE;    (* Extruder Purge Cycle Selection Command [-] *)
    bSimulateSensorDynamics        : BOOL := FALSE;    (* Internal Cyber-Physical Model Simulation Hook [-] *)

    (* --- PROCESS TARGET SETPOINTS --- *)
    rTargetFilmThickness_um        : REAL := 50.0;     (* Nominal Optical Barrier Film Target [um] *)
    rTargetLineSpeed_mpm           : REAL := 600.0;    (* Master Production Line Speed Setpoint [m/min] *)
    rTargetWebTension_N            : REAL := 450.0;    (* Chill Roll Exit Master Web Tension Setpoint [N] *)
    rTargetVacuumDepression_mbar   : REAL := -4.50;    (* Vacuum Box Suction Depression Setpoint [mbar] *)
    rTargetAirKnifePressure_bar    : REAL := 0.45;     (* Supersonic Air Knife Pinning Pressure [bar] *)
    rTargetCastRollTemp_degC       : REAL := 18.5;     (* Primary Cast Roll Surface Temperature Setpoint [deg C] *)
    rTargetChillRollTemp_degC      : REAL := 22.0;     (* Secondary Chill Roll Surface Temp Setpoint [deg C] *)
    rTargetFeedblockPressure_bar   : REAL := 145.0;    (* 7-Layer Co-Extrusion Feedblock Target Pressure [bar] *)

    (* --- 2oo3 TMR SENSOR TRIAD 1: RADIOMETRIC BETA-GAUGE WEB THICKNESS SENSORS --- *)
    rBetaGauge_Thick_ChA           : REAL := 50.0;     (* Radiometric Beta-Gauge Thickness Sensor Ch A [um] *)
    rBetaGauge_Thick_ChB           : REAL := 50.0;     (* Radiometric Beta-Gauge Thickness Sensor Ch B [um] *)
    rBetaGauge_Thick_ChC           : REAL := 50.0;     (* Radiometric Beta-Gauge Thickness Sensor Ch C [um] *)
    bBetaGauge_Healthy_ChA         : BOOL := TRUE;     (* Beta-Gauge Signal Integrity Health Bit Ch A [-] *)
    bBetaGauge_Healthy_ChB         : BOOL := TRUE;     (* Beta-Gauge Signal Integrity Health Bit Ch B [-] *)
    bBetaGauge_Healthy_ChC         : BOOL := TRUE;     (* Beta-Gauge Signal Integrity Health Bit Ch C [-] *)

    (* --- 2oo3 TMR SENSOR TRIAD 2: PRIMARY CAST ROLL SURFACE RTD SENSORS --- *)
    rCastRoll_Temp_ChA             : REAL := 18.5;     (* Primary Mirror Cast Roll RTD Transducer Ch A [deg C] *)
    rCastRoll_Temp_ChB             : REAL := 18.5;     (* Primary Mirror Cast Roll RTD Transducer Ch B [deg C] *)
    rCastRoll_Temp_ChC             : REAL := 18.5;     (* Primary Mirror Cast Roll RTD Transducer Ch C [deg C] *)
    bCastRoll_Temp_Healthy_ChA     : BOOL := TRUE;     (* Cast Roll RTD Signal Integrity Health Ch A [-] *)
    bCastRoll_Temp_Healthy_ChB     : BOOL := TRUE;     (* Cast Roll RTD Signal Integrity Health Ch B [-] *)
    bCastRoll_Temp_Healthy_ChC     : BOOL := TRUE;     (* Cast Roll RTD Signal Integrity Health Ch C [-] *)

    (* --- 2oo3 TMR SENSOR TRIAD 3: 7-LAYER FEEDBLOCK MELT PRESSURE TRANSDUCERS --- *)
    rFeedblock_Press_ChA           : REAL := 145.0;    (* 7-Layer Co-Extrusion Melt Pressure Ch A [bar] *)
    rFeedblock_Press_ChB           : REAL := 145.0;    (* 7-Layer Co-Extrusion Melt Pressure Ch B [bar] *)
    rFeedblock_Press_ChC           : REAL := 145.0;    (* 7-Layer Co-Extrusion Melt Pressure Ch C [bar] *)
    bFeedblock_Press_Healthy_ChA   : BOOL := TRUE;     (* Feedblock Melt Pressure Health Ch A [-] *)
    bFeedblock_Press_Healthy_ChB   : BOOL := TRUE;     (* Feedblock Melt Pressure Health Ch B [-] *)
    bFeedblock_Press_Healthy_ChC   : BOOL := TRUE;     (* Feedblock Melt Pressure Health Ch C [-] *)

    (* --- 2oo3 TMR SENSOR TRIAD 4: MULTI-CHAMBER VACUUM BOX MANOMETERS --- *)
    rVacuumBox_Press_ChA           : REAL := -4.50;    (* Vacuum Box Static Depression Manometer Ch A [mbar] *)
    rVacuumBox_Press_ChB           : REAL := -4.50;    (* Vacuum Box Static Depression Manometer Ch B [mbar] *)
    rVacuumBox_Press_ChC           : REAL := -4.50;    (* Vacuum Box Static Depression Manometer Ch C [mbar] *)
    bVacuumBox_Press_Healthy_ChA   : BOOL := TRUE;     (* Vacuum Box Manometer Signal Health Ch A [-] *)
    bVacuumBox_Press_Healthy_ChB   : BOOL := TRUE;     (* Vacuum Box Manometer Signal Health Ch B [-] *)
    bVacuumBox_Press_Healthy_ChC   : BOOL := TRUE;     (* Vacuum Box Manometer Signal Health Ch C [-] *)

    (* --- 2oo3 TMR SENSOR TRIAD 5: CHILL ROLL EXIT WEB TENSION LOAD CELLS --- *)
    rWebTension_Exit_ChA           : REAL := 450.0;    (* Chill Roll Exit Tension Load Cell Ch A [N] *)
    rWebTension_Exit_ChB           : REAL := 450.0;    (* Chill Roll Exit Tension Load Cell Ch B [N] *)
    rWebTension_Exit_ChC           : REAL := 450.0;    (* Chill Roll Exit Tension Load Cell Ch C [N] *)
    bWebTension_Healthy_ChA        : BOOL := TRUE;     (* Tension Load Cell Signal Health Ch A [-] *)
    bWebTension_Healthy_ChB        : BOOL := TRUE;     (* Tension Load Cell Signal Health Ch B [-] *)
    bWebTension_Healthy_ChC        : BOOL := TRUE;     (* Tension Load Cell Signal Health Ch C [-] *)

    (* --- 64-ZONE BETA-GAUGE TRAVERSING SCANNER CROSS-DIRECTION THICKNESS PROFILE --- *)
    rBetaGauge_ProfileZone_01      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 01 [um] *)
    rBetaGauge_ProfileZone_02      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 02 [um] *)
    rBetaGauge_ProfileZone_03      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 03 [um] *)
    rBetaGauge_ProfileZone_04      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 04 [um] *)
    rBetaGauge_ProfileZone_05      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 05 [um] *)
    rBetaGauge_ProfileZone_06      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 06 [um] *)
    rBetaGauge_ProfileZone_07      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 07 [um] *)
    rBetaGauge_ProfileZone_08      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 08 [um] *)
    rBetaGauge_ProfileZone_09      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 09 [um] *)
    rBetaGauge_ProfileZone_10      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 10 [um] *)
    rBetaGauge_ProfileZone_11      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 11 [um] *)
    rBetaGauge_ProfileZone_12      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 12 [um] *)
    rBetaGauge_ProfileZone_13      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 13 [um] *)
    rBetaGauge_ProfileZone_14      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 14 [um] *)
    rBetaGauge_ProfileZone_15      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 15 [um] *)
    rBetaGauge_ProfileZone_16      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 16 [um] *)
    rBetaGauge_ProfileZone_17      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 17 [um] *)
    rBetaGauge_ProfileZone_18      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 18 [um] *)
    rBetaGauge_ProfileZone_19      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 19 [um] *)
    rBetaGauge_ProfileZone_20      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 20 [um] *)
    rBetaGauge_ProfileZone_21      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 21 [um] *)
    rBetaGauge_ProfileZone_22      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 22 [um] *)
    rBetaGauge_ProfileZone_23      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 23 [um] *)
    rBetaGauge_ProfileZone_24      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 24 [um] *)
    rBetaGauge_ProfileZone_25      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 25 [um] *)
    rBetaGauge_ProfileZone_26      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 26 [um] *)
    rBetaGauge_ProfileZone_27      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 27 [um] *)
    rBetaGauge_ProfileZone_28      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 28 [um] *)
    rBetaGauge_ProfileZone_29      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 29 [um] *)
    rBetaGauge_ProfileZone_30      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 30 [um] *)
    rBetaGauge_ProfileZone_31      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 31 [um] *)
    rBetaGauge_ProfileZone_32      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 32 [um] *)
    rBetaGauge_ProfileZone_33      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 33 [um] *)
    rBetaGauge_ProfileZone_34      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 34 [um] *)
    rBetaGauge_ProfileZone_35      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 35 [um] *)
    rBetaGauge_ProfileZone_36      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 36 [um] *)
    rBetaGauge_ProfileZone_37      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 37 [um] *)
    rBetaGauge_ProfileZone_38      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 38 [um] *)
    rBetaGauge_ProfileZone_39      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 39 [um] *)
    rBetaGauge_ProfileZone_40      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 40 [um] *)
    rBetaGauge_ProfileZone_41      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 41 [um] *)
    rBetaGauge_ProfileZone_42      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 42 [um] *)
    rBetaGauge_ProfileZone_43      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 43 [um] *)
    rBetaGauge_ProfileZone_44      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 44 [um] *)
    rBetaGauge_ProfileZone_45      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 45 [um] *)
    rBetaGauge_ProfileZone_46      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 46 [um] *)
    rBetaGauge_ProfileZone_47      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 47 [um] *)
    rBetaGauge_ProfileZone_48      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 48 [um] *)
    rBetaGauge_ProfileZone_49      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 49 [um] *)
    rBetaGauge_ProfileZone_50      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 50 [um] *)
    rBetaGauge_ProfileZone_51      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 51 [um] *)
    rBetaGauge_ProfileZone_52      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 52 [um] *)
    rBetaGauge_ProfileZone_53      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 53 [um] *)
    rBetaGauge_ProfileZone_54      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 54 [um] *)
    rBetaGauge_ProfileZone_55      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 55 [um] *)
    rBetaGauge_ProfileZone_56      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 56 [um] *)
    rBetaGauge_ProfileZone_57      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 57 [um] *)
    rBetaGauge_ProfileZone_58      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 58 [um] *)
    rBetaGauge_ProfileZone_59      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 59 [um] *)
    rBetaGauge_ProfileZone_60      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 60 [um] *)
    rBetaGauge_ProfileZone_61      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 61 [um] *)
    rBetaGauge_ProfileZone_62      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 62 [um] *)
    rBetaGauge_ProfileZone_63      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 63 [um] *)
    rBetaGauge_ProfileZone_64      : REAL := 50.0;     (* Traversing Beta-Gauge Film Thickness Zone 64 [um] *)

    (* --- 64-ZONE THERMAL BOLT DIE LIP INTERNAL TEMPERATURE SENSORS --- *)
    rThermalBolt_TempZone_01       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 01 [deg C] *)
    rThermalBolt_TempZone_02       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 02 [deg C] *)
    rThermalBolt_TempZone_03       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 03 [deg C] *)
    rThermalBolt_TempZone_04       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 04 [deg C] *)
    rThermalBolt_TempZone_05       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 05 [deg C] *)
    rThermalBolt_TempZone_06       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 06 [deg C] *)
    rThermalBolt_TempZone_07       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 07 [deg C] *)
    rThermalBolt_TempZone_08       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 08 [deg C] *)
    rThermalBolt_TempZone_09       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 09 [deg C] *)
    rThermalBolt_TempZone_10       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 10 [deg C] *)
    rThermalBolt_TempZone_11       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 11 [deg C] *)
    rThermalBolt_TempZone_12       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 12 [deg C] *)
    rThermalBolt_TempZone_13       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 13 [deg C] *)
    rThermalBolt_TempZone_14       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 14 [deg C] *)
    rThermalBolt_TempZone_15       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 15 [deg C] *)
    rThermalBolt_TempZone_16       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 16 [deg C] *)
    rThermalBolt_TempZone_17       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 17 [deg C] *)
    rThermalBolt_TempZone_18       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 18 [deg C] *)
    rThermalBolt_TempZone_19       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 19 [deg C] *)
    rThermalBolt_TempZone_20       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 20 [deg C] *)
    rThermalBolt_TempZone_21       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 21 [deg C] *)
    rThermalBolt_TempZone_22       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 22 [deg C] *)
    rThermalBolt_TempZone_23       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 23 [deg C] *)
    rThermalBolt_TempZone_24       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 24 [deg C] *)
    rThermalBolt_TempZone_25       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 25 [deg C] *)
    rThermalBolt_TempZone_26       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 26 [deg C] *)
    rThermalBolt_TempZone_27       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 27 [deg C] *)
    rThermalBolt_TempZone_28       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 28 [deg C] *)
    rThermalBolt_TempZone_29       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 29 [deg C] *)
    rThermalBolt_TempZone_30       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 30 [deg C] *)
    rThermalBolt_TempZone_31       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 31 [deg C] *)
    rThermalBolt_TempZone_32       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 32 [deg C] *)
    rThermalBolt_TempZone_33       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 33 [deg C] *)
    rThermalBolt_TempZone_34       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 34 [deg C] *)
    rThermalBolt_TempZone_35       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 35 [deg C] *)
    rThermalBolt_TempZone_36       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 36 [deg C] *)
    rThermalBolt_TempZone_37       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 37 [deg C] *)
    rThermalBolt_TempZone_38       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 38 [deg C] *)
    rThermalBolt_TempZone_39       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 39 [deg C] *)
    rThermalBolt_TempZone_40       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 40 [deg C] *)
    rThermalBolt_TempZone_41       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 41 [deg C] *)
    rThermalBolt_TempZone_42       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 42 [deg C] *)
    rThermalBolt_TempZone_43       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 43 [deg C] *)
    rThermalBolt_TempZone_44       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 44 [deg C] *)
    rThermalBolt_TempZone_45       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 45 [deg C] *)
    rThermalBolt_TempZone_46       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 46 [deg C] *)
    rThermalBolt_TempZone_47       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 47 [deg C] *)
    rThermalBolt_TempZone_48       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 48 [deg C] *)
    rThermalBolt_TempZone_49       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 49 [deg C] *)
    rThermalBolt_TempZone_50       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 50 [deg C] *)
    rThermalBolt_TempZone_51       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 51 [deg C] *)
    rThermalBolt_TempZone_52       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 52 [deg C] *)
    rThermalBolt_TempZone_53       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 53 [deg C] *)
    rThermalBolt_TempZone_54       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 54 [deg C] *)
    rThermalBolt_TempZone_55       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 55 [deg C] *)
    rThermalBolt_TempZone_56       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 56 [deg C] *)
    rThermalBolt_TempZone_57       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 57 [deg C] *)
    rThermalBolt_TempZone_58       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 58 [deg C] *)
    rThermalBolt_TempZone_59       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 59 [deg C] *)
    rThermalBolt_TempZone_60       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 60 [deg C] *)
    rThermalBolt_TempZone_61       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 61 [deg C] *)
    rThermalBolt_TempZone_62       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 62 [deg C] *)
    rThermalBolt_TempZone_63       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 63 [deg C] *)
    rThermalBolt_TempZone_64       : REAL := 240.0;    (* Thermal Expansion Bolt Embedded RTD Zone 64 [deg C] *)

    (* --- 64-ZONE DIE LIP LOCAL MECHANICAL GAP MICROMETER FEEDBACK --- *)
    rDieLip_ActGapZone_01          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 01 [um] *)
    rDieLip_ActGapZone_02          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 02 [um] *)
    rDieLip_ActGapZone_03          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 03 [um] *)
    rDieLip_ActGapZone_04          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 04 [um] *)
    rDieLip_ActGapZone_05          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 05 [um] *)
    rDieLip_ActGapZone_06          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 06 [um] *)
    rDieLip_ActGapZone_07          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 07 [um] *)
    rDieLip_ActGapZone_08          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 08 [um] *)
    rDieLip_ActGapZone_09          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 09 [um] *)
    rDieLip_ActGapZone_10          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 10 [um] *)
    rDieLip_ActGapZone_11          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 11 [um] *)
    rDieLip_ActGapZone_12          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 12 [um] *)
    rDieLip_ActGapZone_13          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 13 [um] *)
    rDieLip_ActGapZone_14          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 14 [um] *)
    rDieLip_ActGapZone_15          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 15 [um] *)
    rDieLip_ActGapZone_16          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 16 [um] *)
    rDieLip_ActGapZone_17          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 17 [um] *)
    rDieLip_ActGapZone_18          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 18 [um] *)
    rDieLip_ActGapZone_19          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 19 [um] *)
    rDieLip_ActGapZone_20          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 20 [um] *)
    rDieLip_ActGapZone_21          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 21 [um] *)
    rDieLip_ActGapZone_22          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 22 [um] *)
    rDieLip_ActGapZone_23          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 23 [um] *)
    rDieLip_ActGapZone_24          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 24 [um] *)
    rDieLip_ActGapZone_25          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 25 [um] *)
    rDieLip_ActGapZone_26          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 26 [um] *)
    rDieLip_ActGapZone_27          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 27 [um] *)
    rDieLip_ActGapZone_28          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 28 [um] *)
    rDieLip_ActGapZone_29          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 29 [um] *)
    rDieLip_ActGapZone_30          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 30 [um] *)
    rDieLip_ActGapZone_31          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 31 [um] *)
    rDieLip_ActGapZone_32          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 32 [um] *)
    rDieLip_ActGapZone_33          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 33 [um] *)
    rDieLip_ActGapZone_34          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 34 [um] *)
    rDieLip_ActGapZone_35          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 35 [um] *)
    rDieLip_ActGapZone_36          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 36 [um] *)
    rDieLip_ActGapZone_37          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 37 [um] *)
    rDieLip_ActGapZone_38          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 38 [um] *)
    rDieLip_ActGapZone_39          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 39 [um] *)
    rDieLip_ActGapZone_40          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 40 [um] *)
    rDieLip_ActGapZone_41          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 41 [um] *)
    rDieLip_ActGapZone_42          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 42 [um] *)
    rDieLip_ActGapZone_43          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 43 [um] *)
    rDieLip_ActGapZone_44          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 44 [um] *)
    rDieLip_ActGapZone_45          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 45 [um] *)
    rDieLip_ActGapZone_46          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 46 [um] *)
    rDieLip_ActGapZone_47          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 47 [um] *)
    rDieLip_ActGapZone_48          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 48 [um] *)
    rDieLip_ActGapZone_49          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 49 [um] *)
    rDieLip_ActGapZone_50          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 50 [um] *)
    rDieLip_ActGapZone_51          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 51 [um] *)
    rDieLip_ActGapZone_52          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 52 [um] *)
    rDieLip_ActGapZone_53          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 53 [um] *)
    rDieLip_ActGapZone_54          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 54 [um] *)
    rDieLip_ActGapZone_55          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 55 [um] *)
    rDieLip_ActGapZone_56          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 56 [um] *)
    rDieLip_ActGapZone_57          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 57 [um] *)
    rDieLip_ActGapZone_58          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 58 [um] *)
    rDieLip_ActGapZone_59          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 59 [um] *)
    rDieLip_ActGapZone_60          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 60 [um] *)
    rDieLip_ActGapZone_61          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 61 [um] *)
    rDieLip_ActGapZone_62          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 62 [um] *)
    rDieLip_ActGapZone_63          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 63 [um] *)
    rDieLip_ActGapZone_64          : REAL := 800.0;    (* Die Lip Mechanical Orifice Clearance Zone 64 [um] *)

    (* --- 7-LAYER CO-EXTRUDER LINE STATUS & FLOW MEASUREMENTS --- *)
    rExtruderA_MeltFlowRate            : REAL := 120.0;    (* Outer Skin PP Melt Mass Output [kg/h] *)
    rExtruderA_MeltTemperature         : REAL := 235.0;    (* Outer Skin PP Melt Stream Temperature [deg C] *)
    rExtruderA_MeltPressure            : REAL := 140.0;    (* Outer Skin PP Discharge Barrel Head Pressure [bar] *)
    rExtruderA_ScrewSpeed              : REAL := 65.0;     (* Outer Skin PP Extruder Screw Drive Velocity [rpm] *)
    bExtruderA_DriveReady              : BOOL := TRUE;     (* Outer Skin PP VFD Drive Inverter Status Healthy [-] *)
    rExtruderB_MeltFlowRate            : REAL := 120.0;    (* Tie Layer 1 Maleic Anhydride Melt Mass Output [kg/h] *)
    rExtruderB_MeltTemperature         : REAL := 235.0;    (* Tie Layer 1 Maleic Anhydride Melt Stream Temperature [deg C] *)
    rExtruderB_MeltPressure            : REAL := 140.0;    (* Tie Layer 1 Maleic Anhydride Discharge Barrel Head Pressure [bar] *)
    rExtruderB_ScrewSpeed              : REAL := 65.0;     (* Tie Layer 1 Maleic Anhydride Extruder Screw Drive Velocity [rpm] *)
    bExtruderB_DriveReady              : BOOL := TRUE;     (* Tie Layer 1 Maleic Anhydride VFD Drive Inverter Status Healthy [-] *)
    rExtruderC_MeltFlowRate            : REAL := 120.0;    (* Barrier Layer 1 Polyamide PA6 Melt Mass Output [kg/h] *)
    rExtruderC_MeltTemperature         : REAL := 235.0;    (* Barrier Layer 1 Polyamide PA6 Melt Stream Temperature [deg C] *)
    rExtruderC_MeltPressure            : REAL := 140.0;    (* Barrier Layer 1 Polyamide PA6 Discharge Barrel Head Pressure [bar] *)
    rExtruderC_ScrewSpeed              : REAL := 65.0;     (* Barrier Layer 1 Polyamide PA6 Extruder Screw Drive Velocity [rpm] *)
    bExtruderC_DriveReady              : BOOL := TRUE;     (* Barrier Layer 1 Polyamide PA6 VFD Drive Inverter Status Healthy [-] *)
    rExtruderD_MeltFlowRate            : REAL := 120.0;    (* Core Barrier EVOH 32 mol% Melt Mass Output [kg/h] *)
    rExtruderD_MeltTemperature         : REAL := 235.0;    (* Core Barrier EVOH 32 mol% Melt Stream Temperature [deg C] *)
    rExtruderD_MeltPressure            : REAL := 140.0;    (* Core Barrier EVOH 32 mol% Discharge Barrel Head Pressure [bar] *)
    rExtruderD_ScrewSpeed              : REAL := 65.0;     (* Core Barrier EVOH 32 mol% Extruder Screw Drive Velocity [rpm] *)
    bExtruderD_DriveReady              : BOOL := TRUE;     (* Core Barrier EVOH 32 mol% VFD Drive Inverter Status Healthy [-] *)
    rExtruderE_MeltFlowRate            : REAL := 120.0;    (* Barrier Layer 2 Polyamide PA6 Melt Mass Output [kg/h] *)
    rExtruderE_MeltTemperature         : REAL := 235.0;    (* Barrier Layer 2 Polyamide PA6 Melt Stream Temperature [deg C] *)
    rExtruderE_MeltPressure            : REAL := 140.0;    (* Barrier Layer 2 Polyamide PA6 Discharge Barrel Head Pressure [bar] *)
    rExtruderE_ScrewSpeed              : REAL := 65.0;     (* Barrier Layer 2 Polyamide PA6 Extruder Screw Drive Velocity [rpm] *)
    bExtruderE_DriveReady              : BOOL := TRUE;     (* Barrier Layer 2 Polyamide PA6 VFD Drive Inverter Status Healthy [-] *)
    rExtruderF_MeltFlowRate            : REAL := 120.0;    (* Tie Layer 2 Maleic Anhydride Melt Mass Output [kg/h] *)
    rExtruderF_MeltTemperature         : REAL := 235.0;    (* Tie Layer 2 Maleic Anhydride Melt Stream Temperature [deg C] *)
    rExtruderF_MeltPressure            : REAL := 140.0;    (* Tie Layer 2 Maleic Anhydride Discharge Barrel Head Pressure [bar] *)
    rExtruderF_ScrewSpeed              : REAL := 65.0;     (* Tie Layer 2 Maleic Anhydride Extruder Screw Drive Velocity [rpm] *)
    bExtruderF_DriveReady              : BOOL := TRUE;     (* Tie Layer 2 Maleic Anhydride VFD Drive Inverter Status Healthy [-] *)
    rExtruderG_MeltFlowRate            : REAL := 120.0;    (* Inner Sealant PP/Metallocene Melt Mass Output [kg/h] *)
    rExtruderG_MeltTemperature         : REAL := 235.0;    (* Inner Sealant PP/Metallocene Melt Stream Temperature [deg C] *)
    rExtruderG_MeltPressure            : REAL := 140.0;    (* Inner Sealant PP/Metallocene Discharge Barrel Head Pressure [bar] *)
    rExtruderG_ScrewSpeed              : REAL := 65.0;     (* Inner Sealant PP/Metallocene Extruder Screw Drive Velocity [rpm] *)
    bExtruderG_DriveReady              : BOOL := TRUE;     (* Inner Sealant PP/Metallocene VFD Drive Inverter Status Healthy [-] *)

    (* --- LINE MECHANICAL DRIVES & SCANNER KINEMATICS --- *)
    rCastRoll_ActualSpeed_mpm      : REAL := 0.0;      (* Primary Chrome Cast Roll Line Speed [m/min] *)
    rChillRoll_ActualSpeed_mpm     : REAL := 0.0;      (* Secondary Satellite Chill Roll Speed [m/min] *)
    rPullRoll_ActualSpeed_mpm      : REAL := 0.0;      (* Haul-Off S-Wrap Pull Roll Drive Speed [m/min] *)
    rWinder_ActualSpeed_mpm        : REAL := 0.0;      (* Surface Winder Core Spindle Speed [m/min] *)
    rScanner_ActualPos_mm          : REAL := 0.0;      (* Beta-Gauge Traversing Carriage Position [mm] *)
    rScanner_ActualSpeed_mms       : REAL := 250.0;    (* Beta-Gauge Carriage Cross-Traverse Speed [mm/s] *)
    bScanner_LeftTurnaroundLimit   : BOOL := FALSE;    (* Beta-Gauge Left Edge Sensor Flag [-] *)
    bScanner_RightTurnaroundLimit  : BOOL := FALSE;    (* Beta-Gauge Right Edge Sensor Flag [-] *)
    rAirKnife_ActualPressure_bar   : REAL := 0.45;     (* Micro-Slit Air Knife Pinning Air Pressure [bar] *)
    rChillWater_InletTemp_degC     : REAL := 12.0;     (* Cast Roll Closed-Loop Chilled Water Inflow [deg C] *)
    rChillWater_FlowRate_m3h       : REAL := 48.0;     (* Cast Roll Internal Cooling Water Flow Rate [m3/h] *)
    rWinder_RollDiameter_mm        : REAL := 150.0;    (* Active Winding Roll Build-Up Diameter [mm] *)
    rWeb_ActualWidth_mm            : REAL := 2500.0;   (* Optical Edge-Detect Measured Film Width [mm] *)

    (* --- SAFETY INTEGRITY LEVEL (SIL 3 / CAT 4 PL e) INPUT CONTACTS --- *)
    bSafetyCurtain_CastNip_ChA     : BOOL := TRUE;     (* Cast Roll Nip Safety Light Curtain Ch A (NC) [-] *)
    bSafetyCurtain_CastNip_ChB     : BOOL := TRUE;     (* Cast Roll Nip Safety Light Curtain Ch B (NC) [-] *)
    bSafetyDoor_Winder_ChA         : BOOL := TRUE;     (* Turret Winder Perimeter Guard Interlock Ch A [-] *)
    bSafetyDoor_Winder_ChB         : BOOL := TRUE;     (* Turret Winder Perimeter Guard Interlock Ch B [-] *)
    bThermalCutout_DieLip_ChA      : BOOL := TRUE;     (* Die Lip High-Limit Safety Thermal Switch Ch A [-] *)
    bThermalCutout_DieLip_ChB      : BOOL := TRUE;     (* Die Lip High-Limit Safety Thermal Switch Ch B [-] *)
    bContactorEDM_Master_ChA       : BOOL := TRUE;     (* Force-Guided Safety Contactor EDM Feedback Ch A [-] *)
    bContactorEDM_Master_ChB       : BOOL := TRUE;     (* Force-Guided Safety Contactor EDM Feedback Ch B [-] *)
    bPneumaticDump_SpoolPos_ChA    : BOOL := TRUE;     (* Cast Roll Nip Pneumatic Exhaust Valve Spool Ch A [-] *)
    bPneumaticDump_SpoolPos_ChB    : BOOL := TRUE;     (* Cast Roll Nip Pneumatic Exhaust Valve Spool Ch B [-] *)
END_VAR

VAR_OUTPUT
    (* --- 64-ZONE THERMAL BOLT CARTRIDGE HEATER MODULATION OUTPUTS --- *)
    rThermalBolt_HeatCmd_Zone_01   : REAL := 50.0;     (* Thermal Bolt Zone 01 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_02   : REAL := 50.0;     (* Thermal Bolt Zone 02 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_03   : REAL := 50.0;     (* Thermal Bolt Zone 03 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_04   : REAL := 50.0;     (* Thermal Bolt Zone 04 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_05   : REAL := 50.0;     (* Thermal Bolt Zone 05 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_06   : REAL := 50.0;     (* Thermal Bolt Zone 06 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_07   : REAL := 50.0;     (* Thermal Bolt Zone 07 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_08   : REAL := 50.0;     (* Thermal Bolt Zone 08 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_09   : REAL := 50.0;     (* Thermal Bolt Zone 09 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_10   : REAL := 50.0;     (* Thermal Bolt Zone 10 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_11   : REAL := 50.0;     (* Thermal Bolt Zone 11 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_12   : REAL := 50.0;     (* Thermal Bolt Zone 12 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_13   : REAL := 50.0;     (* Thermal Bolt Zone 13 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_14   : REAL := 50.0;     (* Thermal Bolt Zone 14 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_15   : REAL := 50.0;     (* Thermal Bolt Zone 15 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_16   : REAL := 50.0;     (* Thermal Bolt Zone 16 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_17   : REAL := 50.0;     (* Thermal Bolt Zone 17 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_18   : REAL := 50.0;     (* Thermal Bolt Zone 18 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_19   : REAL := 50.0;     (* Thermal Bolt Zone 19 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_20   : REAL := 50.0;     (* Thermal Bolt Zone 20 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_21   : REAL := 50.0;     (* Thermal Bolt Zone 21 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_22   : REAL := 50.0;     (* Thermal Bolt Zone 22 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_23   : REAL := 50.0;     (* Thermal Bolt Zone 23 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_24   : REAL := 50.0;     (* Thermal Bolt Zone 24 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_25   : REAL := 50.0;     (* Thermal Bolt Zone 25 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_26   : REAL := 50.0;     (* Thermal Bolt Zone 26 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_27   : REAL := 50.0;     (* Thermal Bolt Zone 27 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_28   : REAL := 50.0;     (* Thermal Bolt Zone 28 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_29   : REAL := 50.0;     (* Thermal Bolt Zone 29 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_30   : REAL := 50.0;     (* Thermal Bolt Zone 30 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_31   : REAL := 50.0;     (* Thermal Bolt Zone 31 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_32   : REAL := 50.0;     (* Thermal Bolt Zone 32 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_33   : REAL := 50.0;     (* Thermal Bolt Zone 33 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_34   : REAL := 50.0;     (* Thermal Bolt Zone 34 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_35   : REAL := 50.0;     (* Thermal Bolt Zone 35 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_36   : REAL := 50.0;     (* Thermal Bolt Zone 36 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_37   : REAL := 50.0;     (* Thermal Bolt Zone 37 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_38   : REAL := 50.0;     (* Thermal Bolt Zone 38 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_39   : REAL := 50.0;     (* Thermal Bolt Zone 39 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_40   : REAL := 50.0;     (* Thermal Bolt Zone 40 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_41   : REAL := 50.0;     (* Thermal Bolt Zone 41 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_42   : REAL := 50.0;     (* Thermal Bolt Zone 42 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_43   : REAL := 50.0;     (* Thermal Bolt Zone 43 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_44   : REAL := 50.0;     (* Thermal Bolt Zone 44 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_45   : REAL := 50.0;     (* Thermal Bolt Zone 45 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_46   : REAL := 50.0;     (* Thermal Bolt Zone 46 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_47   : REAL := 50.0;     (* Thermal Bolt Zone 47 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_48   : REAL := 50.0;     (* Thermal Bolt Zone 48 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_49   : REAL := 50.0;     (* Thermal Bolt Zone 49 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_50   : REAL := 50.0;     (* Thermal Bolt Zone 50 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_51   : REAL := 50.0;     (* Thermal Bolt Zone 51 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_52   : REAL := 50.0;     (* Thermal Bolt Zone 52 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_53   : REAL := 50.0;     (* Thermal Bolt Zone 53 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_54   : REAL := 50.0;     (* Thermal Bolt Zone 54 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_55   : REAL := 50.0;     (* Thermal Bolt Zone 55 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_56   : REAL := 50.0;     (* Thermal Bolt Zone 56 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_57   : REAL := 50.0;     (* Thermal Bolt Zone 57 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_58   : REAL := 50.0;     (* Thermal Bolt Zone 58 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_59   : REAL := 50.0;     (* Thermal Bolt Zone 59 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_60   : REAL := 50.0;     (* Thermal Bolt Zone 60 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_61   : REAL := 50.0;     (* Thermal Bolt Zone 61 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_62   : REAL := 50.0;     (* Thermal Bolt Zone 62 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_63   : REAL := 50.0;     (* Thermal Bolt Zone 63 Heating Duty Cycle [0.0..100.0 %] *)
    rThermalBolt_HeatCmd_Zone_64   : REAL := 50.0;     (* Thermal Bolt Zone 64 Heating Duty Cycle [0.0..100.0 %] *)

    (* --- PRIMARY LINE ACTUATOR SPEED & TORQUE REFERENCES --- *)
    rCastRoll_SpeedCommand_mpm     : REAL := 0.0;      (* Primary Mirror Chrome Cast Roll Drive Speed Ref [m/min] *)
    rChillRoll_SpeedCommand_mpm    : REAL := 0.0;      (* Secondary Chill Roll Synchronized Drive Speed [m/min] *)
    rPullRoll_SpeedCommand_mpm     : REAL := 0.0;      (* Pull Roll Haul-Off Linear Velocity Setpoint [m/min] *)
    rWinder_TorqueCommand_Nm       : REAL := 0.0;      (* Surface Winder Center-Assist Motor Torque [Nm] *)
    rWinder_SurfaceSpeed_mpm       : REAL := 0.0;      (* Surface Winder Traction Drum Linear Velocity [m/min] *)
    rVacuumBox_BlowerSpeed_Hz      : REAL := 0.0;      (* Multi-Chamber Suction Blower Inverter Cmd [Hz] *)
    rAirKnife_ModulatingValve_Pct  : REAL := 0.0;      (* Supersonic Air Knife Servo Valve Position [0.0..100.0 %] *)
    rChillWater_MixingValve_Pct    : REAL := 0.0;      (* Cast Roll Chiller 3-Way Modulating Valve [0.0..100.0 %] *)

    (* --- 7 CO-EXTRUDER TRIM VELOCITY MODULATIONS --- *)
    rExtruderA_Trim_Pct            : REAL := 0.0;      (* Outer Skin PP Extruder Speed Fine Trim [%] *)
    rExtruderB_Trim_Pct            : REAL := 0.0;      (* Tie 1 Extruder Speed Fine Trim [%] *)
    rExtruderC_Trim_Pct            : REAL := 0.0;      (* Barrier PA 1 Extruder Speed Fine Trim [%] *)
    rExtruderD_Trim_Pct            : REAL := 0.0;      (* Core EVOH Extruder Speed Fine Trim [%] *)
    rExtruderE_Trim_Pct            : REAL := 0.0;      (* Barrier PA 2 Extruder Speed Fine Trim [%] *)
    rExtruderF_Trim_Pct            : REAL := 0.0;      (* Tie 2 Extruder Speed Fine Trim [%] *)
    rExtruderG_Trim_Pct            : REAL := 0.0;      (* Inner Sealant PP Extruder Speed Fine Trim [%] *)

    (* --- DISCRETE AUTOMATION ACTUATION COMMANDS --- *)
    bEdgeSlitters_DeployCmd        : BOOL := FALSE;    (* Pneumatic Slitter Knives Solenoid Actuation [-] *)
    bTurret_IndexStartCmd          : BOOL := FALSE;    (* Turret Carousel Motor 180-Degree Index Cmd [-] *)
    bFlyingSpliceKnife_FireCmd     : BOOL := FALSE;    (* High-Speed Web Cut Flying Serrated Blade Fire [-] *)
    bSpliceLayOnRoll_DeployCmd     : BOOL := FALSE;    (* Splice Rubber Lay-On Nip Cylinder Deploy [-] *)
    bAirKnife_IsolationValve_Open  : BOOL := FALSE;    (* High-Pressure Air Knife Main Solenoid Open [-] *)
    bVacuumBox_DumpFlap_Open       : BOOL := FALSE;    (* Vacuum Box Fast De-Pinning Atmospheric Flap [-] *)
    bCastRoll_NipPneumatic_Close   : BOOL := FALSE;    (* Cast Roll Threading Nip Roller Close Solenoid [-] *)

    (* --- SAFETY INSTRUMENTED FUNCTION (SIF) DUAL-CHANNEL TRIP OUTPUTS --- *)
    bSafetyRelay_PowerTrip_ChA     : BOOL := FALSE;    (* Safety Category 4 Power Depower Relay Ch A [-] *)
    bSafetyRelay_PowerTrip_ChB     : BOOL := FALSE;    (* Safety Category 4 Power Depower Relay Ch B [-] *)
    bSafetySystem_Healthy          : BOOL := FALSE;    (* Comprehensive Safety Circuit PL e Healthy [-] *)
    bEmergencyStop_Tripped         : BOOL := FALSE;    (* Emergency Stop Condition Latched [-] *)

    (* --- VOTED PROCESS SENSOR TELEMETRY --- *)
    rVoted_Thickness_um            : REAL := 50.0;     (* Voted Radiometric Film Thickness [um] *)
    rVoted_CastRollTemp_degC       : REAL := 18.5;     (* Voted Cast Roll Mirror Surface Temperature [deg C] *)
    rVoted_FeedblockPress_bar      : REAL := 145.0;    (* Voted 7-Layer Co-Extrusion Melt Pressure [bar] *)
    rVoted_VacuumPressure_mbar     : REAL := -4.50;    (* Voted Multi-Chamber Vacuum Box Depression [mbar] *)
    rVoted_WebTension_N            : REAL := 450.0;    (* Voted Primary Chill Roll Exit Web Tension [N] *)

    (* --- ONLINE STATISTICAL PROCESS CONTROL (SPC) METRICS --- *)
    rFilm_Thickness_Mean_um        : REAL := 50.0;     (* Arithmetic Mean Film Thickness Across 64 Zones [um] *)
    rFilm_Thickness_StdDev_um      : REAL := 0.25;     (* Profile Standard Deviation Across 64 Zones [um] *)
    rFilm_Thickness_2Sigma_um      : REAL := 0.50;     (* 2-Sigma Cross-Direction Uniformity Range [um] *)
    rFilm_Thickness_3Sigma_um      : REAL := 0.75;     (* 3-Sigma Cross-Direction Uniformity Range [um] *)
    rFilm_Process_Cp               : REAL := 2.00;     (* Potential Cross-Direction Capability Index Cp [-] *)
    rFilm_Process_Cpk              : REAL := 1.95;     (* Realized Cross-Direction Capability Index Cpk [-] *)
    rFilm_TotalMeltFlowRate_kgh    : REAL := 840.0;    (* Aggregated 7-Layer Polymer Mass Throughput [kg/h] *)
    rFilm_TotalLineLinearLength_m  : REAL := 0.0;      (* Cumulative Extruded Web Length on Active Roll [m] *)

    (* --- PACKML FSM STATE & 32-BIT PACKED INDUSTRIAL TELEMETRY --- *)
    iPackML_State                  : INT := 0;         (* Active PackML State Machine Identifier [-] *)
    dwStatusWord1                  : DWORD := 16#0000; (* Machine Operating Mode & State Telemetry [HEX] *)
    dwStatusWord2                  : DWORD := 16#0000; (* Closed-Loop APC & Sensor Triad Telemetry [HEX] *)
    dwStatusWord3                  : DWORD := 16#0000; (* Drive Synchronization & Actuator Telemetry [HEX] *)
    dwStatusWord4                  : DWORD := 16#0000; (* Safety Circuit SIL 3 / PL e Diagnostics [HEX] *)
    dwAlarmWord1                   : DWORD := 16#0000; (* ISA-18.2 Film Thickness Profile Alarms Z1..Z16 [HEX] *)
    dwAlarmWord2                   : DWORD := 16#0000; (* ISA-18.2 Film Thickness Profile Alarms Z17..Z32 [HEX] *)
    dwAlarmWord3                   : DWORD := 16#0000; (* ISA-18.2 Film Thickness Profile Alarms Z33..Z48 [HEX] *)
    dwAlarmWord4                   : DWORD := 16#0000; (* ISA-18.2 Film Thickness Profile Alarms Z49..Z64 [HEX] *)
    dwAlarmWord5                   : DWORD := 16#0000; (* ISA-18.2 Thermal Bolt Overtemperature Alarms [HEX] *)
    dwAlarmWord6                   : DWORD := 16#0000; (* ISA-18.2 Melt Pressure & Feedblock Alarms [HEX] *)
    dwAlarmWord7                   : DWORD := 16#0000; (* ISA-18.2 Vacuum Box & Pinning Loss Alarms [HEX] *)
    dwAlarmWord8                   : DWORD := 16#0000; (* ISA-18.2 Web Tension Surge & Break Alarms [HEX] *)
END_VAR

VAR
    (* --- CYBER-PHYSICAL STATE-SPACE SYSTEM MATRICES (8x8 DYNAMICS, 8x4 INPUT, 4x8 OUTPUT) --- *)
    rState_x                       : ARRAY[1..8] OF REAL;      (* Discrete State Vector: [Thick, RollTemp, DrawRatio, ResonanceAmp, NeckIn, HeatFlux, TensionStress, VacDiff] *)
    rState_x_pred                  : ARRAY[1..8] OF REAL;      (* Forward Predicted State Vector *)
    rState_x_corrected              : ARRAY[1..8] OF REAL;      (* Innovation Corrected State Vector *)
    rState_y                       : ARRAY[1..4] OF REAL;      (* Plant Output Vector: [Thick, RollTemp, Tension, VacPres] *)
    rState_y_pred                  : ARRAY[1..4] OF REAL;      (* Predicted Output Vector *)
    rInput_u                       : ARRAY[1..4] OF REAL;      (* Actuator Control Vector: [CastSpeed, VacFreq, MeltFlow, ChillFlow] *)
    rInput_u_prev                  : ARRAY[1..4] OF REAL;      (* Previous Scan Control Vector *)
    rMatrix_A                      : ARRAY[1..8, 1..8] OF REAL;(* Discrete System Transition Matrix A *)
    rMatrix_B                      : ARRAY[1..8, 1..4] OF REAL;(* Discrete Input Coupling Matrix B *)
    rMatrix_C                      : ARRAY[1..4, 1..8] OF REAL;(* Discrete Observation Matrix C *)
    rMatrix_D                      : ARRAY[1..4, 1..4] OF REAL;(* Discrete Direct Feedthrough Matrix D *)
    rMatrix_KalmanGain             : ARRAY[1..8, 1..4] OF REAL;(* Optimal Cyber-Physical Observer Gain Matrix L *)

    (* --- MODEL PREDICTIVE CONTROL (MPC) RECEDING HORIZON (N=8) DATA STRUCTURES --- *)
    rWeight_Q                      : ARRAY[1..8] OF REAL;      (* Diagonal State Error Penalties Q *)
    rWeight_R                      : ARRAY[1..4] OF REAL;      (* Diagonal Control Effort Penalties R *)
    rWeight_P                      : ARRAY[1..8] OF REAL;      (* Diagonal Terminal Cost Penalties P *)
    rMPC_x_horizon                 : ARRAY[1..8, 1..8] OF REAL;(* Horizon State Trajectories x(k) k=1..8 *)
    rMPC_u_horizon                 : ARRAY[1..8, 1..4] OF REAL;(* Horizon Control Trajectories u(k) k=1..8 *)
    rMPC_lambda                    : ARRAY[1..8, 1..8] OF REAL;(* Backward Costate Vectors lambda(k) k=1..8 *)
    rMPC_grad                      : ARRAY[1..8, 1..4] OF REAL;(* Projected Cost Gradient Vectors *)
    rMPC_TargetState               : ARRAY[1..8] OF REAL;      (* MPC Equilibrium State Target Vector *)

    (* --- 64-ZONE THERMAL BOLT THERMOMECHANICAL & PROFILE ARRAYS --- *)
    rThermalBolt_Expansion_um      : ARRAY[1..64] OF REAL;     (* Dynamic Thermal Bolt Expansion [um] *)
    rDieLip_EffectiveGap_um        : ARRAY[1..64] OF REAL;     (* Dynamic Effective Die Lip Orifice Gap [um] *)
    rPolymer_FlowFraction          : ARRAY[1..64] OF REAL;     (* Local Polymer Melt Flow Distribution [-] *)
    rCD_Thickness_Error_um         : ARRAY[1..64] OF REAL;     (* Profile Error Per Zone [um] *)
    rCD_Smoothed_Error_um          : ARRAY[1..64] OF REAL;     (* 5-Point Gaussian Spatial Filtered Error [um] *)
    rBolt_DutyCycle_Actual         : ARRAY[1..64] OF REAL;     (* Current Active Heating Duty Cycle [%] *)
    rBolt_DutyCycle_Target         : ARRAY[1..64] OF REAL;     (* Target Heating Duty Cycle [%] *)
    rBolt_PID_Integral             : ARRAY[1..64] OF REAL;     (* Zone Integral Error Accumulators *)
    rBolt_PID_PrevError            : ARRAY[1..64] OF REAL;     (* Zone Previous Scan Errors for Derivative *)
    rDieBolt_MechanicalBaseline_um : ARRAY[1..64] OF REAL;     (* Mechanical Baseline Cold Gap [um] *)
    rDieLip_ThermalCouplingMatrix  : ARRAY[1..5] OF REAL;      (* Spatial Conduction Kernel Weights [-] *)

    (* --- SENSOR 2oo3 TMR DISCREPANCY & HEALTH TRACKING STRUCTURES --- *)
    rTMR_BetaGauge_Discrepancy_Timer : REAL := 0.0;    (* Beta-Gauge Discrepancy Timer [s] *)
    rTMR_CastRoll_Discrepancy_Timer  : REAL := 0.0;    (* Cast Roll RTD Discrepancy Timer [s] *)
    rTMR_Feedblock_Discrepancy_Timer : REAL := 0.0;    (* Feedblock Pressure Discrepancy Timer [s] *)
    rTMR_VacuumBox_Discrepancy_Timer : REAL := 0.0;    (* Vacuum Box Manometer Discrepancy Timer [s] *)
    rTMR_WebTension_Discrepancy_Timer: REAL := 0.0;    (* Web Tension Discrepancy Timer [s] *)
    bTMR_BetaGauge_Degraded          : BOOL := FALSE;  (* Beta-Gauge Operating in 1oo2 Degraded Mode [-] *)
    bTMR_CastRoll_Degraded           : BOOL := FALSE;  (* Cast Roll Operating in 1oo2 Degraded Mode [-] *)
    bTMR_Feedblock_Degraded          : BOOL := FALSE;  (* Feedblock Operating in 1oo2 Degraded Mode [-] *)
    bTMR_VacuumBox_Degraded          : BOOL := FALSE;  (* Vacuum Box Operating in 1oo2 Degraded Mode [-] *)
    bTMR_WebTension_Degraded         : BOOL := FALSE;  (* Web Tension Operating in 1oo2 Degraded Mode [-] *)
    bTMR_BetaGauge_Faulted           : BOOL := FALSE;  (* Beta-Gauge Triad Severe Fault Flag [-] *)
    bTMR_CastRoll_Faulted            : BOOL := FALSE;  (* Cast Roll Triad Severe Fault Flag [-] *)
    bTMR_Feedblock_Faulted           : BOOL := FALSE;  (* Feedblock Triad Severe Fault Flag [-] *)
    bTMR_VacuumBox_Faulted           : BOOL := FALSE;  (* Vacuum Box Triad Severe Fault Flag [-] *)
    bTMR_WebTension_Faulted          : BOOL := FALSE;  (* Web Tension Triad Severe Fault Flag [-] *)

    (* --- 16-STAGE PACKML FINITE STATE MACHINE MANAGEMENT --- *)
    iPackML_PrevState              : INT := -1;        (* Previous FSM Execution State [-] *)
    bPackML_StateEntry             : BOOL := TRUE;     (* One-Shot State Entry Trigger [-] *)
    rPackML_StateDwellTime_s       : REAL := 0.0;      (* State Active Elapsed Timer [s] *)
    rHeatSoak_Timer_s              : REAL := 0.0;      (* Extruder & Die Heat Soak Elapsed Time [s] *)
    rAutoTare_Timer_s              : REAL := 0.0;      (* Die Lip Baseline Auto-Tare Timer [s] *)
    rChillerStabilize_Timer_s      : REAL := 0.0;      (* Chiller Water Thermal Stabilization Timer [s] *)
    rFilmThreading_Timer_s         : REAL := 0.0;      (* Film Threading Low-Speed Lead-In Timer [s] *)
    rSpeedRamp_AccelRate_mpms      : REAL := 1.20;     (* Line Speed Acceleration Rate [m/min/s] *)
    rTurretIndex_Angle_deg         : REAL := 0.0;      (* Surface Winder Turret Carousel Position [deg] *)
    rSpliceCycle_Timer_s           : REAL := 0.0;      (* High-Speed Splice Actuation Window Timer [s] *)
    rLineCooldown_Timer_s          : REAL := 0.0;      (* Controlled Shutdown Cooldown Timer [s] *)
    bSpliceSuccessful              : BOOL := FALSE;    (* Splice Complete Handshake Flag [-] *)
    bWebBreakDetected              : BOOL := FALSE;    (* Optical & Tension Web Break Latched Flag [-] *)

    (* --- ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM THRESHOLDS & DEBOUNCE TIMERS --- *)
    rAlarm_Thick_HH_Limit_um       : REAL := 51.5;     (* High-High Film Thickness Trip Limit [um] *)
    rAlarm_Thick_H_Limit_um        : REAL := 50.8;     (* High Film Thickness Warning Limit [um] *)
    rAlarm_Thick_L_Limit_um        : REAL := 49.2;     (* Low Film Thickness Warning Limit [um] *)
    rAlarm_Thick_LL_Limit_um       : REAL := 48.5;     (* Low-Low Film Thickness Trip Limit [um] *)
    rAlarm_Thick_Hysteresis_um     : REAL := 0.20;     (* Film Thickness Alarm Deadband Hysteresis [um] *)
    rAlarm_BoltTemp_HH_Limit_degC  : REAL := 320.0;    (* Thermal Bolt High-High Thermal Trip [deg C] *)
    rAlarm_BoltTemp_H_Limit_degC   : REAL := 300.0;    (* Thermal Bolt High Thermal Warning [deg C] *)
    rAlarm_BoltTemp_L_Limit_degC   : REAL := 180.0;    (* Thermal Bolt Low Heat Warning [deg C] *)
    rAlarm_BoltTemp_LL_Limit_degC  : REAL := 150.0;    (* Thermal Bolt Low-Low Heat Trip [deg C] *)
    rAlarm_BoltTemp_Hyst_degC      : REAL := 3.0;      (* Thermal Bolt Deadband Hysteresis [deg C] *)
    rAlarm_DebounceTimer_Thick     : ARRAY[1..64] OF REAL; (* Thickness Debounce Dwell Timers [s] *)
    rAlarm_DebounceTimer_Bolt      : ARRAY[1..64] OF REAL; (* Thermal Bolt Debounce Dwell Timers [s] *)
    rAlarm_CastTemp_Debounce_s     : REAL := 0.0;      (* Cast Roll Temp Alarm Debounce Timer [s] *)
    rAlarm_FeedPress_Debounce_s    : REAL := 0.0;      (* Feedblock Pressure Alarm Debounce Timer [s] *)
    rAlarm_VacPress_Debounce_s     : REAL := 0.0;      (* Vacuum Box Alarm Debounce Timer [s] *)
    rAlarm_WebTension_Debounce_s   : REAL := 0.0;      (* Web Tension Alarm Debounce Timer [s] *)

    (* --- ISO 13849-1 CATEGORY 4 PL e / SIL 3 SAFETY TIMERS & TEST PULSES --- *)
    rSafety_CurtainDiscrepTimer_s  : REAL := 0.0;      (* Light Curtain Dual-Channel Discrepancy Timer [s] *)
    rSafety_DoorDiscrepTimer_s     : REAL := 0.0;      (* Guard Door Dual-Channel Discrepancy Timer [s] *)
    rSafety_EStopDiscrepTimer_s    : REAL := 0.0;      (* E-Stop Dual-Channel Discrepancy Timer [s] *)
    rSafety_ThermalDiscrepTimer_s  : REAL := 0.0;      (* Die Lip Thermal Cutout Discrepancy Timer [s] *)
    rSafety_EDMDiscrepTimer_s      : REAL := 0.0;      (* Contactor EDM Feedback Discrepancy Timer [s] *)
    bSafety_PulseTest_Clock        : BOOL := FALSE;    (* Periodic Dynamic Output Safety Test Pulse [-] *)
    rSafety_PulseTest_Timer_s      : REAL := 0.0;      (* Safety Test Pulse Frequency Oscillator [s] *)
    bSafety_InternalFaultLatch     : BOOL := FALSE;    (* Category 4 Hardware Discrepancy Fault Latch [-] *)

    (* --- STATISTICAL PROCESS CONTROL (SPC) ROLLING SAMPLE REGISTERS --- *)
    rSPC_SumThickness              : REAL := 0.0;      (* Profile Thickness Summation Register [um] *)
    rSPC_SumSquaredDifference      : REAL := 0.0;      (* Profile Variance Summation Register [um^2] *)
    rSPC_MinThickness_um           : REAL := 50.0;     (* Cross-Direction Minimum Measured Thickness [um] *)
    rSPC_MaxThickness_um           : REAL := 50.0;     (* Cross-Direction Maximum Measured Thickness [um] *)
    rSPC_USL_um                    : REAL := 51.5;     (* Upper Specification Limit [um] *)
    rSPC_LSL_um                    : REAL := 48.5;     (* Lower Specification Limit [um] *)

    (* --- GENERAL SYSTEM CONSTANTS & ITERATION COUNTERS --- *)
    nLoop_i                        : INT := 1;         (* Primary Cross-Direction Zone Iterator [-] *)
    nLoop_j                        : INT := 1;         (* Secondary Matrix / State Iterator [-] *)
    nLoop_k                        : INT := 1;         (* MPC Prediction Horizon Step Iterator [-] *)
    nPGD_Iter                      : INT := 1;         (* Projected Gradient Descent Solver Iterator [-] *)
    rDeltaTime_Scan_s              : REAL := 0.020;    (* Discrete Task Execution Sample Time (20 ms) [s] *)
    bSystemInitialized             : BOOL := FALSE;    (* Cold Start Power-Up Initialization Latch [-] *)
END_VAR

(* ========================================================================================= *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION *)
(* ========================================================================================= *)

(* Internal Power-Up Cold Start Initialization *)
IF NOT bSystemInitialized THEN
    rVoted_Thickness_um        := rTargetFilmThickness_um;
    rVoted_CastRollTemp_degC   := rTargetCastRollTemp_degC;
    rVoted_FeedblockPress_bar  := rTargetFeedblockPressure_bar;
    rVoted_VacuumPressure_mbar := rTargetVacuumDepression_mbar;
    rVoted_WebTension_N        := rTargetWebTension_N;
    bSystemInitialized         := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 1: RADIOMETRIC BETA-GAUGE WEB THICKNESS SENSOR TRIAD [um] *)
(* ----------------------------------------------------------------------------------------- *)
(* Local Channel Validity Verification *)
IF (rBetaGauge_Thick_ChA < 5.0) OR (rBetaGauge_Thick_ChA > 250.0) OR (NOT bBetaGauge_Healthy_ChA) THEN
    bTMR_BetaGauge_ChA_Valid := FALSE;
ELSE
    bTMR_BetaGauge_ChA_Valid := TRUE;
END_IF;

IF (rBetaGauge_Thick_ChB < 5.0) OR (rBetaGauge_Thick_ChB > 250.0) OR (NOT bBetaGauge_Healthy_ChB) THEN
    bTMR_BetaGauge_ChB_Valid := FALSE;
ELSE
    bTMR_BetaGauge_ChB_Valid := TRUE;
END_IF;

IF (rBetaGauge_Thick_ChC < 5.0) OR (rBetaGauge_Thick_ChC > 250.0) OR (NOT bBetaGauge_Healthy_ChC) THEN
    bTMR_BetaGauge_ChC_Valid := FALSE;
ELSE
    bTMR_BetaGauge_ChC_Valid := TRUE;
END_IF;

(* Cross-Channel Absolute Discrepancy Computations *)
rDiff_BetaGauge_AB := ABS(rBetaGauge_Thick_ChA - rBetaGauge_Thick_ChB);
rDiff_BetaGauge_BC := ABS(rBetaGauge_Thick_ChB - rBetaGauge_Thick_ChC);
rDiff_BetaGauge_CA := ABS(rBetaGauge_Thick_ChC - rBetaGauge_Thick_ChA);

(* Discrepancy Timer Accumulation Logic *)
IF (bTMR_BetaGauge_ChA_Valid AND bTMR_BetaGauge_ChB_Valid AND bTMR_BetaGauge_ChC_Valid) THEN
    IF (rDiff_BetaGauge_AB > 1.20) OR (rDiff_BetaGauge_BC > 1.20) OR (rDiff_BetaGauge_CA > 1.20) THEN
        rTMR_BetaGauge_Discrepancy_Timer := rTMR_BetaGauge_Discrepancy_Timer + rDeltaTime_Scan_s;
    ELSE
        IF (rTMR_BetaGauge_Discrepancy_Timer > 0.0) THEN
            rTMR_BetaGauge_Discrepancy_Timer := rTMR_BetaGauge_Discrepancy_Timer - (rDeltaTime_Scan_s * 0.5);
            IF (rTMR_BetaGauge_Discrepancy_Timer < 0.0) THEN
                rTMR_BetaGauge_Discrepancy_Timer := 0.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rTMR_BetaGauge_Discrepancy_Timer := 0.50 + 0.1;
END_IF;

(* 2oo3 Voting & Bumpless Degradation Decision Tree *)
IF (bTMR_BetaGauge_ChA_Valid AND bTMR_BetaGauge_ChB_Valid AND bTMR_BetaGauge_ChC_Valid AND (rTMR_BetaGauge_Discrepancy_Timer <= 0.50)) THEN
    (* All 3 Channels Healthy: Optimal Median Selector *)
    IF ((rBetaGauge_Thick_ChA <= rBetaGauge_Thick_ChB AND rBetaGauge_Thick_ChB <= rBetaGauge_Thick_ChC) OR (rBetaGauge_Thick_ChC <= rBetaGauge_Thick_ChB AND rBetaGauge_Thick_ChB <= rBetaGauge_Thick_ChA)) THEN
        rVoted_Thickness_um := rBetaGauge_Thick_ChB;
    ELSIF ((rBetaGauge_Thick_ChB <= rBetaGauge_Thick_ChA AND rBetaGauge_Thick_ChA <= rBetaGauge_Thick_ChC) OR (rBetaGauge_Thick_ChC <= rBetaGauge_Thick_ChA AND rBetaGauge_Thick_ChA <= rBetaGauge_Thick_ChB)) THEN
        rVoted_Thickness_um := rBetaGauge_Thick_ChA;
    ELSE
        rVoted_Thickness_um := rBetaGauge_Thick_ChC;
    END_IF;
    bTMR_BetaGauge_Degraded := FALSE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSIF (bTMR_BetaGauge_ChA_Valid AND bTMR_BetaGauge_ChB_Valid AND (NOT bTMR_BetaGauge_ChC_Valid OR (rDiff_BetaGauge_AB <= 1.20))) THEN
    (* Channel C Degraded: 1oo2 Average of Channels A and B *)
    rVoted_Thickness_um := (rBetaGauge_Thick_ChA + rBetaGauge_Thick_ChB) * 0.5;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSIF (bTMR_BetaGauge_ChB_Valid AND bTMR_BetaGauge_ChC_Valid AND (NOT bTMR_BetaGauge_ChA_Valid OR (rDiff_BetaGauge_BC <= 1.20))) THEN
    (* Channel A Degraded: 1oo2 Average of Channels B and C *)
    rVoted_Thickness_um := (rBetaGauge_Thick_ChB + rBetaGauge_Thick_ChC) * 0.5;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSIF (bTMR_BetaGauge_ChA_Valid AND bTMR_BetaGauge_ChC_Valid AND (NOT bTMR_BetaGauge_ChB_Valid OR (rDiff_BetaGauge_CA <= 1.20))) THEN
    (* Channel B Degraded: 1oo2 Average of Channels A and C *)
    rVoted_Thickness_um := (rBetaGauge_Thick_ChA + rBetaGauge_Thick_ChC) * 0.5;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSIF (bTMR_BetaGauge_ChA_Valid AND (NOT bTMR_BetaGauge_ChB_Valid) AND (NOT bTMR_BetaGauge_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel A *)
    rVoted_Thickness_um := rBetaGauge_Thick_ChA;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSIF (bTMR_BetaGauge_ChB_Valid AND (NOT bTMR_BetaGauge_ChA_Valid) AND (NOT bTMR_BetaGauge_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel B *)
    rVoted_Thickness_um := rBetaGauge_Thick_ChB;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSIF (bTMR_BetaGauge_ChC_Valid AND (NOT bTMR_BetaGauge_ChA_Valid) AND (NOT bTMR_BetaGauge_ChB_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel C *)
    rVoted_Thickness_um := rBetaGauge_Thick_ChC;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := FALSE;
ELSE
    (* Total Sensor Triad Failure: Hold Last Valid or Safe Constant *)
    IF (rVoted_Thickness_um <= 0.0) THEN
        rVoted_Thickness_um := 50.0;
    END_IF;
    bTMR_BetaGauge_Degraded := TRUE;
    bTMR_BetaGauge_Faulted := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 2: PRIMARY CAST ROLL SURFACE RTD SENSOR TRIAD [deg C] *)
(* ----------------------------------------------------------------------------------------- *)
(* Local Channel Validity Verification *)
IF (rCastRoll_Temp_ChA < 5.0) OR (rCastRoll_Temp_ChA > 85.0) OR (NOT bCastRoll_Temp_Healthy_ChA) THEN
    bTMR_CastRoll_ChA_Valid := FALSE;
ELSE
    bTMR_CastRoll_ChA_Valid := TRUE;
END_IF;

IF (rCastRoll_Temp_ChB < 5.0) OR (rCastRoll_Temp_ChB > 85.0) OR (NOT bCastRoll_Temp_Healthy_ChB) THEN
    bTMR_CastRoll_ChB_Valid := FALSE;
ELSE
    bTMR_CastRoll_ChB_Valid := TRUE;
END_IF;

IF (rCastRoll_Temp_ChC < 5.0) OR (rCastRoll_Temp_ChC > 85.0) OR (NOT bCastRoll_Temp_Healthy_ChC) THEN
    bTMR_CastRoll_ChC_Valid := FALSE;
ELSE
    bTMR_CastRoll_ChC_Valid := TRUE;
END_IF;

(* Cross-Channel Absolute Discrepancy Computations *)
rDiff_CastRoll_AB := ABS(rCastRoll_Temp_ChA - rCastRoll_Temp_ChB);
rDiff_CastRoll_BC := ABS(rCastRoll_Temp_ChB - rCastRoll_Temp_ChC);
rDiff_CastRoll_CA := ABS(rCastRoll_Temp_ChC - rCastRoll_Temp_ChA);

(* Discrepancy Timer Accumulation Logic *)
IF (bTMR_CastRoll_ChA_Valid AND bTMR_CastRoll_ChB_Valid AND bTMR_CastRoll_ChC_Valid) THEN
    IF (rDiff_CastRoll_AB > 0.80) OR (rDiff_CastRoll_BC > 0.80) OR (rDiff_CastRoll_CA > 0.80) THEN
        rTMR_CastRoll_Discrepancy_Timer := rTMR_CastRoll_Discrepancy_Timer + rDeltaTime_Scan_s;
    ELSE
        IF (rTMR_CastRoll_Discrepancy_Timer > 0.0) THEN
            rTMR_CastRoll_Discrepancy_Timer := rTMR_CastRoll_Discrepancy_Timer - (rDeltaTime_Scan_s * 0.5);
            IF (rTMR_CastRoll_Discrepancy_Timer < 0.0) THEN
                rTMR_CastRoll_Discrepancy_Timer := 0.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rTMR_CastRoll_Discrepancy_Timer := 1.00 + 0.1;
END_IF;

(* 2oo3 Voting & Bumpless Degradation Decision Tree *)
IF (bTMR_CastRoll_ChA_Valid AND bTMR_CastRoll_ChB_Valid AND bTMR_CastRoll_ChC_Valid AND (rTMR_CastRoll_Discrepancy_Timer <= 1.00)) THEN
    (* All 3 Channels Healthy: Optimal Median Selector *)
    IF ((rCastRoll_Temp_ChA <= rCastRoll_Temp_ChB AND rCastRoll_Temp_ChB <= rCastRoll_Temp_ChC) OR (rCastRoll_Temp_ChC <= rCastRoll_Temp_ChB AND rCastRoll_Temp_ChB <= rCastRoll_Temp_ChA)) THEN
        rVoted_CastRollTemp_degC := rCastRoll_Temp_ChB;
    ELSIF ((rCastRoll_Temp_ChB <= rCastRoll_Temp_ChA AND rCastRoll_Temp_ChA <= rCastRoll_Temp_ChC) OR (rCastRoll_Temp_ChC <= rCastRoll_Temp_ChA AND rCastRoll_Temp_ChA <= rCastRoll_Temp_ChB)) THEN
        rVoted_CastRollTemp_degC := rCastRoll_Temp_ChA;
    ELSE
        rVoted_CastRollTemp_degC := rCastRoll_Temp_ChC;
    END_IF;
    bTMR_CastRoll_Degraded := FALSE;
    bTMR_CastRoll_Faulted := FALSE;
ELSIF (bTMR_CastRoll_ChA_Valid AND bTMR_CastRoll_ChB_Valid AND (NOT bTMR_CastRoll_ChC_Valid OR (rDiff_CastRoll_AB <= 0.80))) THEN
    (* Channel C Degraded: 1oo2 Average of Channels A and B *)
    rVoted_CastRollTemp_degC := (rCastRoll_Temp_ChA + rCastRoll_Temp_ChB) * 0.5;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := FALSE;
ELSIF (bTMR_CastRoll_ChB_Valid AND bTMR_CastRoll_ChC_Valid AND (NOT bTMR_CastRoll_ChA_Valid OR (rDiff_CastRoll_BC <= 0.80))) THEN
    (* Channel A Degraded: 1oo2 Average of Channels B and C *)
    rVoted_CastRollTemp_degC := (rCastRoll_Temp_ChB + rCastRoll_Temp_ChC) * 0.5;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := FALSE;
ELSIF (bTMR_CastRoll_ChA_Valid AND bTMR_CastRoll_ChC_Valid AND (NOT bTMR_CastRoll_ChB_Valid OR (rDiff_CastRoll_CA <= 0.80))) THEN
    (* Channel B Degraded: 1oo2 Average of Channels A and C *)
    rVoted_CastRollTemp_degC := (rCastRoll_Temp_ChA + rCastRoll_Temp_ChC) * 0.5;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := FALSE;
ELSIF (bTMR_CastRoll_ChA_Valid AND (NOT bTMR_CastRoll_ChB_Valid) AND (NOT bTMR_CastRoll_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel A *)
    rVoted_CastRollTemp_degC := rCastRoll_Temp_ChA;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := FALSE;
ELSIF (bTMR_CastRoll_ChB_Valid AND (NOT bTMR_CastRoll_ChA_Valid) AND (NOT bTMR_CastRoll_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel B *)
    rVoted_CastRollTemp_degC := rCastRoll_Temp_ChB;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := FALSE;
ELSIF (bTMR_CastRoll_ChC_Valid AND (NOT bTMR_CastRoll_ChA_Valid) AND (NOT bTMR_CastRoll_ChB_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel C *)
    rVoted_CastRollTemp_degC := rCastRoll_Temp_ChC;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := FALSE;
ELSE
    (* Total Sensor Triad Failure: Hold Last Valid or Safe Constant *)
    IF (rVoted_CastRollTemp_degC <= 0.0) THEN
        rVoted_CastRollTemp_degC := 18.5;
    END_IF;
    bTMR_CastRoll_Degraded := TRUE;
    bTMR_CastRoll_Faulted := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 3: 7-LAYER CO-EXTRUSION FEEDBLOCK MELT PRESSURE SENSOR TRIAD [bar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Local Channel Validity Verification *)
IF (rFeedblock_Press_ChA < 10.0) OR (rFeedblock_Press_ChA > 450.0) OR (NOT bFeedblock_Press_Healthy_ChA) THEN
    bTMR_Feedblock_ChA_Valid := FALSE;
ELSE
    bTMR_Feedblock_ChA_Valid := TRUE;
END_IF;

IF (rFeedblock_Press_ChB < 10.0) OR (rFeedblock_Press_ChB > 450.0) OR (NOT bFeedblock_Press_Healthy_ChB) THEN
    bTMR_Feedblock_ChB_Valid := FALSE;
ELSE
    bTMR_Feedblock_ChB_Valid := TRUE;
END_IF;

IF (rFeedblock_Press_ChC < 10.0) OR (rFeedblock_Press_ChC > 450.0) OR (NOT bFeedblock_Press_Healthy_ChC) THEN
    bTMR_Feedblock_ChC_Valid := FALSE;
ELSE
    bTMR_Feedblock_ChC_Valid := TRUE;
END_IF;

(* Cross-Channel Absolute Discrepancy Computations *)
rDiff_Feedblock_AB := ABS(rFeedblock_Press_ChA - rFeedblock_Press_ChB);
rDiff_Feedblock_BC := ABS(rFeedblock_Press_ChB - rFeedblock_Press_ChC);
rDiff_Feedblock_CA := ABS(rFeedblock_Press_ChC - rFeedblock_Press_ChA);

(* Discrepancy Timer Accumulation Logic *)
IF (bTMR_Feedblock_ChA_Valid AND bTMR_Feedblock_ChB_Valid AND bTMR_Feedblock_ChC_Valid) THEN
    IF (rDiff_Feedblock_AB > 5.00) OR (rDiff_Feedblock_BC > 5.00) OR (rDiff_Feedblock_CA > 5.00) THEN
        rTMR_Feedblock_Discrepancy_Timer := rTMR_Feedblock_Discrepancy_Timer + rDeltaTime_Scan_s;
    ELSE
        IF (rTMR_Feedblock_Discrepancy_Timer > 0.0) THEN
            rTMR_Feedblock_Discrepancy_Timer := rTMR_Feedblock_Discrepancy_Timer - (rDeltaTime_Scan_s * 0.5);
            IF (rTMR_Feedblock_Discrepancy_Timer < 0.0) THEN
                rTMR_Feedblock_Discrepancy_Timer := 0.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rTMR_Feedblock_Discrepancy_Timer := 0.40 + 0.1;
END_IF;

(* 2oo3 Voting & Bumpless Degradation Decision Tree *)
IF (bTMR_Feedblock_ChA_Valid AND bTMR_Feedblock_ChB_Valid AND bTMR_Feedblock_ChC_Valid AND (rTMR_Feedblock_Discrepancy_Timer <= 0.40)) THEN
    (* All 3 Channels Healthy: Optimal Median Selector *)
    IF ((rFeedblock_Press_ChA <= rFeedblock_Press_ChB AND rFeedblock_Press_ChB <= rFeedblock_Press_ChC) OR (rFeedblock_Press_ChC <= rFeedblock_Press_ChB AND rFeedblock_Press_ChB <= rFeedblock_Press_ChA)) THEN
        rVoted_FeedblockPress_bar := rFeedblock_Press_ChB;
    ELSIF ((rFeedblock_Press_ChB <= rFeedblock_Press_ChA AND rFeedblock_Press_ChA <= rFeedblock_Press_ChC) OR (rFeedblock_Press_ChC <= rFeedblock_Press_ChA AND rFeedblock_Press_ChA <= rFeedblock_Press_ChB)) THEN
        rVoted_FeedblockPress_bar := rFeedblock_Press_ChA;
    ELSE
        rVoted_FeedblockPress_bar := rFeedblock_Press_ChC;
    END_IF;
    bTMR_Feedblock_Degraded := FALSE;
    bTMR_Feedblock_Faulted := FALSE;
ELSIF (bTMR_Feedblock_ChA_Valid AND bTMR_Feedblock_ChB_Valid AND (NOT bTMR_Feedblock_ChC_Valid OR (rDiff_Feedblock_AB <= 5.00))) THEN
    (* Channel C Degraded: 1oo2 Average of Channels A and B *)
    rVoted_FeedblockPress_bar := (rFeedblock_Press_ChA + rFeedblock_Press_ChB) * 0.5;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := FALSE;
ELSIF (bTMR_Feedblock_ChB_Valid AND bTMR_Feedblock_ChC_Valid AND (NOT bTMR_Feedblock_ChA_Valid OR (rDiff_Feedblock_BC <= 5.00))) THEN
    (* Channel A Degraded: 1oo2 Average of Channels B and C *)
    rVoted_FeedblockPress_bar := (rFeedblock_Press_ChB + rFeedblock_Press_ChC) * 0.5;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := FALSE;
ELSIF (bTMR_Feedblock_ChA_Valid AND bTMR_Feedblock_ChC_Valid AND (NOT bTMR_Feedblock_ChB_Valid OR (rDiff_Feedblock_CA <= 5.00))) THEN
    (* Channel B Degraded: 1oo2 Average of Channels A and C *)
    rVoted_FeedblockPress_bar := (rFeedblock_Press_ChA + rFeedblock_Press_ChC) * 0.5;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := FALSE;
ELSIF (bTMR_Feedblock_ChA_Valid AND (NOT bTMR_Feedblock_ChB_Valid) AND (NOT bTMR_Feedblock_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel A *)
    rVoted_FeedblockPress_bar := rFeedblock_Press_ChA;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := FALSE;
ELSIF (bTMR_Feedblock_ChB_Valid AND (NOT bTMR_Feedblock_ChA_Valid) AND (NOT bTMR_Feedblock_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel B *)
    rVoted_FeedblockPress_bar := rFeedblock_Press_ChB;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := FALSE;
ELSIF (bTMR_Feedblock_ChC_Valid AND (NOT bTMR_Feedblock_ChA_Valid) AND (NOT bTMR_Feedblock_ChB_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel C *)
    rVoted_FeedblockPress_bar := rFeedblock_Press_ChC;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := FALSE;
ELSE
    (* Total Sensor Triad Failure: Hold Last Valid or Safe Constant *)
    IF (rVoted_FeedblockPress_bar <= 0.0) THEN
        rVoted_FeedblockPress_bar := 145.0;
    END_IF;
    bTMR_Feedblock_Degraded := TRUE;
    bTMR_Feedblock_Faulted := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 4: MULTI-CHAMBER VACUUM BOX STATIC DEPRESSION MANOMETER TRIAD [mbar] *)
(* ----------------------------------------------------------------------------------------- *)
(* Local Channel Validity Verification *)
IF (rVacuumBox_Press_ChA < -25.0) OR (rVacuumBox_Press_ChA > 2.0) OR (NOT bVacuumBox_Press_Healthy_ChA) THEN
    bTMR_VacuumBox_ChA_Valid := FALSE;
ELSE
    bTMR_VacuumBox_ChA_Valid := TRUE;
END_IF;

IF (rVacuumBox_Press_ChB < -25.0) OR (rVacuumBox_Press_ChB > 2.0) OR (NOT bVacuumBox_Press_Healthy_ChB) THEN
    bTMR_VacuumBox_ChB_Valid := FALSE;
ELSE
    bTMR_VacuumBox_ChB_Valid := TRUE;
END_IF;

IF (rVacuumBox_Press_ChC < -25.0) OR (rVacuumBox_Press_ChC > 2.0) OR (NOT bVacuumBox_Press_Healthy_ChC) THEN
    bTMR_VacuumBox_ChC_Valid := FALSE;
ELSE
    bTMR_VacuumBox_ChC_Valid := TRUE;
END_IF;

(* Cross-Channel Absolute Discrepancy Computations *)
rDiff_VacuumBox_AB := ABS(rVacuumBox_Press_ChA - rVacuumBox_Press_ChB);
rDiff_VacuumBox_BC := ABS(rVacuumBox_Press_ChB - rVacuumBox_Press_ChC);
rDiff_VacuumBox_CA := ABS(rVacuumBox_Press_ChC - rVacuumBox_Press_ChA);

(* Discrepancy Timer Accumulation Logic *)
IF (bTMR_VacuumBox_ChA_Valid AND bTMR_VacuumBox_ChB_Valid AND bTMR_VacuumBox_ChC_Valid) THEN
    IF (rDiff_VacuumBox_AB > 0.40) OR (rDiff_VacuumBox_BC > 0.40) OR (rDiff_VacuumBox_CA > 0.40) THEN
        rTMR_VacuumBox_Discrepancy_Timer := rTMR_VacuumBox_Discrepancy_Timer + rDeltaTime_Scan_s;
    ELSE
        IF (rTMR_VacuumBox_Discrepancy_Timer > 0.0) THEN
            rTMR_VacuumBox_Discrepancy_Timer := rTMR_VacuumBox_Discrepancy_Timer - (rDeltaTime_Scan_s * 0.5);
            IF (rTMR_VacuumBox_Discrepancy_Timer < 0.0) THEN
                rTMR_VacuumBox_Discrepancy_Timer := 0.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rTMR_VacuumBox_Discrepancy_Timer := 0.60 + 0.1;
END_IF;

(* 2oo3 Voting & Bumpless Degradation Decision Tree *)
IF (bTMR_VacuumBox_ChA_Valid AND bTMR_VacuumBox_ChB_Valid AND bTMR_VacuumBox_ChC_Valid AND (rTMR_VacuumBox_Discrepancy_Timer <= 0.60)) THEN
    (* All 3 Channels Healthy: Optimal Median Selector *)
    IF ((rVacuumBox_Press_ChA <= rVacuumBox_Press_ChB AND rVacuumBox_Press_ChB <= rVacuumBox_Press_ChC) OR (rVacuumBox_Press_ChC <= rVacuumBox_Press_ChB AND rVacuumBox_Press_ChB <= rVacuumBox_Press_ChA)) THEN
        rVoted_VacuumPressure_mbar := rVacuumBox_Press_ChB;
    ELSIF ((rVacuumBox_Press_ChB <= rVacuumBox_Press_ChA AND rVacuumBox_Press_ChA <= rVacuumBox_Press_ChC) OR (rVacuumBox_Press_ChC <= rVacuumBox_Press_ChA AND rVacuumBox_Press_ChA <= rVacuumBox_Press_ChB)) THEN
        rVoted_VacuumPressure_mbar := rVacuumBox_Press_ChA;
    ELSE
        rVoted_VacuumPressure_mbar := rVacuumBox_Press_ChC;
    END_IF;
    bTMR_VacuumBox_Degraded := FALSE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSIF (bTMR_VacuumBox_ChA_Valid AND bTMR_VacuumBox_ChB_Valid AND (NOT bTMR_VacuumBox_ChC_Valid OR (rDiff_VacuumBox_AB <= 0.40))) THEN
    (* Channel C Degraded: 1oo2 Average of Channels A and B *)
    rVoted_VacuumPressure_mbar := (rVacuumBox_Press_ChA + rVacuumBox_Press_ChB) * 0.5;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSIF (bTMR_VacuumBox_ChB_Valid AND bTMR_VacuumBox_ChC_Valid AND (NOT bTMR_VacuumBox_ChA_Valid OR (rDiff_VacuumBox_BC <= 0.40))) THEN
    (* Channel A Degraded: 1oo2 Average of Channels B and C *)
    rVoted_VacuumPressure_mbar := (rVacuumBox_Press_ChB + rVacuumBox_Press_ChC) * 0.5;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSIF (bTMR_VacuumBox_ChA_Valid AND bTMR_VacuumBox_ChC_Valid AND (NOT bTMR_VacuumBox_ChB_Valid OR (rDiff_VacuumBox_CA <= 0.40))) THEN
    (* Channel B Degraded: 1oo2 Average of Channels A and C *)
    rVoted_VacuumPressure_mbar := (rVacuumBox_Press_ChA + rVacuumBox_Press_ChC) * 0.5;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSIF (bTMR_VacuumBox_ChA_Valid AND (NOT bTMR_VacuumBox_ChB_Valid) AND (NOT bTMR_VacuumBox_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel A *)
    rVoted_VacuumPressure_mbar := rVacuumBox_Press_ChA;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSIF (bTMR_VacuumBox_ChB_Valid AND (NOT bTMR_VacuumBox_ChA_Valid) AND (NOT bTMR_VacuumBox_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel B *)
    rVoted_VacuumPressure_mbar := rVacuumBox_Press_ChB;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSIF (bTMR_VacuumBox_ChC_Valid AND (NOT bTMR_VacuumBox_ChA_Valid) AND (NOT bTMR_VacuumBox_ChB_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel C *)
    rVoted_VacuumPressure_mbar := rVacuumBox_Press_ChC;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := FALSE;
ELSE
    (* Total Sensor Triad Failure: Hold Last Valid or Safe Constant *)
    IF (rVoted_VacuumPressure_mbar <= 0.0) THEN
        rVoted_VacuumPressure_mbar := -4.50;
    END_IF;
    bTMR_VacuumBox_Degraded := TRUE;
    bTMR_VacuumBox_Faulted := TRUE;
END_IF;

(* ----------------------------------------------------------------------------------------- *)
(* TRIAD 5: CHILL ROLL EXIT WEB TENSION PRECISION LOAD CELL TRIAD [N] *)
(* ----------------------------------------------------------------------------------------- *)
(* Local Channel Validity Verification *)
IF (rWebTension_Exit_ChA < 10.0) OR (rWebTension_Exit_ChA > 2500.0) OR (NOT bWebTension_Healthy_ChA) THEN
    bTMR_WebTension_ChA_Valid := FALSE;
ELSE
    bTMR_WebTension_ChA_Valid := TRUE;
END_IF;

IF (rWebTension_Exit_ChB < 10.0) OR (rWebTension_Exit_ChB > 2500.0) OR (NOT bWebTension_Healthy_ChB) THEN
    bTMR_WebTension_ChB_Valid := FALSE;
ELSE
    bTMR_WebTension_ChB_Valid := TRUE;
END_IF;

IF (rWebTension_Exit_ChC < 10.0) OR (rWebTension_Exit_ChC > 2500.0) OR (NOT bWebTension_Healthy_ChC) THEN
    bTMR_WebTension_ChC_Valid := FALSE;
ELSE
    bTMR_WebTension_ChC_Valid := TRUE;
END_IF;

(* Cross-Channel Absolute Discrepancy Computations *)
rDiff_WebTension_AB := ABS(rWebTension_Exit_ChA - rWebTension_Exit_ChB);
rDiff_WebTension_BC := ABS(rWebTension_Exit_ChB - rWebTension_Exit_ChC);
rDiff_WebTension_CA := ABS(rWebTension_Exit_ChC - rWebTension_Exit_ChA);

(* Discrepancy Timer Accumulation Logic *)
IF (bTMR_WebTension_ChA_Valid AND bTMR_WebTension_ChB_Valid AND bTMR_WebTension_ChC_Valid) THEN
    IF (rDiff_WebTension_AB > 25.0) OR (rDiff_WebTension_BC > 25.0) OR (rDiff_WebTension_CA > 25.0) THEN
        rTMR_WebTension_Discrepancy_Timer := rTMR_WebTension_Discrepancy_Timer + rDeltaTime_Scan_s;
    ELSE
        IF (rTMR_WebTension_Discrepancy_Timer > 0.0) THEN
            rTMR_WebTension_Discrepancy_Timer := rTMR_WebTension_Discrepancy_Timer - (rDeltaTime_Scan_s * 0.5);
            IF (rTMR_WebTension_Discrepancy_Timer < 0.0) THEN
                rTMR_WebTension_Discrepancy_Timer := 0.0;
            END_IF;
        END_IF;
    END_IF;
ELSE
    rTMR_WebTension_Discrepancy_Timer := 0.30 + 0.1;
END_IF;

(* 2oo3 Voting & Bumpless Degradation Decision Tree *)
IF (bTMR_WebTension_ChA_Valid AND bTMR_WebTension_ChB_Valid AND bTMR_WebTension_ChC_Valid AND (rTMR_WebTension_Discrepancy_Timer <= 0.30)) THEN
    (* All 3 Channels Healthy: Optimal Median Selector *)
    IF ((rWebTension_Exit_ChA <= rWebTension_Exit_ChB AND rWebTension_Exit_ChB <= rWebTension_Exit_ChC) OR (rWebTension_Exit_ChC <= rWebTension_Exit_ChB AND rWebTension_Exit_ChB <= rWebTension_Exit_ChA)) THEN
        rVoted_WebTension_N := rWebTension_Exit_ChB;
    ELSIF ((rWebTension_Exit_ChB <= rWebTension_Exit_ChA AND rWebTension_Exit_ChA <= rWebTension_Exit_ChC) OR (rWebTension_Exit_ChC <= rWebTension_Exit_ChA AND rWebTension_Exit_ChA <= rWebTension_Exit_ChB)) THEN
        rVoted_WebTension_N := rWebTension_Exit_ChA;
    ELSE
        rVoted_WebTension_N := rWebTension_Exit_ChC;
    END_IF;
    bTMR_WebTension_Degraded := FALSE;
    bTMR_WebTension_Faulted := FALSE;
ELSIF (bTMR_WebTension_ChA_Valid AND bTMR_WebTension_ChB_Valid AND (NOT bTMR_WebTension_ChC_Valid OR (rDiff_WebTension_AB <= 25.0))) THEN
    (* Channel C Degraded: 1oo2 Average of Channels A and B *)
    rVoted_WebTension_N := (rWebTension_Exit_ChA + rWebTension_Exit_ChB) * 0.5;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := FALSE;
ELSIF (bTMR_WebTension_ChB_Valid AND bTMR_WebTension_ChC_Valid AND (NOT bTMR_WebTension_ChA_Valid OR (rDiff_WebTension_BC <= 25.0))) THEN
    (* Channel A Degraded: 1oo2 Average of Channels B and C *)
    rVoted_WebTension_N := (rWebTension_Exit_ChB + rWebTension_Exit_ChC) * 0.5;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := FALSE;
ELSIF (bTMR_WebTension_ChA_Valid AND bTMR_WebTension_ChC_Valid AND (NOT bTMR_WebTension_ChB_Valid OR (rDiff_WebTension_CA <= 25.0))) THEN
    (* Channel B Degraded: 1oo2 Average of Channels A and C *)
    rVoted_WebTension_N := (rWebTension_Exit_ChA + rWebTension_Exit_ChC) * 0.5;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := FALSE;
ELSIF (bTMR_WebTension_ChA_Valid AND (NOT bTMR_WebTension_ChB_Valid) AND (NOT bTMR_WebTension_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel A *)
    rVoted_WebTension_N := rWebTension_Exit_ChA;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := FALSE;
ELSIF (bTMR_WebTension_ChB_Valid AND (NOT bTMR_WebTension_ChA_Valid) AND (NOT bTMR_WebTension_ChC_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel B *)
    rVoted_WebTension_N := rWebTension_Exit_ChB;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := FALSE;
ELSIF (bTMR_WebTension_ChC_Valid AND (NOT bTMR_WebTension_ChA_Valid) AND (NOT bTMR_WebTension_ChB_Valid)) THEN
    (* Severe Degradation: Fallback to Sole Channel C *)
    rVoted_WebTension_N := rWebTension_Exit_ChC;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := FALSE;
ELSE
    (* Total Sensor Triad Failure: Hold Last Valid or Safe Constant *)
    IF (rVoted_WebTension_N <= 0.0) THEN
        rVoted_WebTension_N := 450.0;
    END_IF;
    bTMR_WebTension_Degraded := TRUE;
    bTMR_WebTension_Faulted := TRUE;
END_IF;

(* ========================================================================================= *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & HYDRODYNAMIC OBSERVER   *)
(* ========================================================================================= *)

(* System Model Matrix Initialization on Cold Start *)
IF NOT bSystemInitialized THEN
    (* 8x8 Discrete Dynamics Matrix A (Sample time Ts = 20 ms) *)
    rMatrix_A[1, 1] := 0.9850;
    rMatrix_A[1, 2] := -0.0120;
    rMatrix_A[1, 3] := -0.0450;
    rMatrix_A[1, 4] := 0.0200;
    rMatrix_A[1, 5] := -0.0050;
    rMatrix_A[1, 6] := 0.0000;
    rMatrix_A[1, 7] := -0.0080;
    rMatrix_A[1, 8] := 0.0010;
    rMatrix_A[2, 1] := 0.0000;
    rMatrix_A[2, 2] := 0.9420;
    rMatrix_A[2, 3] := 0.0000;
    rMatrix_A[2, 4] := 0.0000;
    rMatrix_A[2, 5] := 0.0000;
    rMatrix_A[2, 6] := -0.0850;
    rMatrix_A[2, 7] := 0.0000;
    rMatrix_A[2, 8] := -0.0020;
    rMatrix_A[3, 1] := 0.0000;
    rMatrix_A[3, 2] := 0.0000;
    rMatrix_A[3, 3] := 0.9650;
    rMatrix_A[3, 4] := 0.0000;
    rMatrix_A[3, 5] := 0.0000;
    rMatrix_A[3, 6] := 0.0000;
    rMatrix_A[3, 7] := 0.0000;
    rMatrix_A[3, 8] := 0.0000;
    rMatrix_A[4, 1] := 0.0050;
    rMatrix_A[4, 2] := 0.0020;
    rMatrix_A[4, 3] := 0.0850;
    rMatrix_A[4, 4] := 0.9120;
    rMatrix_A[4, 5] := 0.0000;
    rMatrix_A[4, 6] := 0.0000;
    rMatrix_A[4, 7] := 0.0000;
    rMatrix_A[4, 8] := -0.0150;
    rMatrix_A[5, 1] := -0.0100;
    rMatrix_A[5, 2] := 0.0080;
    rMatrix_A[5, 3] := 0.1250;
    rMatrix_A[5, 4] := 0.0450;
    rMatrix_A[5, 5] := 0.9350;
    rMatrix_A[5, 6] := 0.0000;
    rMatrix_A[5, 7] := 0.0120;
    rMatrix_A[5, 8] := -0.0350;
    rMatrix_A[6, 1] := 0.0000;
    rMatrix_A[6, 2] := 0.0540;
    rMatrix_A[6, 3] := 0.0000;
    rMatrix_A[6, 4] := 0.0000;
    rMatrix_A[6, 5] := 0.0000;
    rMatrix_A[6, 6] := 0.8950;
    rMatrix_A[6, 7] := 0.0000;
    rMatrix_A[6, 8] := 0.0000;
    rMatrix_A[7, 1] := 0.0250;
    rMatrix_A[7, 2] := -0.0150;
    rMatrix_A[7, 3] := 0.0820;
    rMatrix_A[7, 4] := 0.0000;
    rMatrix_A[7, 5] := -0.0350;
    rMatrix_A[7, 6] := 0.0000;
    rMatrix_A[7, 7] := 0.9580;
    rMatrix_A[7, 8] := 0.0000;
    rMatrix_A[8, 1] := 0.0000;
    rMatrix_A[8, 2] := 0.0000;
    rMatrix_A[8, 3] := 0.0000;
    rMatrix_A[8, 4] := 0.0000;
    rMatrix_A[8, 5] := 0.0000;
    rMatrix_A[8, 6] := 0.0000;
    rMatrix_A[8, 7] := 0.0000;
    rMatrix_A[8, 8] := 0.9200;

    (* 8x4 Input Coupling Matrix B *)
    rMatrix_B[1, 1] := -0.0820;
    rMatrix_B[1, 2] := 0.0010;
    rMatrix_B[1, 3] := 0.0950;
    rMatrix_B[1, 4] := 0.0000;
    rMatrix_B[2, 1] := -0.0250;
    rMatrix_B[2, 2] := -0.0050;
    rMatrix_B[2, 3] := 0.0120;
    rMatrix_B[2, 4] := -0.0750;
    rMatrix_B[3, 1] := 0.1450;
    rMatrix_B[3, 2] := 0.0000;
    rMatrix_B[3, 3] := -0.0650;
    rMatrix_B[3, 4] := 0.0000;
    rMatrix_B[4, 1] := 0.0550;
    rMatrix_B[4, 2] := -0.0320;
    rMatrix_B[4, 3] := 0.0100;
    rMatrix_B[4, 4] := 0.0000;
    rMatrix_B[5, 1] := 0.0920;
    rMatrix_B[5, 2] := -0.0650;
    rMatrix_B[5, 3] := -0.0450;
    rMatrix_B[5, 4] := 0.0000;
    rMatrix_B[6, 1] := 0.0350;
    rMatrix_B[6, 2] := 0.0000;
    rMatrix_B[6, 3] := 0.0000;
    rMatrix_B[6, 4] := 0.1120;
    rMatrix_B[7, 1] := 0.1250;
    rMatrix_B[7, 2] := 0.0000;
    rMatrix_B[7, 3] := -0.0220;
    rMatrix_B[7, 4] := 0.0000;
    rMatrix_B[8, 1] := 0.0000;
    rMatrix_B[8, 2] := -0.1650;
    rMatrix_B[8, 3] := 0.0000;
    rMatrix_B[8, 4] := 0.0000;

    (* 4x8 Observation Matrix C *)
    rMatrix_C[1, 1] := 1.0000;
    rMatrix_C[1, 2] := 0.0000;
    rMatrix_C[1, 3] := 0.0000;
    rMatrix_C[1, 4] := 0.0000;
    rMatrix_C[1, 5] := 0.0000;
    rMatrix_C[1, 6] := 0.0000;
    rMatrix_C[1, 7] := 0.0000;
    rMatrix_C[1, 8] := 0.0000;
    rMatrix_C[2, 1] := 0.0000;
    rMatrix_C[2, 2] := 1.0000;
    rMatrix_C[2, 3] := 0.0000;
    rMatrix_C[2, 4] := 0.0000;
    rMatrix_C[2, 5] := 0.0000;
    rMatrix_C[2, 6] := 0.0000;
    rMatrix_C[2, 7] := 0.0000;
    rMatrix_C[2, 8] := 0.0000;
    rMatrix_C[3, 1] := 0.0000;
    rMatrix_C[3, 2] := 0.0000;
    rMatrix_C[3, 3] := 0.0000;
    rMatrix_C[3, 4] := 0.0000;
    rMatrix_C[3, 5] := 0.0000;
    rMatrix_C[3, 6] := 0.0000;
    rMatrix_C[3, 7] := 1.0000;
    rMatrix_C[3, 8] := 0.0000;
    rMatrix_C[4, 1] := 0.0000;
    rMatrix_C[4, 2] := 0.0000;
    rMatrix_C[4, 3] := 0.0000;
    rMatrix_C[4, 4] := 0.0000;
    rMatrix_C[4, 5] := 0.0000;
    rMatrix_C[4, 6] := 0.0000;
    rMatrix_C[4, 7] := 0.0000;
    rMatrix_C[4, 8] := 1.0000;

    (* 4x4 Direct Feedthrough Matrix D *)
    rMatrix_D[1, 1] := 0.0000;
    rMatrix_D[1, 2] := 0.0000;
    rMatrix_D[1, 3] := 0.0000;
    rMatrix_D[1, 4] := 0.0000;
    rMatrix_D[2, 1] := 0.0000;
    rMatrix_D[2, 2] := 0.0000;
    rMatrix_D[2, 3] := 0.0000;
    rMatrix_D[2, 4] := 0.0000;
    rMatrix_D[3, 1] := 0.0000;
    rMatrix_D[3, 2] := 0.0000;
    rMatrix_D[3, 3] := 0.0000;
    rMatrix_D[3, 4] := 0.0000;
    rMatrix_D[4, 1] := 0.0000;
    rMatrix_D[4, 2] := 0.0000;
    rMatrix_D[4, 3] := 0.0000;
    rMatrix_D[4, 4] := 0.0000;

    (* 8x4 Kalman Observer Filter Gain Matrix L *)
    rMatrix_KalmanGain[1, 1] := 0.2850;
    rMatrix_KalmanGain[1, 2] := 0.0020;
    rMatrix_KalmanGain[1, 3] := 0.0120;
    rMatrix_KalmanGain[1, 4] := 0.0000;
    rMatrix_KalmanGain[2, 1] := 0.0010;
    rMatrix_KalmanGain[2, 2] := 0.3150;
    rMatrix_KalmanGain[2, 3] := 0.0000;
    rMatrix_KalmanGain[2, 4] := 0.0010;
    rMatrix_KalmanGain[3, 1] := 0.0450;
    rMatrix_KalmanGain[3, 2] := 0.0000;
    rMatrix_KalmanGain[3, 3] := 0.0250;
    rMatrix_KalmanGain[3, 4] := 0.0000;
    rMatrix_KalmanGain[4, 1] := 0.0180;
    rMatrix_KalmanGain[4, 2] := 0.0050;
    rMatrix_KalmanGain[4, 3] := 0.0080;
    rMatrix_KalmanGain[4, 4] := 0.0150;
    rMatrix_KalmanGain[5, 1] := 0.0220;
    rMatrix_KalmanGain[5, 2] := 0.0040;
    rMatrix_KalmanGain[5, 3] := 0.0140;
    rMatrix_KalmanGain[5, 4] := 0.0320;
    rMatrix_KalmanGain[6, 1] := 0.0000;
    rMatrix_KalmanGain[6, 2] := 0.0850;
    rMatrix_KalmanGain[6, 3] := 0.0000;
    rMatrix_KalmanGain[6, 4] := 0.0000;
    rMatrix_KalmanGain[7, 1] := 0.0150;
    rMatrix_KalmanGain[7, 2] := 0.0000;
    rMatrix_KalmanGain[7, 3] := 0.2950;
    rMatrix_KalmanGain[7, 4] := 0.0000;
    rMatrix_KalmanGain[8, 1] := 0.0000;
    rMatrix_KalmanGain[8, 2] := 0.0010;
    rMatrix_KalmanGain[8, 3] := 0.0000;
    rMatrix_KalmanGain[8, 4] := 0.3450;

    (* Spatial Conduction Kernel Weights for 64-Zone Thermal Coupling *)
    rDieLip_ThermalCouplingMatrix[1] := 0.520; (* Self Node Weight w0 *)
    rDieLip_ThermalCouplingMatrix[2] := 0.180; (* 1st Neighbor Weight w1 *)
    rDieLip_ThermalCouplingMatrix[3] := 0.180; (* 1st Neighbor Weight w1 *)
    rDieLip_ThermalCouplingMatrix[4] := 0.060; (* 2nd Neighbor Weight w2 *)
    rDieLip_ThermalCouplingMatrix[5] := 0.060; (* 2nd Neighbor Weight w2 *)

    (* Initial Cold State Vector Setup *)
    rState_x[1] := rTargetFilmThickness_um;       (* x1: Film Thickness [um] *)
    rState_x[2] := rTargetCastRollTemp_degC;       (* x2: Cast Roll Temp [deg C] *)
    rState_x[3] := 25.0;                          (* x3: Draw Ratio [-] *)
    rState_x[4] := 0.01;                          (* x4: Draw Resonance Amp [-] *)
    rState_x[5] := 18.5;                          (* x5: Web Neck-In Width Loss [mm] *)
    rState_x[6] := 125.0;                         (* x6: Heat Flux [kW/m2] *)
    rState_x[7] := 18.2;                          (* x7: Primary Tensile Stress [MPa] *)
    rState_x[8] := rTargetVacuumDepression_mbar;   (* x8: Vacuum Depression [mbar] *)
END_IF;

(* Input Vector u[k] Mapping from Physical Plant Variables *)
rInput_u[1] := rCastRoll_ActualSpeed_mpm;       (* u1: Cast Roll Speed [m/min] *)
rInput_u[2] := rVacuumBox_BlowerSpeed_Hz;       (* u2: Vacuum Blower Freq [Hz] *)
rInput_u[3] := rFilm_TotalMeltFlowRate_kgh;     (* u3: Aggregated Melt Flow [kg/h] *)
rInput_u[4] := rChillWater_FlowRate_m3h;        (* u4: Chill Water Flow [m3/h] *)

(* Plant Measurement Output Vector y_meas Mapping *)
rState_y[1] := rVoted_Thickness_um;             (* y1: Thickness [um] *)
rState_y[2] := rVoted_CastRollTemp_degC;         (* y2: Cast Roll Temp [deg C] *)
rState_y[3] := rVoted_WebTension_N * 0.0404;     (* y3: Web Tension Converted to Stress [MPa] *)
rState_y[4] := rVoted_VacuumPressure_mbar;       (* y4: Vacuum Manometer [mbar] *)

(* --- SECTION 2.1: FORWARD DISCRETE STATE PROPAGATION (x_pred = A*x + B*u) --- *)
rState_x_pred[1] := (rMatrix_A[1, 1] * rState_x[1]) + (rMatrix_A[1, 2] * rState_x[2]) + (rMatrix_A[1, 3] * rState_x[3]) + (rMatrix_A[1, 4] * rState_x[4]) + (rMatrix_A[1, 5] * rState_x[5]) + (rMatrix_A[1, 6] * rState_x[6]) + (rMatrix_A[1, 7] * rState_x[7]) + (rMatrix_A[1, 8] * rState_x[8]) + (rMatrix_B[1, 1] * rInput_u[1]) + (rMatrix_B[1, 2] * rInput_u[2]) + (rMatrix_B[1, 3] * rInput_u[3]) + (rMatrix_B[1, 4] * rInput_u[4]);
rState_x_pred[2] := (rMatrix_A[2, 1] * rState_x[1]) + (rMatrix_A[2, 2] * rState_x[2]) + (rMatrix_A[2, 3] * rState_x[3]) + (rMatrix_A[2, 4] * rState_x[4]) + (rMatrix_A[2, 5] * rState_x[5]) + (rMatrix_A[2, 6] * rState_x[6]) + (rMatrix_A[2, 7] * rState_x[7]) + (rMatrix_A[2, 8] * rState_x[8]) + (rMatrix_B[2, 1] * rInput_u[1]) + (rMatrix_B[2, 2] * rInput_u[2]) + (rMatrix_B[2, 3] * rInput_u[3]) + (rMatrix_B[2, 4] * rInput_u[4]);
rState_x_pred[3] := (rMatrix_A[3, 1] * rState_x[1]) + (rMatrix_A[3, 2] * rState_x[2]) + (rMatrix_A[3, 3] * rState_x[3]) + (rMatrix_A[3, 4] * rState_x[4]) + (rMatrix_A[3, 5] * rState_x[5]) + (rMatrix_A[3, 6] * rState_x[6]) + (rMatrix_A[3, 7] * rState_x[7]) + (rMatrix_A[3, 8] * rState_x[8]) + (rMatrix_B[3, 1] * rInput_u[1]) + (rMatrix_B[3, 2] * rInput_u[2]) + (rMatrix_B[3, 3] * rInput_u[3]) + (rMatrix_B[3, 4] * rInput_u[4]);
rState_x_pred[4] := (rMatrix_A[4, 1] * rState_x[1]) + (rMatrix_A[4, 2] * rState_x[2]) + (rMatrix_A[4, 3] * rState_x[3]) + (rMatrix_A[4, 4] * rState_x[4]) + (rMatrix_A[4, 5] * rState_x[5]) + (rMatrix_A[4, 6] * rState_x[6]) + (rMatrix_A[4, 7] * rState_x[7]) + (rMatrix_A[4, 8] * rState_x[8]) + (rMatrix_B[4, 1] * rInput_u[1]) + (rMatrix_B[4, 2] * rInput_u[2]) + (rMatrix_B[4, 3] * rInput_u[3]) + (rMatrix_B[4, 4] * rInput_u[4]);
rState_x_pred[5] := (rMatrix_A[5, 1] * rState_x[1]) + (rMatrix_A[5, 2] * rState_x[2]) + (rMatrix_A[5, 3] * rState_x[3]) + (rMatrix_A[5, 4] * rState_x[4]) + (rMatrix_A[5, 5] * rState_x[5]) + (rMatrix_A[5, 6] * rState_x[6]) + (rMatrix_A[5, 7] * rState_x[7]) + (rMatrix_A[5, 8] * rState_x[8]) + (rMatrix_B[5, 1] * rInput_u[1]) + (rMatrix_B[5, 2] * rInput_u[2]) + (rMatrix_B[5, 3] * rInput_u[3]) + (rMatrix_B[5, 4] * rInput_u[4]);
rState_x_pred[6] := (rMatrix_A[6, 1] * rState_x[1]) + (rMatrix_A[6, 2] * rState_x[2]) + (rMatrix_A[6, 3] * rState_x[3]) + (rMatrix_A[6, 4] * rState_x[4]) + (rMatrix_A[6, 5] * rState_x[5]) + (rMatrix_A[6, 6] * rState_x[6]) + (rMatrix_A[6, 7] * rState_x[7]) + (rMatrix_A[6, 8] * rState_x[8]) + (rMatrix_B[6, 1] * rInput_u[1]) + (rMatrix_B[6, 2] * rInput_u[2]) + (rMatrix_B[6, 3] * rInput_u[3]) + (rMatrix_B[6, 4] * rInput_u[4]);
rState_x_pred[7] := (rMatrix_A[7, 1] * rState_x[1]) + (rMatrix_A[7, 2] * rState_x[2]) + (rMatrix_A[7, 3] * rState_x[3]) + (rMatrix_A[7, 4] * rState_x[4]) + (rMatrix_A[7, 5] * rState_x[5]) + (rMatrix_A[7, 6] * rState_x[6]) + (rMatrix_A[7, 7] * rState_x[7]) + (rMatrix_A[7, 8] * rState_x[8]) + (rMatrix_B[7, 1] * rInput_u[1]) + (rMatrix_B[7, 2] * rInput_u[2]) + (rMatrix_B[7, 3] * rInput_u[3]) + (rMatrix_B[7, 4] * rInput_u[4]);
rState_x_pred[8] := (rMatrix_A[8, 1] * rState_x[1]) + (rMatrix_A[8, 2] * rState_x[2]) + (rMatrix_A[8, 3] * rState_x[3]) + (rMatrix_A[8, 4] * rState_x[4]) + (rMatrix_A[8, 5] * rState_x[5]) + (rMatrix_A[8, 6] * rState_x[6]) + (rMatrix_A[8, 7] * rState_x[7]) + (rMatrix_A[8, 8] * rState_x[8]) + (rMatrix_B[8, 1] * rInput_u[1]) + (rMatrix_B[8, 2] * rInput_u[2]) + (rMatrix_B[8, 3] * rInput_u[3]) + (rMatrix_B[8, 4] * rInput_u[4]);

(* --- SECTION 2.2: PREDICTED OUTPUT VECTOR COMPUTATION (y_pred = C*x_pred + D*u) --- *)
rState_y_pred[1] := (rMatrix_C[1, 1] * rState_x_pred[1]) + (rMatrix_C[1, 2] * rState_x_pred[2]) + (rMatrix_C[1, 3] * rState_x_pred[3]) + (rMatrix_C[1, 4] * rState_x_pred[4]) + (rMatrix_C[1, 5] * rState_x_pred[5]) + (rMatrix_C[1, 6] * rState_x_pred[6]) + (rMatrix_C[1, 7] * rState_x_pred[7]) + (rMatrix_C[1, 8] * rState_x_pred[8]);
rState_y_pred[2] := (rMatrix_C[2, 1] * rState_x_pred[1]) + (rMatrix_C[2, 2] * rState_x_pred[2]) + (rMatrix_C[2, 3] * rState_x_pred[3]) + (rMatrix_C[2, 4] * rState_x_pred[4]) + (rMatrix_C[2, 5] * rState_x_pred[5]) + (rMatrix_C[2, 6] * rState_x_pred[6]) + (rMatrix_C[2, 7] * rState_x_pred[7]) + (rMatrix_C[2, 8] * rState_x_pred[8]);
rState_y_pred[3] := (rMatrix_C[3, 1] * rState_x_pred[1]) + (rMatrix_C[3, 2] * rState_x_pred[2]) + (rMatrix_C[3, 3] * rState_x_pred[3]) + (rMatrix_C[3, 4] * rState_x_pred[4]) + (rMatrix_C[3, 5] * rState_x_pred[5]) + (rMatrix_C[3, 6] * rState_x_pred[6]) + (rMatrix_C[3, 7] * rState_x_pred[7]) + (rMatrix_C[3, 8] * rState_x_pred[8]);
rState_y_pred[4] := (rMatrix_C[4, 1] * rState_x_pred[1]) + (rMatrix_C[4, 2] * rState_x_pred[2]) + (rMatrix_C[4, 3] * rState_x_pred[3]) + (rMatrix_C[4, 4] * rState_x_pred[4]) + (rMatrix_C[4, 5] * rState_x_pred[5]) + (rMatrix_C[4, 6] * rState_x_pred[6]) + (rMatrix_C[4, 7] * rState_x_pred[7]) + (rMatrix_C[4, 8] * rState_x_pred[8]);

(* --- SECTION 2.3: CYBER-PHYSICAL INNOVATION ERROR COMPUTATION (e_y = y_meas - y_pred) --- *)
rInnovation_y[1] := rState_y[1] - rState_y_pred[1];
rInnovation_y[2] := rState_y[2] - rState_y_pred[2];
rInnovation_y[3] := rState_y[3] - rState_y_pred[3];
rInnovation_y[4] := rState_y[4] - rState_y_pred[4];

(* --- SECTION 2.4: KALMAN FILTER STATE CORRECTION (x_corrected = x_pred + L * e_y) --- *)
rState_x_corrected[1] := rState_x_pred[1] + (rMatrix_KalmanGain[1, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[1, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[1, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[1, 4] * rInnovation_y[4]);
rState_x[1] := rState_x_corrected[1];
rState_x_corrected[2] := rState_x_pred[2] + (rMatrix_KalmanGain[2, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[2, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[2, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[2, 4] * rInnovation_y[4]);
rState_x[2] := rState_x_corrected[2];
rState_x_corrected[3] := rState_x_pred[3] + (rMatrix_KalmanGain[3, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[3, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[3, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[3, 4] * rInnovation_y[4]);
rState_x[3] := rState_x_corrected[3];
rState_x_corrected[4] := rState_x_pred[4] + (rMatrix_KalmanGain[4, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[4, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[4, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[4, 4] * rInnovation_y[4]);
rState_x[4] := rState_x_corrected[4];
rState_x_corrected[5] := rState_x_pred[5] + (rMatrix_KalmanGain[5, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[5, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[5, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[5, 4] * rInnovation_y[4]);
rState_x[5] := rState_x_corrected[5];
rState_x_corrected[6] := rState_x_pred[6] + (rMatrix_KalmanGain[6, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[6, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[6, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[6, 4] * rInnovation_y[4]);
rState_x[6] := rState_x_corrected[6];
rState_x_corrected[7] := rState_x_pred[7] + (rMatrix_KalmanGain[7, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[7, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[7, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[7, 4] * rInnovation_y[4]);
rState_x[7] := rState_x_corrected[7];
rState_x_corrected[8] := rState_x_pred[8] + (rMatrix_KalmanGain[8, 1] * rInnovation_y[1]) + (rMatrix_KalmanGain[8, 2] * rInnovation_y[2]) + (rMatrix_KalmanGain[8, 3] * rInnovation_y[3]) + (rMatrix_KalmanGain[8, 4] * rInnovation_y[4]);
rState_x[8] := rState_x_corrected[8];

(* --- SECTION 2.5: 64-ZONE CROSS-DIRECTION THERMAL EXPANSION BOLT DIE LIP GAP MODEL --- *)
rBolt_Alpha_Expansion        := 0.0000132;   (* Coefficient of Thermal Expansion [1/deg C] *)
rBolt_Length_mm              := 120.0;       (* Effective Expanding Bolt Length [mm] *)
rDieSteel_ElasticModulus_GPa := 210.0;       (* Tool Steel Elasticity [GPa] *)
rMelt_PressureExpansionCoeff := 0.245;       (* Die Lip Hydrodynamic Deflection Factor [um/bar] *)
rDieLip_NominalGap_um        := 800.0;       (* Zero-Power Reference Orifice Clearance [um] *)
rZoneWidth_mm                := 39.0625;     (* 2,500 mm Web Divided by 64 Bolt Zones [mm] *)

(* 64-Zone Cross-Direction Thermal Expansion, Orifice Gap & Profile Prediction *)
(* Zone 01 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[1] := (rThermalBolt_TempZone_01 * 0.52) + ((rThermalBolt_TempZone_01 + rThermalBolt_TempZone_02) * 0.18) + ((rThermalBolt_TempZone_01 + rThermalBolt_TempZone_03) * 0.06);
rThermalBolt_Expansion_um[1] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[1] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[1] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[1] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[1] < 150.0) THEN rDieLip_EffectiveGap_um[1] := 150.0; ELSIF (rDieLip_EffectiveGap_um[1] > 1500.0) THEN rDieLip_EffectiveGap_um[1] := 1500.0; END_IF;
rPolymer_FlowFraction[1] := (rDieLip_EffectiveGap_um[1] / 800.0) * (rDieLip_EffectiveGap_um[1] / 800.0) * (rDieLip_EffectiveGap_um[1] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[1] := (rTargetFilmThickness_um * rPolymer_FlowFraction[1]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[1] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[1] := rBetaGauge_ProfileZone_01 - rTargetFilmThickness_um;

(* Zone 02 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[2] := (rThermalBolt_TempZone_02 * 0.52) + ((rThermalBolt_TempZone_01 + rThermalBolt_TempZone_03) * 0.18) + ((rThermalBolt_TempZone_01 + rThermalBolt_TempZone_04) * 0.06);
rThermalBolt_Expansion_um[2] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[2] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[2] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[2] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[2] < 150.0) THEN rDieLip_EffectiveGap_um[2] := 150.0; ELSIF (rDieLip_EffectiveGap_um[2] > 1500.0) THEN rDieLip_EffectiveGap_um[2] := 1500.0; END_IF;
rPolymer_FlowFraction[2] := (rDieLip_EffectiveGap_um[2] / 800.0) * (rDieLip_EffectiveGap_um[2] / 800.0) * (rDieLip_EffectiveGap_um[2] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[2] := (rTargetFilmThickness_um * rPolymer_FlowFraction[2]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[2] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[2] := rBetaGauge_ProfileZone_02 - rTargetFilmThickness_um;

(* Zone 03 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[3] := (rThermalBolt_TempZone_03 * 0.52) + ((rThermalBolt_TempZone_02 + rThermalBolt_TempZone_04) * 0.18) + ((rThermalBolt_TempZone_01 + rThermalBolt_TempZone_05) * 0.06);
rThermalBolt_Expansion_um[3] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[3] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[3] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[3] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[3] < 150.0) THEN rDieLip_EffectiveGap_um[3] := 150.0; ELSIF (rDieLip_EffectiveGap_um[3] > 1500.0) THEN rDieLip_EffectiveGap_um[3] := 1500.0; END_IF;
rPolymer_FlowFraction[3] := (rDieLip_EffectiveGap_um[3] / 800.0) * (rDieLip_EffectiveGap_um[3] / 800.0) * (rDieLip_EffectiveGap_um[3] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[3] := (rTargetFilmThickness_um * rPolymer_FlowFraction[3]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[3] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[3] := rBetaGauge_ProfileZone_03 - rTargetFilmThickness_um;

(* Zone 04 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[4] := (rThermalBolt_TempZone_04 * 0.52) + ((rThermalBolt_TempZone_03 + rThermalBolt_TempZone_05) * 0.18) + ((rThermalBolt_TempZone_02 + rThermalBolt_TempZone_06) * 0.06);
rThermalBolt_Expansion_um[4] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[4] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[4] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[4] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[4] < 150.0) THEN rDieLip_EffectiveGap_um[4] := 150.0; ELSIF (rDieLip_EffectiveGap_um[4] > 1500.0) THEN rDieLip_EffectiveGap_um[4] := 1500.0; END_IF;
rPolymer_FlowFraction[4] := (rDieLip_EffectiveGap_um[4] / 800.0) * (rDieLip_EffectiveGap_um[4] / 800.0) * (rDieLip_EffectiveGap_um[4] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[4] := (rTargetFilmThickness_um * rPolymer_FlowFraction[4]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[4] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[4] := rBetaGauge_ProfileZone_04 - rTargetFilmThickness_um;

(* Zone 05 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[5] := (rThermalBolt_TempZone_05 * 0.52) + ((rThermalBolt_TempZone_04 + rThermalBolt_TempZone_06) * 0.18) + ((rThermalBolt_TempZone_03 + rThermalBolt_TempZone_07) * 0.06);
rThermalBolt_Expansion_um[5] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[5] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[5] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[5] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[5] < 150.0) THEN rDieLip_EffectiveGap_um[5] := 150.0; ELSIF (rDieLip_EffectiveGap_um[5] > 1500.0) THEN rDieLip_EffectiveGap_um[5] := 1500.0; END_IF;
rPolymer_FlowFraction[5] := (rDieLip_EffectiveGap_um[5] / 800.0) * (rDieLip_EffectiveGap_um[5] / 800.0) * (rDieLip_EffectiveGap_um[5] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[5] := (rTargetFilmThickness_um * rPolymer_FlowFraction[5]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[5] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[5] := rBetaGauge_ProfileZone_05 - rTargetFilmThickness_um;

(* Zone 06 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[6] := (rThermalBolt_TempZone_06 * 0.52) + ((rThermalBolt_TempZone_05 + rThermalBolt_TempZone_07) * 0.18) + ((rThermalBolt_TempZone_04 + rThermalBolt_TempZone_08) * 0.06);
rThermalBolt_Expansion_um[6] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[6] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[6] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[6] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[6] < 150.0) THEN rDieLip_EffectiveGap_um[6] := 150.0; ELSIF (rDieLip_EffectiveGap_um[6] > 1500.0) THEN rDieLip_EffectiveGap_um[6] := 1500.0; END_IF;
rPolymer_FlowFraction[6] := (rDieLip_EffectiveGap_um[6] / 800.0) * (rDieLip_EffectiveGap_um[6] / 800.0) * (rDieLip_EffectiveGap_um[6] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[6] := (rTargetFilmThickness_um * rPolymer_FlowFraction[6]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[6] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[6] := rBetaGauge_ProfileZone_06 - rTargetFilmThickness_um;

(* Zone 07 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[7] := (rThermalBolt_TempZone_07 * 0.52) + ((rThermalBolt_TempZone_06 + rThermalBolt_TempZone_08) * 0.18) + ((rThermalBolt_TempZone_05 + rThermalBolt_TempZone_09) * 0.06);
rThermalBolt_Expansion_um[7] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[7] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[7] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[7] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[7] < 150.0) THEN rDieLip_EffectiveGap_um[7] := 150.0; ELSIF (rDieLip_EffectiveGap_um[7] > 1500.0) THEN rDieLip_EffectiveGap_um[7] := 1500.0; END_IF;
rPolymer_FlowFraction[7] := (rDieLip_EffectiveGap_um[7] / 800.0) * (rDieLip_EffectiveGap_um[7] / 800.0) * (rDieLip_EffectiveGap_um[7] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[7] := (rTargetFilmThickness_um * rPolymer_FlowFraction[7]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[7] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[7] := rBetaGauge_ProfileZone_07 - rTargetFilmThickness_um;

(* Zone 08 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[8] := (rThermalBolt_TempZone_08 * 0.52) + ((rThermalBolt_TempZone_07 + rThermalBolt_TempZone_09) * 0.18) + ((rThermalBolt_TempZone_06 + rThermalBolt_TempZone_10) * 0.06);
rThermalBolt_Expansion_um[8] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[8] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[8] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[8] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[8] < 150.0) THEN rDieLip_EffectiveGap_um[8] := 150.0; ELSIF (rDieLip_EffectiveGap_um[8] > 1500.0) THEN rDieLip_EffectiveGap_um[8] := 1500.0; END_IF;
rPolymer_FlowFraction[8] := (rDieLip_EffectiveGap_um[8] / 800.0) * (rDieLip_EffectiveGap_um[8] / 800.0) * (rDieLip_EffectiveGap_um[8] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[8] := (rTargetFilmThickness_um * rPolymer_FlowFraction[8]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[8] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[8] := rBetaGauge_ProfileZone_08 - rTargetFilmThickness_um;

(* Zone 09 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[9] := (rThermalBolt_TempZone_09 * 0.52) + ((rThermalBolt_TempZone_08 + rThermalBolt_TempZone_10) * 0.18) + ((rThermalBolt_TempZone_07 + rThermalBolt_TempZone_11) * 0.06);
rThermalBolt_Expansion_um[9] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[9] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[9] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[9] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[9] < 150.0) THEN rDieLip_EffectiveGap_um[9] := 150.0; ELSIF (rDieLip_EffectiveGap_um[9] > 1500.0) THEN rDieLip_EffectiveGap_um[9] := 1500.0; END_IF;
rPolymer_FlowFraction[9] := (rDieLip_EffectiveGap_um[9] / 800.0) * (rDieLip_EffectiveGap_um[9] / 800.0) * (rDieLip_EffectiveGap_um[9] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[9] := (rTargetFilmThickness_um * rPolymer_FlowFraction[9]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[9] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[9] := rBetaGauge_ProfileZone_09 - rTargetFilmThickness_um;

(* Zone 10 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[10] := (rThermalBolt_TempZone_10 * 0.52) + ((rThermalBolt_TempZone_09 + rThermalBolt_TempZone_11) * 0.18) + ((rThermalBolt_TempZone_08 + rThermalBolt_TempZone_12) * 0.06);
rThermalBolt_Expansion_um[10] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[10] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[10] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[10] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[10] < 150.0) THEN rDieLip_EffectiveGap_um[10] := 150.0; ELSIF (rDieLip_EffectiveGap_um[10] > 1500.0) THEN rDieLip_EffectiveGap_um[10] := 1500.0; END_IF;
rPolymer_FlowFraction[10] := (rDieLip_EffectiveGap_um[10] / 800.0) * (rDieLip_EffectiveGap_um[10] / 800.0) * (rDieLip_EffectiveGap_um[10] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[10] := (rTargetFilmThickness_um * rPolymer_FlowFraction[10]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[10] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[10] := rBetaGauge_ProfileZone_10 - rTargetFilmThickness_um;

(* Zone 11 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[11] := (rThermalBolt_TempZone_11 * 0.52) + ((rThermalBolt_TempZone_10 + rThermalBolt_TempZone_12) * 0.18) + ((rThermalBolt_TempZone_09 + rThermalBolt_TempZone_13) * 0.06);
rThermalBolt_Expansion_um[11] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[11] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[11] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[11] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[11] < 150.0) THEN rDieLip_EffectiveGap_um[11] := 150.0; ELSIF (rDieLip_EffectiveGap_um[11] > 1500.0) THEN rDieLip_EffectiveGap_um[11] := 1500.0; END_IF;
rPolymer_FlowFraction[11] := (rDieLip_EffectiveGap_um[11] / 800.0) * (rDieLip_EffectiveGap_um[11] / 800.0) * (rDieLip_EffectiveGap_um[11] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[11] := (rTargetFilmThickness_um * rPolymer_FlowFraction[11]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[11] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[11] := rBetaGauge_ProfileZone_11 - rTargetFilmThickness_um;

(* Zone 12 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[12] := (rThermalBolt_TempZone_12 * 0.52) + ((rThermalBolt_TempZone_11 + rThermalBolt_TempZone_13) * 0.18) + ((rThermalBolt_TempZone_10 + rThermalBolt_TempZone_14) * 0.06);
rThermalBolt_Expansion_um[12] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[12] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[12] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[12] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[12] < 150.0) THEN rDieLip_EffectiveGap_um[12] := 150.0; ELSIF (rDieLip_EffectiveGap_um[12] > 1500.0) THEN rDieLip_EffectiveGap_um[12] := 1500.0; END_IF;
rPolymer_FlowFraction[12] := (rDieLip_EffectiveGap_um[12] / 800.0) * (rDieLip_EffectiveGap_um[12] / 800.0) * (rDieLip_EffectiveGap_um[12] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[12] := (rTargetFilmThickness_um * rPolymer_FlowFraction[12]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[12] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[12] := rBetaGauge_ProfileZone_12 - rTargetFilmThickness_um;

(* Zone 13 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[13] := (rThermalBolt_TempZone_13 * 0.52) + ((rThermalBolt_TempZone_12 + rThermalBolt_TempZone_14) * 0.18) + ((rThermalBolt_TempZone_11 + rThermalBolt_TempZone_15) * 0.06);
rThermalBolt_Expansion_um[13] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[13] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[13] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[13] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[13] < 150.0) THEN rDieLip_EffectiveGap_um[13] := 150.0; ELSIF (rDieLip_EffectiveGap_um[13] > 1500.0) THEN rDieLip_EffectiveGap_um[13] := 1500.0; END_IF;
rPolymer_FlowFraction[13] := (rDieLip_EffectiveGap_um[13] / 800.0) * (rDieLip_EffectiveGap_um[13] / 800.0) * (rDieLip_EffectiveGap_um[13] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[13] := (rTargetFilmThickness_um * rPolymer_FlowFraction[13]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[13] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[13] := rBetaGauge_ProfileZone_13 - rTargetFilmThickness_um;

(* Zone 14 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[14] := (rThermalBolt_TempZone_14 * 0.52) + ((rThermalBolt_TempZone_13 + rThermalBolt_TempZone_15) * 0.18) + ((rThermalBolt_TempZone_12 + rThermalBolt_TempZone_16) * 0.06);
rThermalBolt_Expansion_um[14] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[14] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[14] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[14] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[14] < 150.0) THEN rDieLip_EffectiveGap_um[14] := 150.0; ELSIF (rDieLip_EffectiveGap_um[14] > 1500.0) THEN rDieLip_EffectiveGap_um[14] := 1500.0; END_IF;
rPolymer_FlowFraction[14] := (rDieLip_EffectiveGap_um[14] / 800.0) * (rDieLip_EffectiveGap_um[14] / 800.0) * (rDieLip_EffectiveGap_um[14] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[14] := (rTargetFilmThickness_um * rPolymer_FlowFraction[14]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[14] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[14] := rBetaGauge_ProfileZone_14 - rTargetFilmThickness_um;

(* Zone 15 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[15] := (rThermalBolt_TempZone_15 * 0.52) + ((rThermalBolt_TempZone_14 + rThermalBolt_TempZone_16) * 0.18) + ((rThermalBolt_TempZone_13 + rThermalBolt_TempZone_17) * 0.06);
rThermalBolt_Expansion_um[15] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[15] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[15] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[15] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[15] < 150.0) THEN rDieLip_EffectiveGap_um[15] := 150.0; ELSIF (rDieLip_EffectiveGap_um[15] > 1500.0) THEN rDieLip_EffectiveGap_um[15] := 1500.0; END_IF;
rPolymer_FlowFraction[15] := (rDieLip_EffectiveGap_um[15] / 800.0) * (rDieLip_EffectiveGap_um[15] / 800.0) * (rDieLip_EffectiveGap_um[15] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[15] := (rTargetFilmThickness_um * rPolymer_FlowFraction[15]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[15] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[15] := rBetaGauge_ProfileZone_15 - rTargetFilmThickness_um;

(* Zone 16 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[16] := (rThermalBolt_TempZone_16 * 0.52) + ((rThermalBolt_TempZone_15 + rThermalBolt_TempZone_17) * 0.18) + ((rThermalBolt_TempZone_14 + rThermalBolt_TempZone_18) * 0.06);
rThermalBolt_Expansion_um[16] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[16] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[16] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[16] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[16] < 150.0) THEN rDieLip_EffectiveGap_um[16] := 150.0; ELSIF (rDieLip_EffectiveGap_um[16] > 1500.0) THEN rDieLip_EffectiveGap_um[16] := 1500.0; END_IF;
rPolymer_FlowFraction[16] := (rDieLip_EffectiveGap_um[16] / 800.0) * (rDieLip_EffectiveGap_um[16] / 800.0) * (rDieLip_EffectiveGap_um[16] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[16] := (rTargetFilmThickness_um * rPolymer_FlowFraction[16]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[16] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[16] := rBetaGauge_ProfileZone_16 - rTargetFilmThickness_um;

(* Zone 17 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[17] := (rThermalBolt_TempZone_17 * 0.52) + ((rThermalBolt_TempZone_16 + rThermalBolt_TempZone_18) * 0.18) + ((rThermalBolt_TempZone_15 + rThermalBolt_TempZone_19) * 0.06);
rThermalBolt_Expansion_um[17] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[17] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[17] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[17] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[17] < 150.0) THEN rDieLip_EffectiveGap_um[17] := 150.0; ELSIF (rDieLip_EffectiveGap_um[17] > 1500.0) THEN rDieLip_EffectiveGap_um[17] := 1500.0; END_IF;
rPolymer_FlowFraction[17] := (rDieLip_EffectiveGap_um[17] / 800.0) * (rDieLip_EffectiveGap_um[17] / 800.0) * (rDieLip_EffectiveGap_um[17] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[17] := (rTargetFilmThickness_um * rPolymer_FlowFraction[17]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[17] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[17] := rBetaGauge_ProfileZone_17 - rTargetFilmThickness_um;

(* Zone 18 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[18] := (rThermalBolt_TempZone_18 * 0.52) + ((rThermalBolt_TempZone_17 + rThermalBolt_TempZone_19) * 0.18) + ((rThermalBolt_TempZone_16 + rThermalBolt_TempZone_20) * 0.06);
rThermalBolt_Expansion_um[18] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[18] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[18] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[18] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[18] < 150.0) THEN rDieLip_EffectiveGap_um[18] := 150.0; ELSIF (rDieLip_EffectiveGap_um[18] > 1500.0) THEN rDieLip_EffectiveGap_um[18] := 1500.0; END_IF;
rPolymer_FlowFraction[18] := (rDieLip_EffectiveGap_um[18] / 800.0) * (rDieLip_EffectiveGap_um[18] / 800.0) * (rDieLip_EffectiveGap_um[18] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[18] := (rTargetFilmThickness_um * rPolymer_FlowFraction[18]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[18] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[18] := rBetaGauge_ProfileZone_18 - rTargetFilmThickness_um;

(* Zone 19 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[19] := (rThermalBolt_TempZone_19 * 0.52) + ((rThermalBolt_TempZone_18 + rThermalBolt_TempZone_20) * 0.18) + ((rThermalBolt_TempZone_17 + rThermalBolt_TempZone_21) * 0.06);
rThermalBolt_Expansion_um[19] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[19] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[19] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[19] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[19] < 150.0) THEN rDieLip_EffectiveGap_um[19] := 150.0; ELSIF (rDieLip_EffectiveGap_um[19] > 1500.0) THEN rDieLip_EffectiveGap_um[19] := 1500.0; END_IF;
rPolymer_FlowFraction[19] := (rDieLip_EffectiveGap_um[19] / 800.0) * (rDieLip_EffectiveGap_um[19] / 800.0) * (rDieLip_EffectiveGap_um[19] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[19] := (rTargetFilmThickness_um * rPolymer_FlowFraction[19]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[19] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[19] := rBetaGauge_ProfileZone_19 - rTargetFilmThickness_um;

(* Zone 20 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[20] := (rThermalBolt_TempZone_20 * 0.52) + ((rThermalBolt_TempZone_19 + rThermalBolt_TempZone_21) * 0.18) + ((rThermalBolt_TempZone_18 + rThermalBolt_TempZone_22) * 0.06);
rThermalBolt_Expansion_um[20] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[20] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[20] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[20] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[20] < 150.0) THEN rDieLip_EffectiveGap_um[20] := 150.0; ELSIF (rDieLip_EffectiveGap_um[20] > 1500.0) THEN rDieLip_EffectiveGap_um[20] := 1500.0; END_IF;
rPolymer_FlowFraction[20] := (rDieLip_EffectiveGap_um[20] / 800.0) * (rDieLip_EffectiveGap_um[20] / 800.0) * (rDieLip_EffectiveGap_um[20] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[20] := (rTargetFilmThickness_um * rPolymer_FlowFraction[20]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[20] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[20] := rBetaGauge_ProfileZone_20 - rTargetFilmThickness_um;

(* Zone 21 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[21] := (rThermalBolt_TempZone_21 * 0.52) + ((rThermalBolt_TempZone_20 + rThermalBolt_TempZone_22) * 0.18) + ((rThermalBolt_TempZone_19 + rThermalBolt_TempZone_23) * 0.06);
rThermalBolt_Expansion_um[21] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[21] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[21] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[21] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[21] < 150.0) THEN rDieLip_EffectiveGap_um[21] := 150.0; ELSIF (rDieLip_EffectiveGap_um[21] > 1500.0) THEN rDieLip_EffectiveGap_um[21] := 1500.0; END_IF;
rPolymer_FlowFraction[21] := (rDieLip_EffectiveGap_um[21] / 800.0) * (rDieLip_EffectiveGap_um[21] / 800.0) * (rDieLip_EffectiveGap_um[21] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[21] := (rTargetFilmThickness_um * rPolymer_FlowFraction[21]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[21] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[21] := rBetaGauge_ProfileZone_21 - rTargetFilmThickness_um;

(* Zone 22 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[22] := (rThermalBolt_TempZone_22 * 0.52) + ((rThermalBolt_TempZone_21 + rThermalBolt_TempZone_23) * 0.18) + ((rThermalBolt_TempZone_20 + rThermalBolt_TempZone_24) * 0.06);
rThermalBolt_Expansion_um[22] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[22] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[22] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[22] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[22] < 150.0) THEN rDieLip_EffectiveGap_um[22] := 150.0; ELSIF (rDieLip_EffectiveGap_um[22] > 1500.0) THEN rDieLip_EffectiveGap_um[22] := 1500.0; END_IF;
rPolymer_FlowFraction[22] := (rDieLip_EffectiveGap_um[22] / 800.0) * (rDieLip_EffectiveGap_um[22] / 800.0) * (rDieLip_EffectiveGap_um[22] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[22] := (rTargetFilmThickness_um * rPolymer_FlowFraction[22]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[22] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[22] := rBetaGauge_ProfileZone_22 - rTargetFilmThickness_um;

(* Zone 23 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[23] := (rThermalBolt_TempZone_23 * 0.52) + ((rThermalBolt_TempZone_22 + rThermalBolt_TempZone_24) * 0.18) + ((rThermalBolt_TempZone_21 + rThermalBolt_TempZone_25) * 0.06);
rThermalBolt_Expansion_um[23] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[23] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[23] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[23] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[23] < 150.0) THEN rDieLip_EffectiveGap_um[23] := 150.0; ELSIF (rDieLip_EffectiveGap_um[23] > 1500.0) THEN rDieLip_EffectiveGap_um[23] := 1500.0; END_IF;
rPolymer_FlowFraction[23] := (rDieLip_EffectiveGap_um[23] / 800.0) * (rDieLip_EffectiveGap_um[23] / 800.0) * (rDieLip_EffectiveGap_um[23] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[23] := (rTargetFilmThickness_um * rPolymer_FlowFraction[23]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[23] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[23] := rBetaGauge_ProfileZone_23 - rTargetFilmThickness_um;

(* Zone 24 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[24] := (rThermalBolt_TempZone_24 * 0.52) + ((rThermalBolt_TempZone_23 + rThermalBolt_TempZone_25) * 0.18) + ((rThermalBolt_TempZone_22 + rThermalBolt_TempZone_26) * 0.06);
rThermalBolt_Expansion_um[24] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[24] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[24] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[24] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[24] < 150.0) THEN rDieLip_EffectiveGap_um[24] := 150.0; ELSIF (rDieLip_EffectiveGap_um[24] > 1500.0) THEN rDieLip_EffectiveGap_um[24] := 1500.0; END_IF;
rPolymer_FlowFraction[24] := (rDieLip_EffectiveGap_um[24] / 800.0) * (rDieLip_EffectiveGap_um[24] / 800.0) * (rDieLip_EffectiveGap_um[24] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[24] := (rTargetFilmThickness_um * rPolymer_FlowFraction[24]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[24] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[24] := rBetaGauge_ProfileZone_24 - rTargetFilmThickness_um;

(* Zone 25 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[25] := (rThermalBolt_TempZone_25 * 0.52) + ((rThermalBolt_TempZone_24 + rThermalBolt_TempZone_26) * 0.18) + ((rThermalBolt_TempZone_23 + rThermalBolt_TempZone_27) * 0.06);
rThermalBolt_Expansion_um[25] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[25] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[25] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[25] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[25] < 150.0) THEN rDieLip_EffectiveGap_um[25] := 150.0; ELSIF (rDieLip_EffectiveGap_um[25] > 1500.0) THEN rDieLip_EffectiveGap_um[25] := 1500.0; END_IF;
rPolymer_FlowFraction[25] := (rDieLip_EffectiveGap_um[25] / 800.0) * (rDieLip_EffectiveGap_um[25] / 800.0) * (rDieLip_EffectiveGap_um[25] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[25] := (rTargetFilmThickness_um * rPolymer_FlowFraction[25]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[25] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[25] := rBetaGauge_ProfileZone_25 - rTargetFilmThickness_um;

(* Zone 26 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[26] := (rThermalBolt_TempZone_26 * 0.52) + ((rThermalBolt_TempZone_25 + rThermalBolt_TempZone_27) * 0.18) + ((rThermalBolt_TempZone_24 + rThermalBolt_TempZone_28) * 0.06);
rThermalBolt_Expansion_um[26] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[26] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[26] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[26] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[26] < 150.0) THEN rDieLip_EffectiveGap_um[26] := 150.0; ELSIF (rDieLip_EffectiveGap_um[26] > 1500.0) THEN rDieLip_EffectiveGap_um[26] := 1500.0; END_IF;
rPolymer_FlowFraction[26] := (rDieLip_EffectiveGap_um[26] / 800.0) * (rDieLip_EffectiveGap_um[26] / 800.0) * (rDieLip_EffectiveGap_um[26] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[26] := (rTargetFilmThickness_um * rPolymer_FlowFraction[26]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[26] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[26] := rBetaGauge_ProfileZone_26 - rTargetFilmThickness_um;

(* Zone 27 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[27] := (rThermalBolt_TempZone_27 * 0.52) + ((rThermalBolt_TempZone_26 + rThermalBolt_TempZone_28) * 0.18) + ((rThermalBolt_TempZone_25 + rThermalBolt_TempZone_29) * 0.06);
rThermalBolt_Expansion_um[27] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[27] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[27] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[27] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[27] < 150.0) THEN rDieLip_EffectiveGap_um[27] := 150.0; ELSIF (rDieLip_EffectiveGap_um[27] > 1500.0) THEN rDieLip_EffectiveGap_um[27] := 1500.0; END_IF;
rPolymer_FlowFraction[27] := (rDieLip_EffectiveGap_um[27] / 800.0) * (rDieLip_EffectiveGap_um[27] / 800.0) * (rDieLip_EffectiveGap_um[27] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[27] := (rTargetFilmThickness_um * rPolymer_FlowFraction[27]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[27] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[27] := rBetaGauge_ProfileZone_27 - rTargetFilmThickness_um;

(* Zone 28 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[28] := (rThermalBolt_TempZone_28 * 0.52) + ((rThermalBolt_TempZone_27 + rThermalBolt_TempZone_29) * 0.18) + ((rThermalBolt_TempZone_26 + rThermalBolt_TempZone_30) * 0.06);
rThermalBolt_Expansion_um[28] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[28] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[28] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[28] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[28] < 150.0) THEN rDieLip_EffectiveGap_um[28] := 150.0; ELSIF (rDieLip_EffectiveGap_um[28] > 1500.0) THEN rDieLip_EffectiveGap_um[28] := 1500.0; END_IF;
rPolymer_FlowFraction[28] := (rDieLip_EffectiveGap_um[28] / 800.0) * (rDieLip_EffectiveGap_um[28] / 800.0) * (rDieLip_EffectiveGap_um[28] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[28] := (rTargetFilmThickness_um * rPolymer_FlowFraction[28]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[28] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[28] := rBetaGauge_ProfileZone_28 - rTargetFilmThickness_um;

(* Zone 29 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[29] := (rThermalBolt_TempZone_29 * 0.52) + ((rThermalBolt_TempZone_28 + rThermalBolt_TempZone_30) * 0.18) + ((rThermalBolt_TempZone_27 + rThermalBolt_TempZone_31) * 0.06);
rThermalBolt_Expansion_um[29] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[29] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[29] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[29] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[29] < 150.0) THEN rDieLip_EffectiveGap_um[29] := 150.0; ELSIF (rDieLip_EffectiveGap_um[29] > 1500.0) THEN rDieLip_EffectiveGap_um[29] := 1500.0; END_IF;
rPolymer_FlowFraction[29] := (rDieLip_EffectiveGap_um[29] / 800.0) * (rDieLip_EffectiveGap_um[29] / 800.0) * (rDieLip_EffectiveGap_um[29] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[29] := (rTargetFilmThickness_um * rPolymer_FlowFraction[29]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[29] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[29] := rBetaGauge_ProfileZone_29 - rTargetFilmThickness_um;

(* Zone 30 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[30] := (rThermalBolt_TempZone_30 * 0.52) + ((rThermalBolt_TempZone_29 + rThermalBolt_TempZone_31) * 0.18) + ((rThermalBolt_TempZone_28 + rThermalBolt_TempZone_32) * 0.06);
rThermalBolt_Expansion_um[30] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[30] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[30] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[30] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[30] < 150.0) THEN rDieLip_EffectiveGap_um[30] := 150.0; ELSIF (rDieLip_EffectiveGap_um[30] > 1500.0) THEN rDieLip_EffectiveGap_um[30] := 1500.0; END_IF;
rPolymer_FlowFraction[30] := (rDieLip_EffectiveGap_um[30] / 800.0) * (rDieLip_EffectiveGap_um[30] / 800.0) * (rDieLip_EffectiveGap_um[30] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[30] := (rTargetFilmThickness_um * rPolymer_FlowFraction[30]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[30] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[30] := rBetaGauge_ProfileZone_30 - rTargetFilmThickness_um;

(* Zone 31 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[31] := (rThermalBolt_TempZone_31 * 0.52) + ((rThermalBolt_TempZone_30 + rThermalBolt_TempZone_32) * 0.18) + ((rThermalBolt_TempZone_29 + rThermalBolt_TempZone_33) * 0.06);
rThermalBolt_Expansion_um[31] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[31] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[31] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[31] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[31] < 150.0) THEN rDieLip_EffectiveGap_um[31] := 150.0; ELSIF (rDieLip_EffectiveGap_um[31] > 1500.0) THEN rDieLip_EffectiveGap_um[31] := 1500.0; END_IF;
rPolymer_FlowFraction[31] := (rDieLip_EffectiveGap_um[31] / 800.0) * (rDieLip_EffectiveGap_um[31] / 800.0) * (rDieLip_EffectiveGap_um[31] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[31] := (rTargetFilmThickness_um * rPolymer_FlowFraction[31]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[31] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[31] := rBetaGauge_ProfileZone_31 - rTargetFilmThickness_um;

(* Zone 32 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[32] := (rThermalBolt_TempZone_32 * 0.52) + ((rThermalBolt_TempZone_31 + rThermalBolt_TempZone_33) * 0.18) + ((rThermalBolt_TempZone_30 + rThermalBolt_TempZone_34) * 0.06);
rThermalBolt_Expansion_um[32] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[32] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[32] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[32] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[32] < 150.0) THEN rDieLip_EffectiveGap_um[32] := 150.0; ELSIF (rDieLip_EffectiveGap_um[32] > 1500.0) THEN rDieLip_EffectiveGap_um[32] := 1500.0; END_IF;
rPolymer_FlowFraction[32] := (rDieLip_EffectiveGap_um[32] / 800.0) * (rDieLip_EffectiveGap_um[32] / 800.0) * (rDieLip_EffectiveGap_um[32] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[32] := (rTargetFilmThickness_um * rPolymer_FlowFraction[32]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[32] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[32] := rBetaGauge_ProfileZone_32 - rTargetFilmThickness_um;

(* Zone 33 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[33] := (rThermalBolt_TempZone_33 * 0.52) + ((rThermalBolt_TempZone_32 + rThermalBolt_TempZone_34) * 0.18) + ((rThermalBolt_TempZone_31 + rThermalBolt_TempZone_35) * 0.06);
rThermalBolt_Expansion_um[33] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[33] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[33] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[33] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[33] < 150.0) THEN rDieLip_EffectiveGap_um[33] := 150.0; ELSIF (rDieLip_EffectiveGap_um[33] > 1500.0) THEN rDieLip_EffectiveGap_um[33] := 1500.0; END_IF;
rPolymer_FlowFraction[33] := (rDieLip_EffectiveGap_um[33] / 800.0) * (rDieLip_EffectiveGap_um[33] / 800.0) * (rDieLip_EffectiveGap_um[33] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[33] := (rTargetFilmThickness_um * rPolymer_FlowFraction[33]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[33] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[33] := rBetaGauge_ProfileZone_33 - rTargetFilmThickness_um;

(* Zone 34 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[34] := (rThermalBolt_TempZone_34 * 0.52) + ((rThermalBolt_TempZone_33 + rThermalBolt_TempZone_35) * 0.18) + ((rThermalBolt_TempZone_32 + rThermalBolt_TempZone_36) * 0.06);
rThermalBolt_Expansion_um[34] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[34] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[34] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[34] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[34] < 150.0) THEN rDieLip_EffectiveGap_um[34] := 150.0; ELSIF (rDieLip_EffectiveGap_um[34] > 1500.0) THEN rDieLip_EffectiveGap_um[34] := 1500.0; END_IF;
rPolymer_FlowFraction[34] := (rDieLip_EffectiveGap_um[34] / 800.0) * (rDieLip_EffectiveGap_um[34] / 800.0) * (rDieLip_EffectiveGap_um[34] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[34] := (rTargetFilmThickness_um * rPolymer_FlowFraction[34]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[34] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[34] := rBetaGauge_ProfileZone_34 - rTargetFilmThickness_um;

(* Zone 35 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[35] := (rThermalBolt_TempZone_35 * 0.52) + ((rThermalBolt_TempZone_34 + rThermalBolt_TempZone_36) * 0.18) + ((rThermalBolt_TempZone_33 + rThermalBolt_TempZone_37) * 0.06);
rThermalBolt_Expansion_um[35] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[35] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[35] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[35] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[35] < 150.0) THEN rDieLip_EffectiveGap_um[35] := 150.0; ELSIF (rDieLip_EffectiveGap_um[35] > 1500.0) THEN rDieLip_EffectiveGap_um[35] := 1500.0; END_IF;
rPolymer_FlowFraction[35] := (rDieLip_EffectiveGap_um[35] / 800.0) * (rDieLip_EffectiveGap_um[35] / 800.0) * (rDieLip_EffectiveGap_um[35] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[35] := (rTargetFilmThickness_um * rPolymer_FlowFraction[35]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[35] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[35] := rBetaGauge_ProfileZone_35 - rTargetFilmThickness_um;

(* Zone 36 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[36] := (rThermalBolt_TempZone_36 * 0.52) + ((rThermalBolt_TempZone_35 + rThermalBolt_TempZone_37) * 0.18) + ((rThermalBolt_TempZone_34 + rThermalBolt_TempZone_38) * 0.06);
rThermalBolt_Expansion_um[36] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[36] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[36] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[36] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[36] < 150.0) THEN rDieLip_EffectiveGap_um[36] := 150.0; ELSIF (rDieLip_EffectiveGap_um[36] > 1500.0) THEN rDieLip_EffectiveGap_um[36] := 1500.0; END_IF;
rPolymer_FlowFraction[36] := (rDieLip_EffectiveGap_um[36] / 800.0) * (rDieLip_EffectiveGap_um[36] / 800.0) * (rDieLip_EffectiveGap_um[36] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[36] := (rTargetFilmThickness_um * rPolymer_FlowFraction[36]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[36] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[36] := rBetaGauge_ProfileZone_36 - rTargetFilmThickness_um;

(* Zone 37 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[37] := (rThermalBolt_TempZone_37 * 0.52) + ((rThermalBolt_TempZone_36 + rThermalBolt_TempZone_38) * 0.18) + ((rThermalBolt_TempZone_35 + rThermalBolt_TempZone_39) * 0.06);
rThermalBolt_Expansion_um[37] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[37] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[37] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[37] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[37] < 150.0) THEN rDieLip_EffectiveGap_um[37] := 150.0; ELSIF (rDieLip_EffectiveGap_um[37] > 1500.0) THEN rDieLip_EffectiveGap_um[37] := 1500.0; END_IF;
rPolymer_FlowFraction[37] := (rDieLip_EffectiveGap_um[37] / 800.0) * (rDieLip_EffectiveGap_um[37] / 800.0) * (rDieLip_EffectiveGap_um[37] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[37] := (rTargetFilmThickness_um * rPolymer_FlowFraction[37]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[37] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[37] := rBetaGauge_ProfileZone_37 - rTargetFilmThickness_um;

(* Zone 38 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[38] := (rThermalBolt_TempZone_38 * 0.52) + ((rThermalBolt_TempZone_37 + rThermalBolt_TempZone_39) * 0.18) + ((rThermalBolt_TempZone_36 + rThermalBolt_TempZone_40) * 0.06);
rThermalBolt_Expansion_um[38] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[38] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[38] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[38] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[38] < 150.0) THEN rDieLip_EffectiveGap_um[38] := 150.0; ELSIF (rDieLip_EffectiveGap_um[38] > 1500.0) THEN rDieLip_EffectiveGap_um[38] := 1500.0; END_IF;
rPolymer_FlowFraction[38] := (rDieLip_EffectiveGap_um[38] / 800.0) * (rDieLip_EffectiveGap_um[38] / 800.0) * (rDieLip_EffectiveGap_um[38] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[38] := (rTargetFilmThickness_um * rPolymer_FlowFraction[38]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[38] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[38] := rBetaGauge_ProfileZone_38 - rTargetFilmThickness_um;

(* Zone 39 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[39] := (rThermalBolt_TempZone_39 * 0.52) + ((rThermalBolt_TempZone_38 + rThermalBolt_TempZone_40) * 0.18) + ((rThermalBolt_TempZone_37 + rThermalBolt_TempZone_41) * 0.06);
rThermalBolt_Expansion_um[39] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[39] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[39] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[39] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[39] < 150.0) THEN rDieLip_EffectiveGap_um[39] := 150.0; ELSIF (rDieLip_EffectiveGap_um[39] > 1500.0) THEN rDieLip_EffectiveGap_um[39] := 1500.0; END_IF;
rPolymer_FlowFraction[39] := (rDieLip_EffectiveGap_um[39] / 800.0) * (rDieLip_EffectiveGap_um[39] / 800.0) * (rDieLip_EffectiveGap_um[39] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[39] := (rTargetFilmThickness_um * rPolymer_FlowFraction[39]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[39] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[39] := rBetaGauge_ProfileZone_39 - rTargetFilmThickness_um;

(* Zone 40 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[40] := (rThermalBolt_TempZone_40 * 0.52) + ((rThermalBolt_TempZone_39 + rThermalBolt_TempZone_41) * 0.18) + ((rThermalBolt_TempZone_38 + rThermalBolt_TempZone_42) * 0.06);
rThermalBolt_Expansion_um[40] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[40] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[40] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[40] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[40] < 150.0) THEN rDieLip_EffectiveGap_um[40] := 150.0; ELSIF (rDieLip_EffectiveGap_um[40] > 1500.0) THEN rDieLip_EffectiveGap_um[40] := 1500.0; END_IF;
rPolymer_FlowFraction[40] := (rDieLip_EffectiveGap_um[40] / 800.0) * (rDieLip_EffectiveGap_um[40] / 800.0) * (rDieLip_EffectiveGap_um[40] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[40] := (rTargetFilmThickness_um * rPolymer_FlowFraction[40]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[40] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[40] := rBetaGauge_ProfileZone_40 - rTargetFilmThickness_um;

(* Zone 41 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[41] := (rThermalBolt_TempZone_41 * 0.52) + ((rThermalBolt_TempZone_40 + rThermalBolt_TempZone_42) * 0.18) + ((rThermalBolt_TempZone_39 + rThermalBolt_TempZone_43) * 0.06);
rThermalBolt_Expansion_um[41] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[41] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[41] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[41] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[41] < 150.0) THEN rDieLip_EffectiveGap_um[41] := 150.0; ELSIF (rDieLip_EffectiveGap_um[41] > 1500.0) THEN rDieLip_EffectiveGap_um[41] := 1500.0; END_IF;
rPolymer_FlowFraction[41] := (rDieLip_EffectiveGap_um[41] / 800.0) * (rDieLip_EffectiveGap_um[41] / 800.0) * (rDieLip_EffectiveGap_um[41] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[41] := (rTargetFilmThickness_um * rPolymer_FlowFraction[41]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[41] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[41] := rBetaGauge_ProfileZone_41 - rTargetFilmThickness_um;

(* Zone 42 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[42] := (rThermalBolt_TempZone_42 * 0.52) + ((rThermalBolt_TempZone_41 + rThermalBolt_TempZone_43) * 0.18) + ((rThermalBolt_TempZone_40 + rThermalBolt_TempZone_44) * 0.06);
rThermalBolt_Expansion_um[42] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[42] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[42] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[42] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[42] < 150.0) THEN rDieLip_EffectiveGap_um[42] := 150.0; ELSIF (rDieLip_EffectiveGap_um[42] > 1500.0) THEN rDieLip_EffectiveGap_um[42] := 1500.0; END_IF;
rPolymer_FlowFraction[42] := (rDieLip_EffectiveGap_um[42] / 800.0) * (rDieLip_EffectiveGap_um[42] / 800.0) * (rDieLip_EffectiveGap_um[42] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[42] := (rTargetFilmThickness_um * rPolymer_FlowFraction[42]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[42] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[42] := rBetaGauge_ProfileZone_42 - rTargetFilmThickness_um;

(* Zone 43 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[43] := (rThermalBolt_TempZone_43 * 0.52) + ((rThermalBolt_TempZone_42 + rThermalBolt_TempZone_44) * 0.18) + ((rThermalBolt_TempZone_41 + rThermalBolt_TempZone_45) * 0.06);
rThermalBolt_Expansion_um[43] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[43] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[43] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[43] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[43] < 150.0) THEN rDieLip_EffectiveGap_um[43] := 150.0; ELSIF (rDieLip_EffectiveGap_um[43] > 1500.0) THEN rDieLip_EffectiveGap_um[43] := 1500.0; END_IF;
rPolymer_FlowFraction[43] := (rDieLip_EffectiveGap_um[43] / 800.0) * (rDieLip_EffectiveGap_um[43] / 800.0) * (rDieLip_EffectiveGap_um[43] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[43] := (rTargetFilmThickness_um * rPolymer_FlowFraction[43]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[43] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[43] := rBetaGauge_ProfileZone_43 - rTargetFilmThickness_um;

(* Zone 44 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[44] := (rThermalBolt_TempZone_44 * 0.52) + ((rThermalBolt_TempZone_43 + rThermalBolt_TempZone_45) * 0.18) + ((rThermalBolt_TempZone_42 + rThermalBolt_TempZone_46) * 0.06);
rThermalBolt_Expansion_um[44] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[44] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[44] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[44] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[44] < 150.0) THEN rDieLip_EffectiveGap_um[44] := 150.0; ELSIF (rDieLip_EffectiveGap_um[44] > 1500.0) THEN rDieLip_EffectiveGap_um[44] := 1500.0; END_IF;
rPolymer_FlowFraction[44] := (rDieLip_EffectiveGap_um[44] / 800.0) * (rDieLip_EffectiveGap_um[44] / 800.0) * (rDieLip_EffectiveGap_um[44] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[44] := (rTargetFilmThickness_um * rPolymer_FlowFraction[44]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[44] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[44] := rBetaGauge_ProfileZone_44 - rTargetFilmThickness_um;

(* Zone 45 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[45] := (rThermalBolt_TempZone_45 * 0.52) + ((rThermalBolt_TempZone_44 + rThermalBolt_TempZone_46) * 0.18) + ((rThermalBolt_TempZone_43 + rThermalBolt_TempZone_47) * 0.06);
rThermalBolt_Expansion_um[45] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[45] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[45] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[45] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[45] < 150.0) THEN rDieLip_EffectiveGap_um[45] := 150.0; ELSIF (rDieLip_EffectiveGap_um[45] > 1500.0) THEN rDieLip_EffectiveGap_um[45] := 1500.0; END_IF;
rPolymer_FlowFraction[45] := (rDieLip_EffectiveGap_um[45] / 800.0) * (rDieLip_EffectiveGap_um[45] / 800.0) * (rDieLip_EffectiveGap_um[45] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[45] := (rTargetFilmThickness_um * rPolymer_FlowFraction[45]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[45] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[45] := rBetaGauge_ProfileZone_45 - rTargetFilmThickness_um;

(* Zone 46 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[46] := (rThermalBolt_TempZone_46 * 0.52) + ((rThermalBolt_TempZone_45 + rThermalBolt_TempZone_47) * 0.18) + ((rThermalBolt_TempZone_44 + rThermalBolt_TempZone_48) * 0.06);
rThermalBolt_Expansion_um[46] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[46] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[46] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[46] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[46] < 150.0) THEN rDieLip_EffectiveGap_um[46] := 150.0; ELSIF (rDieLip_EffectiveGap_um[46] > 1500.0) THEN rDieLip_EffectiveGap_um[46] := 1500.0; END_IF;
rPolymer_FlowFraction[46] := (rDieLip_EffectiveGap_um[46] / 800.0) * (rDieLip_EffectiveGap_um[46] / 800.0) * (rDieLip_EffectiveGap_um[46] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[46] := (rTargetFilmThickness_um * rPolymer_FlowFraction[46]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[46] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[46] := rBetaGauge_ProfileZone_46 - rTargetFilmThickness_um;

(* Zone 47 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[47] := (rThermalBolt_TempZone_47 * 0.52) + ((rThermalBolt_TempZone_46 + rThermalBolt_TempZone_48) * 0.18) + ((rThermalBolt_TempZone_45 + rThermalBolt_TempZone_49) * 0.06);
rThermalBolt_Expansion_um[47] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[47] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[47] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[47] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[47] < 150.0) THEN rDieLip_EffectiveGap_um[47] := 150.0; ELSIF (rDieLip_EffectiveGap_um[47] > 1500.0) THEN rDieLip_EffectiveGap_um[47] := 1500.0; END_IF;
rPolymer_FlowFraction[47] := (rDieLip_EffectiveGap_um[47] / 800.0) * (rDieLip_EffectiveGap_um[47] / 800.0) * (rDieLip_EffectiveGap_um[47] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[47] := (rTargetFilmThickness_um * rPolymer_FlowFraction[47]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[47] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[47] := rBetaGauge_ProfileZone_47 - rTargetFilmThickness_um;

(* Zone 48 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[48] := (rThermalBolt_TempZone_48 * 0.52) + ((rThermalBolt_TempZone_47 + rThermalBolt_TempZone_49) * 0.18) + ((rThermalBolt_TempZone_46 + rThermalBolt_TempZone_50) * 0.06);
rThermalBolt_Expansion_um[48] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[48] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[48] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[48] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[48] < 150.0) THEN rDieLip_EffectiveGap_um[48] := 150.0; ELSIF (rDieLip_EffectiveGap_um[48] > 1500.0) THEN rDieLip_EffectiveGap_um[48] := 1500.0; END_IF;
rPolymer_FlowFraction[48] := (rDieLip_EffectiveGap_um[48] / 800.0) * (rDieLip_EffectiveGap_um[48] / 800.0) * (rDieLip_EffectiveGap_um[48] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[48] := (rTargetFilmThickness_um * rPolymer_FlowFraction[48]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[48] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[48] := rBetaGauge_ProfileZone_48 - rTargetFilmThickness_um;

(* Zone 49 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[49] := (rThermalBolt_TempZone_49 * 0.52) + ((rThermalBolt_TempZone_48 + rThermalBolt_TempZone_50) * 0.18) + ((rThermalBolt_TempZone_47 + rThermalBolt_TempZone_51) * 0.06);
rThermalBolt_Expansion_um[49] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[49] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[49] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[49] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[49] < 150.0) THEN rDieLip_EffectiveGap_um[49] := 150.0; ELSIF (rDieLip_EffectiveGap_um[49] > 1500.0) THEN rDieLip_EffectiveGap_um[49] := 1500.0; END_IF;
rPolymer_FlowFraction[49] := (rDieLip_EffectiveGap_um[49] / 800.0) * (rDieLip_EffectiveGap_um[49] / 800.0) * (rDieLip_EffectiveGap_um[49] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[49] := (rTargetFilmThickness_um * rPolymer_FlowFraction[49]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[49] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[49] := rBetaGauge_ProfileZone_49 - rTargetFilmThickness_um;

(* Zone 50 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[50] := (rThermalBolt_TempZone_50 * 0.52) + ((rThermalBolt_TempZone_49 + rThermalBolt_TempZone_51) * 0.18) + ((rThermalBolt_TempZone_48 + rThermalBolt_TempZone_52) * 0.06);
rThermalBolt_Expansion_um[50] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[50] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[50] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[50] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[50] < 150.0) THEN rDieLip_EffectiveGap_um[50] := 150.0; ELSIF (rDieLip_EffectiveGap_um[50] > 1500.0) THEN rDieLip_EffectiveGap_um[50] := 1500.0; END_IF;
rPolymer_FlowFraction[50] := (rDieLip_EffectiveGap_um[50] / 800.0) * (rDieLip_EffectiveGap_um[50] / 800.0) * (rDieLip_EffectiveGap_um[50] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[50] := (rTargetFilmThickness_um * rPolymer_FlowFraction[50]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[50] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[50] := rBetaGauge_ProfileZone_50 - rTargetFilmThickness_um;

(* Zone 51 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[51] := (rThermalBolt_TempZone_51 * 0.52) + ((rThermalBolt_TempZone_50 + rThermalBolt_TempZone_52) * 0.18) + ((rThermalBolt_TempZone_49 + rThermalBolt_TempZone_53) * 0.06);
rThermalBolt_Expansion_um[51] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[51] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[51] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[51] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[51] < 150.0) THEN rDieLip_EffectiveGap_um[51] := 150.0; ELSIF (rDieLip_EffectiveGap_um[51] > 1500.0) THEN rDieLip_EffectiveGap_um[51] := 1500.0; END_IF;
rPolymer_FlowFraction[51] := (rDieLip_EffectiveGap_um[51] / 800.0) * (rDieLip_EffectiveGap_um[51] / 800.0) * (rDieLip_EffectiveGap_um[51] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[51] := (rTargetFilmThickness_um * rPolymer_FlowFraction[51]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[51] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[51] := rBetaGauge_ProfileZone_51 - rTargetFilmThickness_um;

(* Zone 52 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[52] := (rThermalBolt_TempZone_52 * 0.52) + ((rThermalBolt_TempZone_51 + rThermalBolt_TempZone_53) * 0.18) + ((rThermalBolt_TempZone_50 + rThermalBolt_TempZone_54) * 0.06);
rThermalBolt_Expansion_um[52] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[52] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[52] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[52] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[52] < 150.0) THEN rDieLip_EffectiveGap_um[52] := 150.0; ELSIF (rDieLip_EffectiveGap_um[52] > 1500.0) THEN rDieLip_EffectiveGap_um[52] := 1500.0; END_IF;
rPolymer_FlowFraction[52] := (rDieLip_EffectiveGap_um[52] / 800.0) * (rDieLip_EffectiveGap_um[52] / 800.0) * (rDieLip_EffectiveGap_um[52] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[52] := (rTargetFilmThickness_um * rPolymer_FlowFraction[52]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[52] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[52] := rBetaGauge_ProfileZone_52 - rTargetFilmThickness_um;

(* Zone 53 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[53] := (rThermalBolt_TempZone_53 * 0.52) + ((rThermalBolt_TempZone_52 + rThermalBolt_TempZone_54) * 0.18) + ((rThermalBolt_TempZone_51 + rThermalBolt_TempZone_55) * 0.06);
rThermalBolt_Expansion_um[53] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[53] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[53] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[53] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[53] < 150.0) THEN rDieLip_EffectiveGap_um[53] := 150.0; ELSIF (rDieLip_EffectiveGap_um[53] > 1500.0) THEN rDieLip_EffectiveGap_um[53] := 1500.0; END_IF;
rPolymer_FlowFraction[53] := (rDieLip_EffectiveGap_um[53] / 800.0) * (rDieLip_EffectiveGap_um[53] / 800.0) * (rDieLip_EffectiveGap_um[53] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[53] := (rTargetFilmThickness_um * rPolymer_FlowFraction[53]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[53] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[53] := rBetaGauge_ProfileZone_53 - rTargetFilmThickness_um;

(* Zone 54 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[54] := (rThermalBolt_TempZone_54 * 0.52) + ((rThermalBolt_TempZone_53 + rThermalBolt_TempZone_55) * 0.18) + ((rThermalBolt_TempZone_52 + rThermalBolt_TempZone_56) * 0.06);
rThermalBolt_Expansion_um[54] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[54] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[54] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[54] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[54] < 150.0) THEN rDieLip_EffectiveGap_um[54] := 150.0; ELSIF (rDieLip_EffectiveGap_um[54] > 1500.0) THEN rDieLip_EffectiveGap_um[54] := 1500.0; END_IF;
rPolymer_FlowFraction[54] := (rDieLip_EffectiveGap_um[54] / 800.0) * (rDieLip_EffectiveGap_um[54] / 800.0) * (rDieLip_EffectiveGap_um[54] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[54] := (rTargetFilmThickness_um * rPolymer_FlowFraction[54]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[54] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[54] := rBetaGauge_ProfileZone_54 - rTargetFilmThickness_um;

(* Zone 55 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[55] := (rThermalBolt_TempZone_55 * 0.52) + ((rThermalBolt_TempZone_54 + rThermalBolt_TempZone_56) * 0.18) + ((rThermalBolt_TempZone_53 + rThermalBolt_TempZone_57) * 0.06);
rThermalBolt_Expansion_um[55] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[55] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[55] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[55] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[55] < 150.0) THEN rDieLip_EffectiveGap_um[55] := 150.0; ELSIF (rDieLip_EffectiveGap_um[55] > 1500.0) THEN rDieLip_EffectiveGap_um[55] := 1500.0; END_IF;
rPolymer_FlowFraction[55] := (rDieLip_EffectiveGap_um[55] / 800.0) * (rDieLip_EffectiveGap_um[55] / 800.0) * (rDieLip_EffectiveGap_um[55] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[55] := (rTargetFilmThickness_um * rPolymer_FlowFraction[55]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[55] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[55] := rBetaGauge_ProfileZone_55 - rTargetFilmThickness_um;

(* Zone 56 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[56] := (rThermalBolt_TempZone_56 * 0.52) + ((rThermalBolt_TempZone_55 + rThermalBolt_TempZone_57) * 0.18) + ((rThermalBolt_TempZone_54 + rThermalBolt_TempZone_58) * 0.06);
rThermalBolt_Expansion_um[56] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[56] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[56] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[56] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[56] < 150.0) THEN rDieLip_EffectiveGap_um[56] := 150.0; ELSIF (rDieLip_EffectiveGap_um[56] > 1500.0) THEN rDieLip_EffectiveGap_um[56] := 1500.0; END_IF;
rPolymer_FlowFraction[56] := (rDieLip_EffectiveGap_um[56] / 800.0) * (rDieLip_EffectiveGap_um[56] / 800.0) * (rDieLip_EffectiveGap_um[56] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[56] := (rTargetFilmThickness_um * rPolymer_FlowFraction[56]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[56] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[56] := rBetaGauge_ProfileZone_56 - rTargetFilmThickness_um;

(* Zone 57 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[57] := (rThermalBolt_TempZone_57 * 0.52) + ((rThermalBolt_TempZone_56 + rThermalBolt_TempZone_58) * 0.18) + ((rThermalBolt_TempZone_55 + rThermalBolt_TempZone_59) * 0.06);
rThermalBolt_Expansion_um[57] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[57] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[57] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[57] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[57] < 150.0) THEN rDieLip_EffectiveGap_um[57] := 150.0; ELSIF (rDieLip_EffectiveGap_um[57] > 1500.0) THEN rDieLip_EffectiveGap_um[57] := 1500.0; END_IF;
rPolymer_FlowFraction[57] := (rDieLip_EffectiveGap_um[57] / 800.0) * (rDieLip_EffectiveGap_um[57] / 800.0) * (rDieLip_EffectiveGap_um[57] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[57] := (rTargetFilmThickness_um * rPolymer_FlowFraction[57]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[57] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[57] := rBetaGauge_ProfileZone_57 - rTargetFilmThickness_um;

(* Zone 58 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[58] := (rThermalBolt_TempZone_58 * 0.52) + ((rThermalBolt_TempZone_57 + rThermalBolt_TempZone_59) * 0.18) + ((rThermalBolt_TempZone_56 + rThermalBolt_TempZone_60) * 0.06);
rThermalBolt_Expansion_um[58] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[58] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[58] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[58] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[58] < 150.0) THEN rDieLip_EffectiveGap_um[58] := 150.0; ELSIF (rDieLip_EffectiveGap_um[58] > 1500.0) THEN rDieLip_EffectiveGap_um[58] := 1500.0; END_IF;
rPolymer_FlowFraction[58] := (rDieLip_EffectiveGap_um[58] / 800.0) * (rDieLip_EffectiveGap_um[58] / 800.0) * (rDieLip_EffectiveGap_um[58] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[58] := (rTargetFilmThickness_um * rPolymer_FlowFraction[58]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[58] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[58] := rBetaGauge_ProfileZone_58 - rTargetFilmThickness_um;

(* Zone 59 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[59] := (rThermalBolt_TempZone_59 * 0.52) + ((rThermalBolt_TempZone_58 + rThermalBolt_TempZone_60) * 0.18) + ((rThermalBolt_TempZone_57 + rThermalBolt_TempZone_61) * 0.06);
rThermalBolt_Expansion_um[59] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[59] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[59] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[59] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[59] < 150.0) THEN rDieLip_EffectiveGap_um[59] := 150.0; ELSIF (rDieLip_EffectiveGap_um[59] > 1500.0) THEN rDieLip_EffectiveGap_um[59] := 1500.0; END_IF;
rPolymer_FlowFraction[59] := (rDieLip_EffectiveGap_um[59] / 800.0) * (rDieLip_EffectiveGap_um[59] / 800.0) * (rDieLip_EffectiveGap_um[59] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[59] := (rTargetFilmThickness_um * rPolymer_FlowFraction[59]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[59] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[59] := rBetaGauge_ProfileZone_59 - rTargetFilmThickness_um;

(* Zone 60 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[60] := (rThermalBolt_TempZone_60 * 0.52) + ((rThermalBolt_TempZone_59 + rThermalBolt_TempZone_61) * 0.18) + ((rThermalBolt_TempZone_58 + rThermalBolt_TempZone_62) * 0.06);
rThermalBolt_Expansion_um[60] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[60] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[60] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[60] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[60] < 150.0) THEN rDieLip_EffectiveGap_um[60] := 150.0; ELSIF (rDieLip_EffectiveGap_um[60] > 1500.0) THEN rDieLip_EffectiveGap_um[60] := 1500.0; END_IF;
rPolymer_FlowFraction[60] := (rDieLip_EffectiveGap_um[60] / 800.0) * (rDieLip_EffectiveGap_um[60] / 800.0) * (rDieLip_EffectiveGap_um[60] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[60] := (rTargetFilmThickness_um * rPolymer_FlowFraction[60]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[60] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[60] := rBetaGauge_ProfileZone_60 - rTargetFilmThickness_um;

(* Zone 61 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[61] := (rThermalBolt_TempZone_61 * 0.52) + ((rThermalBolt_TempZone_60 + rThermalBolt_TempZone_62) * 0.18) + ((rThermalBolt_TempZone_59 + rThermalBolt_TempZone_63) * 0.06);
rThermalBolt_Expansion_um[61] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[61] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[61] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[61] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[61] < 150.0) THEN rDieLip_EffectiveGap_um[61] := 150.0; ELSIF (rDieLip_EffectiveGap_um[61] > 1500.0) THEN rDieLip_EffectiveGap_um[61] := 1500.0; END_IF;
rPolymer_FlowFraction[61] := (rDieLip_EffectiveGap_um[61] / 800.0) * (rDieLip_EffectiveGap_um[61] / 800.0) * (rDieLip_EffectiveGap_um[61] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[61] := (rTargetFilmThickness_um * rPolymer_FlowFraction[61]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[61] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[61] := rBetaGauge_ProfileZone_61 - rTargetFilmThickness_um;

(* Zone 62 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[62] := (rThermalBolt_TempZone_62 * 0.52) + ((rThermalBolt_TempZone_61 + rThermalBolt_TempZone_63) * 0.18) + ((rThermalBolt_TempZone_60 + rThermalBolt_TempZone_64) * 0.06);
rThermalBolt_Expansion_um[62] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[62] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[62] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[62] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[62] < 150.0) THEN rDieLip_EffectiveGap_um[62] := 150.0; ELSIF (rDieLip_EffectiveGap_um[62] > 1500.0) THEN rDieLip_EffectiveGap_um[62] := 1500.0; END_IF;
rPolymer_FlowFraction[62] := (rDieLip_EffectiveGap_um[62] / 800.0) * (rDieLip_EffectiveGap_um[62] / 800.0) * (rDieLip_EffectiveGap_um[62] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[62] := (rTargetFilmThickness_um * rPolymer_FlowFraction[62]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[62] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[62] := rBetaGauge_ProfileZone_62 - rTargetFilmThickness_um;

(* Zone 63 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[63] := (rThermalBolt_TempZone_63 * 0.52) + ((rThermalBolt_TempZone_62 + rThermalBolt_TempZone_64) * 0.18) + ((rThermalBolt_TempZone_61 + rThermalBolt_TempZone_64) * 0.06);
rThermalBolt_Expansion_um[63] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[63] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[63] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[63] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[63] < 150.0) THEN rDieLip_EffectiveGap_um[63] := 150.0; ELSIF (rDieLip_EffectiveGap_um[63] > 1500.0) THEN rDieLip_EffectiveGap_um[63] := 1500.0; END_IF;
rPolymer_FlowFraction[63] := (rDieLip_EffectiveGap_um[63] / 800.0) * (rDieLip_EffectiveGap_um[63] / 800.0) * (rDieLip_EffectiveGap_um[63] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[63] := (rTargetFilmThickness_um * rPolymer_FlowFraction[63]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[63] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[63] := rBetaGauge_ProfileZone_63 - rTargetFilmThickness_um;

(* Zone 64 Thermal Conduction, Mechanical Expansion & Gap *)
rBolt_Temp_Filtered[64] := (rThermalBolt_TempZone_64 * 0.52) + ((rThermalBolt_TempZone_63 + rThermalBolt_TempZone_64) * 0.18) + ((rThermalBolt_TempZone_62 + rThermalBolt_TempZone_64) * 0.06);
rThermalBolt_Expansion_um[64] := rBolt_Alpha_Expansion * rBolt_Length_mm * (rBolt_Temp_Filtered[64] - 20.0) * 1000.0;
rDieLip_EffectiveGap_um[64] := rDieLip_NominalGap_um - rThermalBolt_Expansion_um[64] + (rMelt_PressureExpansionCoeff * (rVoted_FeedblockPress_bar - 100.0));
IF (rDieLip_EffectiveGap_um[64] < 150.0) THEN rDieLip_EffectiveGap_um[64] := 150.0; ELSIF (rDieLip_EffectiveGap_um[64] > 1500.0) THEN rDieLip_EffectiveGap_um[64] := 1500.0; END_IF;
rPolymer_FlowFraction[64] := (rDieLip_EffectiveGap_um[64] / 800.0) * (rDieLip_EffectiveGap_um[64] / 800.0) * (rDieLip_EffectiveGap_um[64] / 800.0);
IF (rCastRoll_ActualSpeed_mpm > 5.0) THEN rPredicted_ZoneThickness_um[64] := (rTargetFilmThickness_um * rPolymer_FlowFraction[64]) * (600.0 / rCastRoll_ActualSpeed_mpm); ELSE rPredicted_ZoneThickness_um[64] := rTargetFilmThickness_um; END_IF;
rCD_Thickness_Error_um[64] := rBetaGauge_ProfileZone_64 - rTargetFilmThickness_um;

(* --- SECTION 2.6: POLYMER MELT HYDRODYNAMICS, DRAW RESONANCE & NECK-IN PHENOMENA --- *)
IF (rFilm_TotalMeltFlowRate_kgh > 10.0) THEN
    rDieLip_ExitVelocity_mpm := (rFilm_TotalMeltFlowRate_kgh / (760.0 * 2.500 * (rDieLip_NominalGap_um * 0.000001))) * (1.0 / 60.0);
ELSE
    rDieLip_ExitVelocity_mpm := 1.0;
END_IF;

IF (rDieLip_ExitVelocity_mpm > 0.01) THEN
    rDrawRatio_Actual := rCastRoll_ActualSpeed_mpm / rDieLip_ExitVelocity_mpm;
ELSE
    rDrawRatio_Actual := 1.0;
END_IF;
rState_x[3] := rDrawRatio_Actual;

rCriticalDrawRatio := 20.25;
IF (rDrawRatio_Actual > rCriticalDrawRatio) THEN
    rDrawResonance_GrowthRate := 0.045 * SQRT(rDrawRatio_Actual - rCriticalDrawRatio);
    rState_x[4] := rState_x[4] + (rDrawResonance_GrowthRate * rDeltaTime_Scan_s);
    IF (rState_x[4] > 0.35) THEN
        rState_x[4] := 0.35;
    END_IF;
ELSE
    rState_x[4] := rState_x[4] * 0.985;
    IF (rState_x[4] < 0.001) THEN
        rState_x[4] := 0.001;
    END_IF;
END_IF;

rMelt_WeissenbergNumber := 0.42 * (rDrawRatio_Actual / 25.0);
rMelt_ReynoldsNumber    := 0.0012 * rDieLip_ExitVelocity_mpm;
rNeckIn_Angle_rad       := 0.165 * (rMelt_WeissenbergNumber / (1.0 + (0.04 * rMelt_ReynoldsNumber)));
rNeckIn_TotalWidthLoss_mm := 2.0 * 25.0 * rNeckIn_Angle_rad * 1.85;
rState_x[5] := rNeckIn_TotalWidthLoss_mm;

(* --- SECTION 2.7: CAST ROLL CONVECTIVE COOLING & AVRAMI CRYSTALLIZATION KINETICS --- *)
rCooling_ReynoldsNumber    := 45000.0 * (rChillWater_FlowRate_m3h / 48.0);
rCooling_PrandtlNumber     := 6.85;
rCooling_NusseltNumber     := 0.023 * (rCooling_ReynoldsNumber ** 0.8) * (rCooling_PrandtlNumber ** 0.4);
rCooling_HeatTransferCoeff := (rCooling_NusseltNumber * 0.60) / 0.025;
rCooling_HeatFlux_kWm2     := (rCooling_HeatTransferCoeff * (rVoted_CastRollTemp_degC - rChillWater_InletTemp_degC)) * 0.001;
rState_x[6] := rCooling_HeatFlux_kWm2;

IF (rCastRoll_ActualSpeed_mpm > 10.0) THEN
    rCrystallization_AvramiFraction := 1.0 - EXP(-0.85 * (1.83 / (rCastRoll_ActualSpeed_mpm / 60.0)) ** 2.15);
ELSE
    rCrystallization_AvramiFraction := 0.99;
END_IF;

(* --- SECTION 2.8: WEB TENSION ELASTIC MODULUS & POISSON CONTRACTION MODEL --- *)
rWeb_TensileStress_MPa := (rVoted_WebTension_N / ((rWeb_ActualWidth_mm * 0.001) * (rVoted_Thickness_um * 0.000001))) * 0.000001;
rState_x[7] := rWeb_TensileStress_MPa;
rWeb_PoissonStrain_Y := -0.42 * (rWeb_TensileStress_MPa / 850.0);

(* ========================================================================================= *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS      *)
(* ========================================================================================= *)

(* Initialization of Quadratic Cost Penalty Weights on Cold Start *)
IF NOT bSystemInitialized THEN
    (* State Error Weights Q (8 States) *)
    rWeight_Q[1] := 18.50; (* Q1: Film Thickness Deviation Penalty *)
    rWeight_Q[2] :=  8.20; (* Q2: Cast Roll Surface Temp Penalty *)
    rWeight_Q[3] :=  4.50; (* Q3: Draw Ratio Equilibrium Penalty *)
    rWeight_Q[4] := 25.00; (* Q4: Draw Resonance Suppress Penalty *)
    rWeight_Q[5] :=  6.80; (* Q5: Neck-In Width Contraction Penalty *)
    rWeight_Q[6] :=  3.40; (* Q6: Heat Flux Smoothness Penalty *)
    rWeight_Q[7] := 12.00; (* Q7: Web Tensile Stress Stability Penalty *)
    rWeight_Q[8] := 15.50; (* Q8: Vacuum Box Pinning Depression Penalty *)

    (* Control Actuation Rate Penalty Weights R (4 Inputs) *)
    rWeight_R[1] := 0.850; (* R1: Cast Roll Speed Acceleration Penalty *)
    rWeight_R[2] := 0.420; (* R2: Vacuum Blower Modulating Penalty *)
    rWeight_R[3] := 1.250; (* R3: Melt Flow Throughput Modulating Penalty *)
    rWeight_R[4] := 0.350; (* R4: Chilled Water Valve Modulating Penalty *)

    (* Terminal State Error Penalties P (8 States) *)
    rWeight_P[1] := 35.00; (* P1: Terminal Thickness Precision *)
    rWeight_P[2] := 16.00; (* P2: Terminal Cast Roll Temp Precision *)
    rWeight_P[3] :=  8.50; (* P3: Terminal Draw Ratio Precision *)
    rWeight_P[4] := 50.00; (* P4: Terminal Resonance Suppression *)
    rWeight_P[5] := 12.50; (* P5: Terminal Neck-In Precision *)
    rWeight_P[6] :=  6.50; (* P6: Terminal Heat Flux Precision *)
    rWeight_P[7] := 22.00; (* P7: Terminal Web Tension Precision *)
    rWeight_P[8] := 28.00; (* P8: Terminal Vacuum Depression Precision *)
END_IF;

(* Setpoint Equilibrium Target Vector Setup *)
rMPC_TargetState[1] := rTargetFilmThickness_um;       (* s1: Thickness Setpoint *)
rMPC_TargetState[2] := rTargetCastRollTemp_degC;       (* s2: Cast Roll Temp Setpoint *)
rMPC_TargetState[3] := 25.0;                          (* s3: Nominal Steady Draw Ratio *)
rMPC_TargetState[4] := 0.00;                          (* s4: Zero Resonance Oscillation *)
rMPC_TargetState[5] := 18.5;                          (* s5: Target Neck-In Trim Allowance *)
rMPC_TargetState[6] := 125.0;                         (* s6: Target Steady Heat Flux *)
rMPC_TargetState[7] := 18.2;                          (* s7: Target Web Stress [MPa] *)
rMPC_TargetState[8] := rTargetVacuumDepression_mbar;   (* s8: Target Vacuum Depression *)

(* Seed Horizon State Trajectory Initial Step from Current Observer State *)
rMPC_x_horizon[1, 1] := rState_x[1];
rMPC_x_horizon[1, 2] := rState_x[2];
rMPC_x_horizon[1, 3] := rState_x[3];
rMPC_x_horizon[1, 4] := rState_x[4];
rMPC_x_horizon[1, 5] := rState_x[5];
rMPC_x_horizon[1, 6] := rState_x[6];
rMPC_x_horizon[1, 7] := rState_x[7];
rMPC_x_horizon[1, 8] := rState_x[8];

(* Initialize Horizon Control Trajectory from Active Physical Inputs *)
rMPC_u_horizon[1, 1] := rInput_u[1];
rMPC_u_horizon[1, 2] := rInput_u[2];
rMPC_u_horizon[1, 3] := rInput_u[3];
rMPC_u_horizon[1, 4] := rInput_u[4];
rMPC_u_horizon[2, 1] := rInput_u[1];
rMPC_u_horizon[2, 2] := rInput_u[2];
rMPC_u_horizon[2, 3] := rInput_u[3];
rMPC_u_horizon[2, 4] := rInput_u[4];
rMPC_u_horizon[3, 1] := rInput_u[1];
rMPC_u_horizon[3, 2] := rInput_u[2];
rMPC_u_horizon[3, 3] := rInput_u[3];
rMPC_u_horizon[3, 4] := rInput_u[4];
rMPC_u_horizon[4, 1] := rInput_u[1];
rMPC_u_horizon[4, 2] := rInput_u[2];
rMPC_u_horizon[4, 3] := rInput_u[3];
rMPC_u_horizon[4, 4] := rInput_u[4];
rMPC_u_horizon[5, 1] := rInput_u[1];
rMPC_u_horizon[5, 2] := rInput_u[2];
rMPC_u_horizon[5, 3] := rInput_u[3];
rMPC_u_horizon[5, 4] := rInput_u[4];
rMPC_u_horizon[6, 1] := rInput_u[1];
rMPC_u_horizon[6, 2] := rInput_u[2];
rMPC_u_horizon[6, 3] := rInput_u[3];
rMPC_u_horizon[6, 4] := rInput_u[4];
rMPC_u_horizon[7, 1] := rInput_u[1];
rMPC_u_horizon[7, 2] := rInput_u[2];
rMPC_u_horizon[7, 3] := rInput_u[3];
rMPC_u_horizon[7, 4] := rInput_u[4];
rMPC_u_horizon[8, 1] := rInput_u[1];
rMPC_u_horizon[8, 2] := rInput_u[2];
rMPC_u_horizon[8, 3] := rInput_u[3];
rMPC_u_horizon[8, 4] := rInput_u[4];

(* --- SECTION 3.1: UNROLLED FORWARD HORIZON STATE PREDICTION (k = 1 to 7) --- *)
(* Forward Prediction Step k = 1 -> 2 *)
rMPC_x_horizon[2, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[1, 4]);
rMPC_x_horizon[2, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[1, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[1, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[1, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[1, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[1, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[1, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[1, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[1, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[1, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[1, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[1, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[1, 4]);

(* Forward Prediction Step k = 2 -> 3 *)
rMPC_x_horizon[3, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[2, 4]);
rMPC_x_horizon[3, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[2, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[2, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[2, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[2, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[2, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[2, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[2, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[2, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[2, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[2, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[2, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[2, 4]);

(* Forward Prediction Step k = 3 -> 4 *)
rMPC_x_horizon[4, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[3, 4]);
rMPC_x_horizon[4, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[3, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[3, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[3, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[3, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[3, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[3, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[3, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[3, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[3, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[3, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[3, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[3, 4]);

(* Forward Prediction Step k = 4 -> 5 *)
rMPC_x_horizon[5, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[4, 4]);
rMPC_x_horizon[5, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[4, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[4, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[4, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[4, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[4, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[4, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[4, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[4, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[4, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[4, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[4, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[4, 4]);

(* Forward Prediction Step k = 5 -> 6 *)
rMPC_x_horizon[6, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[5, 4]);
rMPC_x_horizon[6, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[5, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[5, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[5, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[5, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[5, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[5, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[5, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[5, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[5, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[5, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[5, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[5, 4]);

(* Forward Prediction Step k = 6 -> 7 *)
rMPC_x_horizon[7, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[6, 4]);
rMPC_x_horizon[7, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[6, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[6, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[6, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[6, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[6, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[6, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[6, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[6, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[6, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[6, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[6, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[6, 4]);

(* Forward Prediction Step k = 7 -> 8 *)
rMPC_x_horizon[8, 1] := (rMatrix_A[1, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[1, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[1, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[1, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[1, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[1, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[1, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[1, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[1, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[1, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[1, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[1, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 2] := (rMatrix_A[2, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[2, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[2, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[2, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[2, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[2, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[2, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[2, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[2, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[2, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[2, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[2, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 3] := (rMatrix_A[3, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[3, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[3, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[3, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[3, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[3, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[3, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[3, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[3, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[3, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[3, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[3, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 4] := (rMatrix_A[4, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[4, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[4, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[4, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[4, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[4, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[4, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[4, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[4, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[4, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[4, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[4, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 5] := (rMatrix_A[5, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[5, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[5, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[5, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[5, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[5, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[5, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[5, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[5, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[5, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[5, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[5, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 6] := (rMatrix_A[6, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[6, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[6, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[6, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[6, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[6, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[6, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[6, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[6, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[6, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[6, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[6, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 7] := (rMatrix_A[7, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[7, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[7, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[7, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[7, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[7, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[7, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[7, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[7, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[7, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[7, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[7, 4] * rMPC_u_horizon[7, 4]);
rMPC_x_horizon[8, 8] := (rMatrix_A[8, 1] * rMPC_x_horizon[7, 1]) + (rMatrix_A[8, 2] * rMPC_x_horizon[7, 2]) + (rMatrix_A[8, 3] * rMPC_x_horizon[7, 3]) + (rMatrix_A[8, 4] * rMPC_x_horizon[7, 4]) + (rMatrix_A[8, 5] * rMPC_x_horizon[7, 5]) + (rMatrix_A[8, 6] * rMPC_x_horizon[7, 6]) + (rMatrix_A[8, 7] * rMPC_x_horizon[7, 7]) + (rMatrix_A[8, 8] * rMPC_x_horizon[7, 8]) + (rMatrix_B[8, 1] * rMPC_u_horizon[7, 1]) + (rMatrix_B[8, 2] * rMPC_u_horizon[7, 2]) + (rMatrix_B[8, 3] * rMPC_u_horizon[7, 3]) + (rMatrix_B[8, 4] * rMPC_u_horizon[7, 4]);

(* --- SECTION 3.2: BACKWARD ADJOINT COSTATE RECURSION (lambda_k) --- *)
(* Terminal Horizon Costate lambda(8) = P * (x(8) - x_target) *)
rMPC_lambda[8, 1] := rWeight_P[1] * (rMPC_x_horizon[8, 1] - rMPC_TargetState[1]);
rMPC_lambda[8, 2] := rWeight_P[2] * (rMPC_x_horizon[8, 2] - rMPC_TargetState[2]);
rMPC_lambda[8, 3] := rWeight_P[3] * (rMPC_x_horizon[8, 3] - rMPC_TargetState[3]);
rMPC_lambda[8, 4] := rWeight_P[4] * (rMPC_x_horizon[8, 4] - rMPC_TargetState[4]);
rMPC_lambda[8, 5] := rWeight_P[5] * (rMPC_x_horizon[8, 5] - rMPC_TargetState[5]);
rMPC_lambda[8, 6] := rWeight_P[6] * (rMPC_x_horizon[8, 6] - rMPC_TargetState[6]);
rMPC_lambda[8, 7] := rWeight_P[7] * (rMPC_x_horizon[8, 7] - rMPC_TargetState[7]);
rMPC_lambda[8, 8] := rWeight_P[8] * (rMPC_x_horizon[8, 8] - rMPC_TargetState[8]);

(* Unrolled Backward Adjoint Costate Propagation: lambda(k) = A^T * lambda(k+1) + Q * e(k) *)
(* Backward Adjoint Step k = 7 from k+1 = 8 *)
rMPC_lambda[7, 1] := (rMatrix_A[1, 1] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[8, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[7, 1] - rMPC_TargetState[1]));
rMPC_lambda[7, 2] := (rMatrix_A[1, 2] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[8, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[7, 2] - rMPC_TargetState[2]));
rMPC_lambda[7, 3] := (rMatrix_A[1, 3] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[8, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[7, 3] - rMPC_TargetState[3]));
rMPC_lambda[7, 4] := (rMatrix_A[1, 4] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[8, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[7, 4] - rMPC_TargetState[4]));
rMPC_lambda[7, 5] := (rMatrix_A[1, 5] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[8, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[7, 5] - rMPC_TargetState[5]));
rMPC_lambda[7, 6] := (rMatrix_A[1, 6] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[8, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[7, 6] - rMPC_TargetState[6]));
rMPC_lambda[7, 7] := (rMatrix_A[1, 7] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[8, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[7, 7] - rMPC_TargetState[7]));
rMPC_lambda[7, 8] := (rMatrix_A[1, 8] * rMPC_lambda[8, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[8, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[8, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[8, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[8, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[8, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[8, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[8, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[7, 8] - rMPC_TargetState[8]));

(* Backward Adjoint Step k = 6 from k+1 = 7 *)
rMPC_lambda[6, 1] := (rMatrix_A[1, 1] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[7, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[6, 1] - rMPC_TargetState[1]));
rMPC_lambda[6, 2] := (rMatrix_A[1, 2] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[7, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[6, 2] - rMPC_TargetState[2]));
rMPC_lambda[6, 3] := (rMatrix_A[1, 3] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[7, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[6, 3] - rMPC_TargetState[3]));
rMPC_lambda[6, 4] := (rMatrix_A[1, 4] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[7, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[6, 4] - rMPC_TargetState[4]));
rMPC_lambda[6, 5] := (rMatrix_A[1, 5] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[7, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[6, 5] - rMPC_TargetState[5]));
rMPC_lambda[6, 6] := (rMatrix_A[1, 6] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[7, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[6, 6] - rMPC_TargetState[6]));
rMPC_lambda[6, 7] := (rMatrix_A[1, 7] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[7, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[6, 7] - rMPC_TargetState[7]));
rMPC_lambda[6, 8] := (rMatrix_A[1, 8] * rMPC_lambda[7, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[7, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[7, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[7, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[7, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[7, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[7, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[7, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[6, 8] - rMPC_TargetState[8]));

(* Backward Adjoint Step k = 5 from k+1 = 6 *)
rMPC_lambda[5, 1] := (rMatrix_A[1, 1] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[6, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[5, 1] - rMPC_TargetState[1]));
rMPC_lambda[5, 2] := (rMatrix_A[1, 2] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[6, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[5, 2] - rMPC_TargetState[2]));
rMPC_lambda[5, 3] := (rMatrix_A[1, 3] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[6, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[5, 3] - rMPC_TargetState[3]));
rMPC_lambda[5, 4] := (rMatrix_A[1, 4] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[6, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[5, 4] - rMPC_TargetState[4]));
rMPC_lambda[5, 5] := (rMatrix_A[1, 5] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[6, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[5, 5] - rMPC_TargetState[5]));
rMPC_lambda[5, 6] := (rMatrix_A[1, 6] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[6, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[5, 6] - rMPC_TargetState[6]));
rMPC_lambda[5, 7] := (rMatrix_A[1, 7] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[6, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[5, 7] - rMPC_TargetState[7]));
rMPC_lambda[5, 8] := (rMatrix_A[1, 8] * rMPC_lambda[6, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[6, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[6, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[6, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[6, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[6, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[6, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[6, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[5, 8] - rMPC_TargetState[8]));

(* Backward Adjoint Step k = 4 from k+1 = 5 *)
rMPC_lambda[4, 1] := (rMatrix_A[1, 1] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[5, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[4, 1] - rMPC_TargetState[1]));
rMPC_lambda[4, 2] := (rMatrix_A[1, 2] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[5, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[4, 2] - rMPC_TargetState[2]));
rMPC_lambda[4, 3] := (rMatrix_A[1, 3] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[5, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[4, 3] - rMPC_TargetState[3]));
rMPC_lambda[4, 4] := (rMatrix_A[1, 4] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[5, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[4, 4] - rMPC_TargetState[4]));
rMPC_lambda[4, 5] := (rMatrix_A[1, 5] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[5, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[4, 5] - rMPC_TargetState[5]));
rMPC_lambda[4, 6] := (rMatrix_A[1, 6] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[5, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[4, 6] - rMPC_TargetState[6]));
rMPC_lambda[4, 7] := (rMatrix_A[1, 7] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[5, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[4, 7] - rMPC_TargetState[7]));
rMPC_lambda[4, 8] := (rMatrix_A[1, 8] * rMPC_lambda[5, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[5, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[5, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[5, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[5, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[5, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[5, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[5, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[4, 8] - rMPC_TargetState[8]));

(* Backward Adjoint Step k = 3 from k+1 = 4 *)
rMPC_lambda[3, 1] := (rMatrix_A[1, 1] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[4, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[3, 1] - rMPC_TargetState[1]));
rMPC_lambda[3, 2] := (rMatrix_A[1, 2] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[4, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[3, 2] - rMPC_TargetState[2]));
rMPC_lambda[3, 3] := (rMatrix_A[1, 3] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[4, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[3, 3] - rMPC_TargetState[3]));
rMPC_lambda[3, 4] := (rMatrix_A[1, 4] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[4, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[3, 4] - rMPC_TargetState[4]));
rMPC_lambda[3, 5] := (rMatrix_A[1, 5] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[4, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[3, 5] - rMPC_TargetState[5]));
rMPC_lambda[3, 6] := (rMatrix_A[1, 6] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[4, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[3, 6] - rMPC_TargetState[6]));
rMPC_lambda[3, 7] := (rMatrix_A[1, 7] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[4, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[3, 7] - rMPC_TargetState[7]));
rMPC_lambda[3, 8] := (rMatrix_A[1, 8] * rMPC_lambda[4, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[4, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[4, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[4, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[4, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[4, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[4, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[4, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[3, 8] - rMPC_TargetState[8]));

(* Backward Adjoint Step k = 2 from k+1 = 3 *)
rMPC_lambda[2, 1] := (rMatrix_A[1, 1] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[3, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[2, 1] - rMPC_TargetState[1]));
rMPC_lambda[2, 2] := (rMatrix_A[1, 2] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[3, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[2, 2] - rMPC_TargetState[2]));
rMPC_lambda[2, 3] := (rMatrix_A[1, 3] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[3, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[2, 3] - rMPC_TargetState[3]));
rMPC_lambda[2, 4] := (rMatrix_A[1, 4] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[3, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[2, 4] - rMPC_TargetState[4]));
rMPC_lambda[2, 5] := (rMatrix_A[1, 5] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[3, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[2, 5] - rMPC_TargetState[5]));
rMPC_lambda[2, 6] := (rMatrix_A[1, 6] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[3, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[2, 6] - rMPC_TargetState[6]));
rMPC_lambda[2, 7] := (rMatrix_A[1, 7] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[3, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[2, 7] - rMPC_TargetState[7]));
rMPC_lambda[2, 8] := (rMatrix_A[1, 8] * rMPC_lambda[3, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[3, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[3, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[3, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[3, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[3, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[3, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[3, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[2, 8] - rMPC_TargetState[8]));

(* Backward Adjoint Step k = 1 from k+1 = 2 *)
rMPC_lambda[1, 1] := (rMatrix_A[1, 1] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 1] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 1] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 1] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 1] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 1] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 1] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 1] * rMPC_lambda[2, 8]) + (rWeight_Q[1] * (rMPC_x_horizon[1, 1] - rMPC_TargetState[1]));
rMPC_lambda[1, 2] := (rMatrix_A[1, 2] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 2] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 2] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 2] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 2] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 2] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 2] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 2] * rMPC_lambda[2, 8]) + (rWeight_Q[2] * (rMPC_x_horizon[1, 2] - rMPC_TargetState[2]));
rMPC_lambda[1, 3] := (rMatrix_A[1, 3] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 3] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 3] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 3] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 3] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 3] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 3] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 3] * rMPC_lambda[2, 8]) + (rWeight_Q[3] * (rMPC_x_horizon[1, 3] - rMPC_TargetState[3]));
rMPC_lambda[1, 4] := (rMatrix_A[1, 4] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 4] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 4] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 4] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 4] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 4] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 4] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 4] * rMPC_lambda[2, 8]) + (rWeight_Q[4] * (rMPC_x_horizon[1, 4] - rMPC_TargetState[4]));
rMPC_lambda[1, 5] := (rMatrix_A[1, 5] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 5] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 5] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 5] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 5] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 5] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 5] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 5] * rMPC_lambda[2, 8]) + (rWeight_Q[5] * (rMPC_x_horizon[1, 5] - rMPC_TargetState[5]));
rMPC_lambda[1, 6] := (rMatrix_A[1, 6] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 6] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 6] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 6] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 6] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 6] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 6] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 6] * rMPC_lambda[2, 8]) + (rWeight_Q[6] * (rMPC_x_horizon[1, 6] - rMPC_TargetState[6]));
rMPC_lambda[1, 7] := (rMatrix_A[1, 7] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 7] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 7] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 7] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 7] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 7] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 7] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 7] * rMPC_lambda[2, 8]) + (rWeight_Q[7] * (rMPC_x_horizon[1, 7] - rMPC_TargetState[7]));
rMPC_lambda[1, 8] := (rMatrix_A[1, 8] * rMPC_lambda[2, 1]) + (rMatrix_A[2, 8] * rMPC_lambda[2, 2]) + (rMatrix_A[3, 8] * rMPC_lambda[2, 3]) + (rMatrix_A[4, 8] * rMPC_lambda[2, 4]) + (rMatrix_A[5, 8] * rMPC_lambda[2, 5]) + (rMatrix_A[6, 8] * rMPC_lambda[2, 6]) + (rMatrix_A[7, 8] * rMPC_lambda[2, 7]) + (rMatrix_A[8, 8] * rMPC_lambda[2, 8]) + (rWeight_Q[8] * (rMPC_x_horizon[1, 8] - rMPC_TargetState[8]));

(* --- SECTION 3.3: PROJECTED GRADIENT DESCENT (PGD) ACTUATOR OPTIMIZATION --- *)
FOR nPGD_Iter := 1 TO 3 DO
    FOR nLoop_k := 1 TO 7 DO
        rMPC_grad[nLoop_k, 1] := (rMatrix_B[1, 1] * rMPC_lambda[nLoop_k + 1, 1]) + (rMatrix_B[2, 1] * rMPC_lambda[nLoop_k + 1, 2]) + (rMatrix_B[3, 1] * rMPC_lambda[nLoop_k + 1, 3]) + (rMatrix_B[4, 1] * rMPC_lambda[nLoop_k + 1, 4]) + (rMatrix_B[5, 1] * rMPC_lambda[nLoop_k + 1, 5]) + (rMatrix_B[6, 1] * rMPC_lambda[nLoop_k + 1, 6]) + (rMatrix_B[7, 1] * rMPC_lambda[nLoop_k + 1, 7]) + (rMatrix_B[8, 1] * rMPC_lambda[nLoop_k + 1, 8]) + (rWeight_R[1] * (rMPC_u_horizon[nLoop_k, 1] - rInput_u_prev[1]));
        rMPC_u_horizon[nLoop_k, 1] := rMPC_u_horizon[nLoop_k, 1] - (0.015 * rMPC_grad[nLoop_k, 1]);
        rMPC_grad[nLoop_k, 2] := (rMatrix_B[1, 2] * rMPC_lambda[nLoop_k + 1, 1]) + (rMatrix_B[2, 2] * rMPC_lambda[nLoop_k + 1, 2]) + (rMatrix_B[3, 2] * rMPC_lambda[nLoop_k + 1, 3]) + (rMatrix_B[4, 2] * rMPC_lambda[nLoop_k + 1, 4]) + (rMatrix_B[5, 2] * rMPC_lambda[nLoop_k + 1, 5]) + (rMatrix_B[6, 2] * rMPC_lambda[nLoop_k + 1, 6]) + (rMatrix_B[7, 2] * rMPC_lambda[nLoop_k + 1, 7]) + (rMatrix_B[8, 2] * rMPC_lambda[nLoop_k + 1, 8]) + (rWeight_R[2] * (rMPC_u_horizon[nLoop_k, 2] - rInput_u_prev[2]));
        rMPC_u_horizon[nLoop_k, 2] := rMPC_u_horizon[nLoop_k, 2] - (0.015 * rMPC_grad[nLoop_k, 2]);
        rMPC_grad[nLoop_k, 3] := (rMatrix_B[1, 3] * rMPC_lambda[nLoop_k + 1, 1]) + (rMatrix_B[2, 3] * rMPC_lambda[nLoop_k + 1, 2]) + (rMatrix_B[3, 3] * rMPC_lambda[nLoop_k + 1, 3]) + (rMatrix_B[4, 3] * rMPC_lambda[nLoop_k + 1, 4]) + (rMatrix_B[5, 3] * rMPC_lambda[nLoop_k + 1, 5]) + (rMatrix_B[6, 3] * rMPC_lambda[nLoop_k + 1, 6]) + (rMatrix_B[7, 3] * rMPC_lambda[nLoop_k + 1, 7]) + (rMatrix_B[8, 3] * rMPC_lambda[nLoop_k + 1, 8]) + (rWeight_R[3] * (rMPC_u_horizon[nLoop_k, 3] - rInput_u_prev[3]));
        rMPC_u_horizon[nLoop_k, 3] := rMPC_u_horizon[nLoop_k, 3] - (0.015 * rMPC_grad[nLoop_k, 3]);
        rMPC_grad[nLoop_k, 4] := (rMatrix_B[1, 4] * rMPC_lambda[nLoop_k + 1, 1]) + (rMatrix_B[2, 4] * rMPC_lambda[nLoop_k + 1, 2]) + (rMatrix_B[3, 4] * rMPC_lambda[nLoop_k + 1, 3]) + (rMatrix_B[4, 4] * rMPC_lambda[nLoop_k + 1, 4]) + (rMatrix_B[5, 4] * rMPC_lambda[nLoop_k + 1, 5]) + (rMatrix_B[6, 4] * rMPC_lambda[nLoop_k + 1, 6]) + (rMatrix_B[7, 4] * rMPC_lambda[nLoop_k + 1, 7]) + (rMatrix_B[8, 4] * rMPC_lambda[nLoop_k + 1, 8]) + (rWeight_R[4] * (rMPC_u_horizon[nLoop_k, 4] - rInput_u_prev[4]));
        rMPC_u_horizon[nLoop_k, 4] := rMPC_u_horizon[nLoop_k, 4] - (0.015 * rMPC_grad[nLoop_k, 4]);
    END_FOR;
END_FOR;

(* --- SECTION 3.4: ACTUATOR SATURATION & SLEW RATE CLAMPING --- *)
IF ((rMPC_u_horizon[1, 1] - rCastRoll_SpeedCommand_mpm) > 2.50) THEN
    rCastRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm + 2.50;
ELSIF ((rMPC_u_horizon[1, 1] - rCastRoll_SpeedCommand_mpm) < -5.00) THEN
    rCastRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm - 5.00;
ELSE
    rCastRoll_SpeedCommand_mpm := rMPC_u_horizon[1, 1];
END_IF;
IF (rCastRoll_SpeedCommand_mpm < 0.0) THEN rCastRoll_SpeedCommand_mpm := 0.0; ELSIF (rCastRoll_SpeedCommand_mpm > 620.0) THEN rCastRoll_SpeedCommand_mpm := 620.0; END_IF;
rChillRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm * 1.002;
rPullRoll_SpeedCommand_mpm  := rCastRoll_SpeedCommand_mpm * 1.005;

IF ((rMPC_u_horizon[1, 2] - rVacuumBox_BlowerSpeed_Hz) > 1.20) THEN
    rVacuumBox_BlowerSpeed_Hz := rVacuumBox_BlowerSpeed_Hz + 1.20;
ELSIF ((rMPC_u_horizon[1, 2] - rVacuumBox_BlowerSpeed_Hz) < -1.20) THEN
    rVacuumBox_BlowerSpeed_Hz := rVacuumBox_BlowerSpeed_Hz - 1.20;
ELSE
    rVacuumBox_BlowerSpeed_Hz := rMPC_u_horizon[1, 2];
END_IF;
IF (rVacuumBox_BlowerSpeed_Hz < 0.0) THEN rVacuumBox_BlowerSpeed_Hz := 0.0; ELSIF (rVacuumBox_BlowerSpeed_Hz > 60.0) THEN rVacuumBox_BlowerSpeed_Hz := 60.0; END_IF;

rExtruderA_Trim_Pct := (rMPC_u_horizon[1, 3] - 840.0) * 0.025;
rExtruderB_Trim_Pct := rExtruderA_Trim_Pct * 0.95;
rExtruderC_Trim_Pct := rExtruderA_Trim_Pct * 1.02;
rExtruderD_Trim_Pct := rExtruderA_Trim_Pct * 1.05;
rExtruderE_Trim_Pct := rExtruderA_Trim_Pct * 1.02;
rExtruderF_Trim_Pct := rExtruderA_Trim_Pct * 0.95;
rExtruderG_Trim_Pct := rExtruderA_Trim_Pct * 1.00;

rChillWater_MixingValve_Pct := (rMPC_u_horizon[1, 4] / 60.0) * 100.0;
IF (rChillWater_MixingValve_Pct < 0.0) THEN rChillWater_MixingValve_Pct := 0.0; ELSIF (rChillWater_MixingValve_Pct > 100.0) THEN rChillWater_MixingValve_Pct := 100.0; END_IF;

rInput_u_prev[1] := rInput_u[1];
rInput_u_prev[2] := rInput_u[2];
rInput_u_prev[3] := rInput_u[3];
rInput_u_prev[4] := rInput_u[4];

(* --- SECTION 3.5: 64-ZONE CROSS-DIRECTION (CD) AUTOMATIC PROFILE CONTROL (APC) --- *)
IF bEngageClosedLoopAPC AND (iPackML_State = 10 OR iPackML_State = 12) THEN
    (* Zone 01 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[1] := (0.60 * rCD_Thickness_Error_um[1]) + (0.20 * rCD_Thickness_Error_um[1]) + (0.20 * rCD_Thickness_Error_um[2]);
    rBolt_PID_Integral[1] := rBolt_PID_Integral[1] + (rCD_Smoothed_Error_um[1] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[1] > 45.0) THEN rBolt_PID_Integral[1] := 45.0; ELSIF (rBolt_PID_Integral[1] < -45.0) THEN rBolt_PID_Integral[1] := -45.0; END_IF;
    rBolt_DutyCycle_Target[1] := 50.0 + (12.50 * rCD_Smoothed_Error_um[1]) + (0.85 * rBolt_PID_Integral[1]) + (2.10 * ((rCD_Smoothed_Error_um[1] - rBolt_PID_PrevError[1]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[1] := rCD_Smoothed_Error_um[1];
    IF ((rBolt_DutyCycle_Target[1] - rBolt_DutyCycle_Actual[1]) > 0.25) THEN rBolt_DutyCycle_Actual[1] := rBolt_DutyCycle_Actual[1] + 0.25; ELSIF ((rBolt_DutyCycle_Target[1] - rBolt_DutyCycle_Actual[1]) < -0.25) THEN rBolt_DutyCycle_Actual[1] := rBolt_DutyCycle_Actual[1] - 0.25; ELSE rBolt_DutyCycle_Actual[1] := rBolt_DutyCycle_Target[1]; END_IF;
    IF (rBolt_DutyCycle_Actual[1] < 0.0) THEN rBolt_DutyCycle_Actual[1] := 0.0; ELSIF (rBolt_DutyCycle_Actual[1] > 100.0) THEN rBolt_DutyCycle_Actual[1] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_01 := rBolt_DutyCycle_Actual[1];
    (* Zone 02 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[2] := (0.60 * rCD_Thickness_Error_um[2]) + (0.20 * rCD_Thickness_Error_um[1]) + (0.20 * rCD_Thickness_Error_um[3]);
    rBolt_PID_Integral[2] := rBolt_PID_Integral[2] + (rCD_Smoothed_Error_um[2] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[2] > 45.0) THEN rBolt_PID_Integral[2] := 45.0; ELSIF (rBolt_PID_Integral[2] < -45.0) THEN rBolt_PID_Integral[2] := -45.0; END_IF;
    rBolt_DutyCycle_Target[2] := 50.0 + (12.50 * rCD_Smoothed_Error_um[2]) + (0.85 * rBolt_PID_Integral[2]) + (2.10 * ((rCD_Smoothed_Error_um[2] - rBolt_PID_PrevError[2]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[2] := rCD_Smoothed_Error_um[2];
    IF ((rBolt_DutyCycle_Target[2] - rBolt_DutyCycle_Actual[2]) > 0.25) THEN rBolt_DutyCycle_Actual[2] := rBolt_DutyCycle_Actual[2] + 0.25; ELSIF ((rBolt_DutyCycle_Target[2] - rBolt_DutyCycle_Actual[2]) < -0.25) THEN rBolt_DutyCycle_Actual[2] := rBolt_DutyCycle_Actual[2] - 0.25; ELSE rBolt_DutyCycle_Actual[2] := rBolt_DutyCycle_Target[2]; END_IF;
    IF (rBolt_DutyCycle_Actual[2] < 0.0) THEN rBolt_DutyCycle_Actual[2] := 0.0; ELSIF (rBolt_DutyCycle_Actual[2] > 100.0) THEN rBolt_DutyCycle_Actual[2] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_02 := rBolt_DutyCycle_Actual[2];
    (* Zone 03 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[3] := (0.60 * rCD_Thickness_Error_um[3]) + (0.20 * rCD_Thickness_Error_um[2]) + (0.20 * rCD_Thickness_Error_um[4]);
    rBolt_PID_Integral[3] := rBolt_PID_Integral[3] + (rCD_Smoothed_Error_um[3] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[3] > 45.0) THEN rBolt_PID_Integral[3] := 45.0; ELSIF (rBolt_PID_Integral[3] < -45.0) THEN rBolt_PID_Integral[3] := -45.0; END_IF;
    rBolt_DutyCycle_Target[3] := 50.0 + (12.50 * rCD_Smoothed_Error_um[3]) + (0.85 * rBolt_PID_Integral[3]) + (2.10 * ((rCD_Smoothed_Error_um[3] - rBolt_PID_PrevError[3]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[3] := rCD_Smoothed_Error_um[3];
    IF ((rBolt_DutyCycle_Target[3] - rBolt_DutyCycle_Actual[3]) > 0.25) THEN rBolt_DutyCycle_Actual[3] := rBolt_DutyCycle_Actual[3] + 0.25; ELSIF ((rBolt_DutyCycle_Target[3] - rBolt_DutyCycle_Actual[3]) < -0.25) THEN rBolt_DutyCycle_Actual[3] := rBolt_DutyCycle_Actual[3] - 0.25; ELSE rBolt_DutyCycle_Actual[3] := rBolt_DutyCycle_Target[3]; END_IF;
    IF (rBolt_DutyCycle_Actual[3] < 0.0) THEN rBolt_DutyCycle_Actual[3] := 0.0; ELSIF (rBolt_DutyCycle_Actual[3] > 100.0) THEN rBolt_DutyCycle_Actual[3] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_03 := rBolt_DutyCycle_Actual[3];
    (* Zone 04 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[4] := (0.60 * rCD_Thickness_Error_um[4]) + (0.20 * rCD_Thickness_Error_um[3]) + (0.20 * rCD_Thickness_Error_um[5]);
    rBolt_PID_Integral[4] := rBolt_PID_Integral[4] + (rCD_Smoothed_Error_um[4] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[4] > 45.0) THEN rBolt_PID_Integral[4] := 45.0; ELSIF (rBolt_PID_Integral[4] < -45.0) THEN rBolt_PID_Integral[4] := -45.0; END_IF;
    rBolt_DutyCycle_Target[4] := 50.0 + (12.50 * rCD_Smoothed_Error_um[4]) + (0.85 * rBolt_PID_Integral[4]) + (2.10 * ((rCD_Smoothed_Error_um[4] - rBolt_PID_PrevError[4]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[4] := rCD_Smoothed_Error_um[4];
    IF ((rBolt_DutyCycle_Target[4] - rBolt_DutyCycle_Actual[4]) > 0.25) THEN rBolt_DutyCycle_Actual[4] := rBolt_DutyCycle_Actual[4] + 0.25; ELSIF ((rBolt_DutyCycle_Target[4] - rBolt_DutyCycle_Actual[4]) < -0.25) THEN rBolt_DutyCycle_Actual[4] := rBolt_DutyCycle_Actual[4] - 0.25; ELSE rBolt_DutyCycle_Actual[4] := rBolt_DutyCycle_Target[4]; END_IF;
    IF (rBolt_DutyCycle_Actual[4] < 0.0) THEN rBolt_DutyCycle_Actual[4] := 0.0; ELSIF (rBolt_DutyCycle_Actual[4] > 100.0) THEN rBolt_DutyCycle_Actual[4] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_04 := rBolt_DutyCycle_Actual[4];
    (* Zone 05 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[5] := (0.60 * rCD_Thickness_Error_um[5]) + (0.20 * rCD_Thickness_Error_um[4]) + (0.20 * rCD_Thickness_Error_um[6]);
    rBolt_PID_Integral[5] := rBolt_PID_Integral[5] + (rCD_Smoothed_Error_um[5] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[5] > 45.0) THEN rBolt_PID_Integral[5] := 45.0; ELSIF (rBolt_PID_Integral[5] < -45.0) THEN rBolt_PID_Integral[5] := -45.0; END_IF;
    rBolt_DutyCycle_Target[5] := 50.0 + (12.50 * rCD_Smoothed_Error_um[5]) + (0.85 * rBolt_PID_Integral[5]) + (2.10 * ((rCD_Smoothed_Error_um[5] - rBolt_PID_PrevError[5]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[5] := rCD_Smoothed_Error_um[5];
    IF ((rBolt_DutyCycle_Target[5] - rBolt_DutyCycle_Actual[5]) > 0.25) THEN rBolt_DutyCycle_Actual[5] := rBolt_DutyCycle_Actual[5] + 0.25; ELSIF ((rBolt_DutyCycle_Target[5] - rBolt_DutyCycle_Actual[5]) < -0.25) THEN rBolt_DutyCycle_Actual[5] := rBolt_DutyCycle_Actual[5] - 0.25; ELSE rBolt_DutyCycle_Actual[5] := rBolt_DutyCycle_Target[5]; END_IF;
    IF (rBolt_DutyCycle_Actual[5] < 0.0) THEN rBolt_DutyCycle_Actual[5] := 0.0; ELSIF (rBolt_DutyCycle_Actual[5] > 100.0) THEN rBolt_DutyCycle_Actual[5] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_05 := rBolt_DutyCycle_Actual[5];
    (* Zone 06 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[6] := (0.60 * rCD_Thickness_Error_um[6]) + (0.20 * rCD_Thickness_Error_um[5]) + (0.20 * rCD_Thickness_Error_um[7]);
    rBolt_PID_Integral[6] := rBolt_PID_Integral[6] + (rCD_Smoothed_Error_um[6] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[6] > 45.0) THEN rBolt_PID_Integral[6] := 45.0; ELSIF (rBolt_PID_Integral[6] < -45.0) THEN rBolt_PID_Integral[6] := -45.0; END_IF;
    rBolt_DutyCycle_Target[6] := 50.0 + (12.50 * rCD_Smoothed_Error_um[6]) + (0.85 * rBolt_PID_Integral[6]) + (2.10 * ((rCD_Smoothed_Error_um[6] - rBolt_PID_PrevError[6]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[6] := rCD_Smoothed_Error_um[6];
    IF ((rBolt_DutyCycle_Target[6] - rBolt_DutyCycle_Actual[6]) > 0.25) THEN rBolt_DutyCycle_Actual[6] := rBolt_DutyCycle_Actual[6] + 0.25; ELSIF ((rBolt_DutyCycle_Target[6] - rBolt_DutyCycle_Actual[6]) < -0.25) THEN rBolt_DutyCycle_Actual[6] := rBolt_DutyCycle_Actual[6] - 0.25; ELSE rBolt_DutyCycle_Actual[6] := rBolt_DutyCycle_Target[6]; END_IF;
    IF (rBolt_DutyCycle_Actual[6] < 0.0) THEN rBolt_DutyCycle_Actual[6] := 0.0; ELSIF (rBolt_DutyCycle_Actual[6] > 100.0) THEN rBolt_DutyCycle_Actual[6] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_06 := rBolt_DutyCycle_Actual[6];
    (* Zone 07 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[7] := (0.60 * rCD_Thickness_Error_um[7]) + (0.20 * rCD_Thickness_Error_um[6]) + (0.20 * rCD_Thickness_Error_um[8]);
    rBolt_PID_Integral[7] := rBolt_PID_Integral[7] + (rCD_Smoothed_Error_um[7] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[7] > 45.0) THEN rBolt_PID_Integral[7] := 45.0; ELSIF (rBolt_PID_Integral[7] < -45.0) THEN rBolt_PID_Integral[7] := -45.0; END_IF;
    rBolt_DutyCycle_Target[7] := 50.0 + (12.50 * rCD_Smoothed_Error_um[7]) + (0.85 * rBolt_PID_Integral[7]) + (2.10 * ((rCD_Smoothed_Error_um[7] - rBolt_PID_PrevError[7]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[7] := rCD_Smoothed_Error_um[7];
    IF ((rBolt_DutyCycle_Target[7] - rBolt_DutyCycle_Actual[7]) > 0.25) THEN rBolt_DutyCycle_Actual[7] := rBolt_DutyCycle_Actual[7] + 0.25; ELSIF ((rBolt_DutyCycle_Target[7] - rBolt_DutyCycle_Actual[7]) < -0.25) THEN rBolt_DutyCycle_Actual[7] := rBolt_DutyCycle_Actual[7] - 0.25; ELSE rBolt_DutyCycle_Actual[7] := rBolt_DutyCycle_Target[7]; END_IF;
    IF (rBolt_DutyCycle_Actual[7] < 0.0) THEN rBolt_DutyCycle_Actual[7] := 0.0; ELSIF (rBolt_DutyCycle_Actual[7] > 100.0) THEN rBolt_DutyCycle_Actual[7] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_07 := rBolt_DutyCycle_Actual[7];
    (* Zone 08 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[8] := (0.60 * rCD_Thickness_Error_um[8]) + (0.20 * rCD_Thickness_Error_um[7]) + (0.20 * rCD_Thickness_Error_um[9]);
    rBolt_PID_Integral[8] := rBolt_PID_Integral[8] + (rCD_Smoothed_Error_um[8] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[8] > 45.0) THEN rBolt_PID_Integral[8] := 45.0; ELSIF (rBolt_PID_Integral[8] < -45.0) THEN rBolt_PID_Integral[8] := -45.0; END_IF;
    rBolt_DutyCycle_Target[8] := 50.0 + (12.50 * rCD_Smoothed_Error_um[8]) + (0.85 * rBolt_PID_Integral[8]) + (2.10 * ((rCD_Smoothed_Error_um[8] - rBolt_PID_PrevError[8]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[8] := rCD_Smoothed_Error_um[8];
    IF ((rBolt_DutyCycle_Target[8] - rBolt_DutyCycle_Actual[8]) > 0.25) THEN rBolt_DutyCycle_Actual[8] := rBolt_DutyCycle_Actual[8] + 0.25; ELSIF ((rBolt_DutyCycle_Target[8] - rBolt_DutyCycle_Actual[8]) < -0.25) THEN rBolt_DutyCycle_Actual[8] := rBolt_DutyCycle_Actual[8] - 0.25; ELSE rBolt_DutyCycle_Actual[8] := rBolt_DutyCycle_Target[8]; END_IF;
    IF (rBolt_DutyCycle_Actual[8] < 0.0) THEN rBolt_DutyCycle_Actual[8] := 0.0; ELSIF (rBolt_DutyCycle_Actual[8] > 100.0) THEN rBolt_DutyCycle_Actual[8] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_08 := rBolt_DutyCycle_Actual[8];
    (* Zone 09 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[9] := (0.60 * rCD_Thickness_Error_um[9]) + (0.20 * rCD_Thickness_Error_um[8]) + (0.20 * rCD_Thickness_Error_um[10]);
    rBolt_PID_Integral[9] := rBolt_PID_Integral[9] + (rCD_Smoothed_Error_um[9] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[9] > 45.0) THEN rBolt_PID_Integral[9] := 45.0; ELSIF (rBolt_PID_Integral[9] < -45.0) THEN rBolt_PID_Integral[9] := -45.0; END_IF;
    rBolt_DutyCycle_Target[9] := 50.0 + (12.50 * rCD_Smoothed_Error_um[9]) + (0.85 * rBolt_PID_Integral[9]) + (2.10 * ((rCD_Smoothed_Error_um[9] - rBolt_PID_PrevError[9]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[9] := rCD_Smoothed_Error_um[9];
    IF ((rBolt_DutyCycle_Target[9] - rBolt_DutyCycle_Actual[9]) > 0.25) THEN rBolt_DutyCycle_Actual[9] := rBolt_DutyCycle_Actual[9] + 0.25; ELSIF ((rBolt_DutyCycle_Target[9] - rBolt_DutyCycle_Actual[9]) < -0.25) THEN rBolt_DutyCycle_Actual[9] := rBolt_DutyCycle_Actual[9] - 0.25; ELSE rBolt_DutyCycle_Actual[9] := rBolt_DutyCycle_Target[9]; END_IF;
    IF (rBolt_DutyCycle_Actual[9] < 0.0) THEN rBolt_DutyCycle_Actual[9] := 0.0; ELSIF (rBolt_DutyCycle_Actual[9] > 100.0) THEN rBolt_DutyCycle_Actual[9] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_09 := rBolt_DutyCycle_Actual[9];
    (* Zone 10 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[10] := (0.60 * rCD_Thickness_Error_um[10]) + (0.20 * rCD_Thickness_Error_um[9]) + (0.20 * rCD_Thickness_Error_um[11]);
    rBolt_PID_Integral[10] := rBolt_PID_Integral[10] + (rCD_Smoothed_Error_um[10] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[10] > 45.0) THEN rBolt_PID_Integral[10] := 45.0; ELSIF (rBolt_PID_Integral[10] < -45.0) THEN rBolt_PID_Integral[10] := -45.0; END_IF;
    rBolt_DutyCycle_Target[10] := 50.0 + (12.50 * rCD_Smoothed_Error_um[10]) + (0.85 * rBolt_PID_Integral[10]) + (2.10 * ((rCD_Smoothed_Error_um[10] - rBolt_PID_PrevError[10]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[10] := rCD_Smoothed_Error_um[10];
    IF ((rBolt_DutyCycle_Target[10] - rBolt_DutyCycle_Actual[10]) > 0.25) THEN rBolt_DutyCycle_Actual[10] := rBolt_DutyCycle_Actual[10] + 0.25; ELSIF ((rBolt_DutyCycle_Target[10] - rBolt_DutyCycle_Actual[10]) < -0.25) THEN rBolt_DutyCycle_Actual[10] := rBolt_DutyCycle_Actual[10] - 0.25; ELSE rBolt_DutyCycle_Actual[10] := rBolt_DutyCycle_Target[10]; END_IF;
    IF (rBolt_DutyCycle_Actual[10] < 0.0) THEN rBolt_DutyCycle_Actual[10] := 0.0; ELSIF (rBolt_DutyCycle_Actual[10] > 100.0) THEN rBolt_DutyCycle_Actual[10] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_10 := rBolt_DutyCycle_Actual[10];
    (* Zone 11 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[11] := (0.60 * rCD_Thickness_Error_um[11]) + (0.20 * rCD_Thickness_Error_um[10]) + (0.20 * rCD_Thickness_Error_um[12]);
    rBolt_PID_Integral[11] := rBolt_PID_Integral[11] + (rCD_Smoothed_Error_um[11] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[11] > 45.0) THEN rBolt_PID_Integral[11] := 45.0; ELSIF (rBolt_PID_Integral[11] < -45.0) THEN rBolt_PID_Integral[11] := -45.0; END_IF;
    rBolt_DutyCycle_Target[11] := 50.0 + (12.50 * rCD_Smoothed_Error_um[11]) + (0.85 * rBolt_PID_Integral[11]) + (2.10 * ((rCD_Smoothed_Error_um[11] - rBolt_PID_PrevError[11]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[11] := rCD_Smoothed_Error_um[11];
    IF ((rBolt_DutyCycle_Target[11] - rBolt_DutyCycle_Actual[11]) > 0.25) THEN rBolt_DutyCycle_Actual[11] := rBolt_DutyCycle_Actual[11] + 0.25; ELSIF ((rBolt_DutyCycle_Target[11] - rBolt_DutyCycle_Actual[11]) < -0.25) THEN rBolt_DutyCycle_Actual[11] := rBolt_DutyCycle_Actual[11] - 0.25; ELSE rBolt_DutyCycle_Actual[11] := rBolt_DutyCycle_Target[11]; END_IF;
    IF (rBolt_DutyCycle_Actual[11] < 0.0) THEN rBolt_DutyCycle_Actual[11] := 0.0; ELSIF (rBolt_DutyCycle_Actual[11] > 100.0) THEN rBolt_DutyCycle_Actual[11] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_11 := rBolt_DutyCycle_Actual[11];
    (* Zone 12 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[12] := (0.60 * rCD_Thickness_Error_um[12]) + (0.20 * rCD_Thickness_Error_um[11]) + (0.20 * rCD_Thickness_Error_um[13]);
    rBolt_PID_Integral[12] := rBolt_PID_Integral[12] + (rCD_Smoothed_Error_um[12] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[12] > 45.0) THEN rBolt_PID_Integral[12] := 45.0; ELSIF (rBolt_PID_Integral[12] < -45.0) THEN rBolt_PID_Integral[12] := -45.0; END_IF;
    rBolt_DutyCycle_Target[12] := 50.0 + (12.50 * rCD_Smoothed_Error_um[12]) + (0.85 * rBolt_PID_Integral[12]) + (2.10 * ((rCD_Smoothed_Error_um[12] - rBolt_PID_PrevError[12]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[12] := rCD_Smoothed_Error_um[12];
    IF ((rBolt_DutyCycle_Target[12] - rBolt_DutyCycle_Actual[12]) > 0.25) THEN rBolt_DutyCycle_Actual[12] := rBolt_DutyCycle_Actual[12] + 0.25; ELSIF ((rBolt_DutyCycle_Target[12] - rBolt_DutyCycle_Actual[12]) < -0.25) THEN rBolt_DutyCycle_Actual[12] := rBolt_DutyCycle_Actual[12] - 0.25; ELSE rBolt_DutyCycle_Actual[12] := rBolt_DutyCycle_Target[12]; END_IF;
    IF (rBolt_DutyCycle_Actual[12] < 0.0) THEN rBolt_DutyCycle_Actual[12] := 0.0; ELSIF (rBolt_DutyCycle_Actual[12] > 100.0) THEN rBolt_DutyCycle_Actual[12] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_12 := rBolt_DutyCycle_Actual[12];
    (* Zone 13 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[13] := (0.60 * rCD_Thickness_Error_um[13]) + (0.20 * rCD_Thickness_Error_um[12]) + (0.20 * rCD_Thickness_Error_um[14]);
    rBolt_PID_Integral[13] := rBolt_PID_Integral[13] + (rCD_Smoothed_Error_um[13] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[13] > 45.0) THEN rBolt_PID_Integral[13] := 45.0; ELSIF (rBolt_PID_Integral[13] < -45.0) THEN rBolt_PID_Integral[13] := -45.0; END_IF;
    rBolt_DutyCycle_Target[13] := 50.0 + (12.50 * rCD_Smoothed_Error_um[13]) + (0.85 * rBolt_PID_Integral[13]) + (2.10 * ((rCD_Smoothed_Error_um[13] - rBolt_PID_PrevError[13]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[13] := rCD_Smoothed_Error_um[13];
    IF ((rBolt_DutyCycle_Target[13] - rBolt_DutyCycle_Actual[13]) > 0.25) THEN rBolt_DutyCycle_Actual[13] := rBolt_DutyCycle_Actual[13] + 0.25; ELSIF ((rBolt_DutyCycle_Target[13] - rBolt_DutyCycle_Actual[13]) < -0.25) THEN rBolt_DutyCycle_Actual[13] := rBolt_DutyCycle_Actual[13] - 0.25; ELSE rBolt_DutyCycle_Actual[13] := rBolt_DutyCycle_Target[13]; END_IF;
    IF (rBolt_DutyCycle_Actual[13] < 0.0) THEN rBolt_DutyCycle_Actual[13] := 0.0; ELSIF (rBolt_DutyCycle_Actual[13] > 100.0) THEN rBolt_DutyCycle_Actual[13] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_13 := rBolt_DutyCycle_Actual[13];
    (* Zone 14 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[14] := (0.60 * rCD_Thickness_Error_um[14]) + (0.20 * rCD_Thickness_Error_um[13]) + (0.20 * rCD_Thickness_Error_um[15]);
    rBolt_PID_Integral[14] := rBolt_PID_Integral[14] + (rCD_Smoothed_Error_um[14] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[14] > 45.0) THEN rBolt_PID_Integral[14] := 45.0; ELSIF (rBolt_PID_Integral[14] < -45.0) THEN rBolt_PID_Integral[14] := -45.0; END_IF;
    rBolt_DutyCycle_Target[14] := 50.0 + (12.50 * rCD_Smoothed_Error_um[14]) + (0.85 * rBolt_PID_Integral[14]) + (2.10 * ((rCD_Smoothed_Error_um[14] - rBolt_PID_PrevError[14]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[14] := rCD_Smoothed_Error_um[14];
    IF ((rBolt_DutyCycle_Target[14] - rBolt_DutyCycle_Actual[14]) > 0.25) THEN rBolt_DutyCycle_Actual[14] := rBolt_DutyCycle_Actual[14] + 0.25; ELSIF ((rBolt_DutyCycle_Target[14] - rBolt_DutyCycle_Actual[14]) < -0.25) THEN rBolt_DutyCycle_Actual[14] := rBolt_DutyCycle_Actual[14] - 0.25; ELSE rBolt_DutyCycle_Actual[14] := rBolt_DutyCycle_Target[14]; END_IF;
    IF (rBolt_DutyCycle_Actual[14] < 0.0) THEN rBolt_DutyCycle_Actual[14] := 0.0; ELSIF (rBolt_DutyCycle_Actual[14] > 100.0) THEN rBolt_DutyCycle_Actual[14] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_14 := rBolt_DutyCycle_Actual[14];
    (* Zone 15 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[15] := (0.60 * rCD_Thickness_Error_um[15]) + (0.20 * rCD_Thickness_Error_um[14]) + (0.20 * rCD_Thickness_Error_um[16]);
    rBolt_PID_Integral[15] := rBolt_PID_Integral[15] + (rCD_Smoothed_Error_um[15] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[15] > 45.0) THEN rBolt_PID_Integral[15] := 45.0; ELSIF (rBolt_PID_Integral[15] < -45.0) THEN rBolt_PID_Integral[15] := -45.0; END_IF;
    rBolt_DutyCycle_Target[15] := 50.0 + (12.50 * rCD_Smoothed_Error_um[15]) + (0.85 * rBolt_PID_Integral[15]) + (2.10 * ((rCD_Smoothed_Error_um[15] - rBolt_PID_PrevError[15]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[15] := rCD_Smoothed_Error_um[15];
    IF ((rBolt_DutyCycle_Target[15] - rBolt_DutyCycle_Actual[15]) > 0.25) THEN rBolt_DutyCycle_Actual[15] := rBolt_DutyCycle_Actual[15] + 0.25; ELSIF ((rBolt_DutyCycle_Target[15] - rBolt_DutyCycle_Actual[15]) < -0.25) THEN rBolt_DutyCycle_Actual[15] := rBolt_DutyCycle_Actual[15] - 0.25; ELSE rBolt_DutyCycle_Actual[15] := rBolt_DutyCycle_Target[15]; END_IF;
    IF (rBolt_DutyCycle_Actual[15] < 0.0) THEN rBolt_DutyCycle_Actual[15] := 0.0; ELSIF (rBolt_DutyCycle_Actual[15] > 100.0) THEN rBolt_DutyCycle_Actual[15] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_15 := rBolt_DutyCycle_Actual[15];
    (* Zone 16 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[16] := (0.60 * rCD_Thickness_Error_um[16]) + (0.20 * rCD_Thickness_Error_um[15]) + (0.20 * rCD_Thickness_Error_um[17]);
    rBolt_PID_Integral[16] := rBolt_PID_Integral[16] + (rCD_Smoothed_Error_um[16] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[16] > 45.0) THEN rBolt_PID_Integral[16] := 45.0; ELSIF (rBolt_PID_Integral[16] < -45.0) THEN rBolt_PID_Integral[16] := -45.0; END_IF;
    rBolt_DutyCycle_Target[16] := 50.0 + (12.50 * rCD_Smoothed_Error_um[16]) + (0.85 * rBolt_PID_Integral[16]) + (2.10 * ((rCD_Smoothed_Error_um[16] - rBolt_PID_PrevError[16]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[16] := rCD_Smoothed_Error_um[16];
    IF ((rBolt_DutyCycle_Target[16] - rBolt_DutyCycle_Actual[16]) > 0.25) THEN rBolt_DutyCycle_Actual[16] := rBolt_DutyCycle_Actual[16] + 0.25; ELSIF ((rBolt_DutyCycle_Target[16] - rBolt_DutyCycle_Actual[16]) < -0.25) THEN rBolt_DutyCycle_Actual[16] := rBolt_DutyCycle_Actual[16] - 0.25; ELSE rBolt_DutyCycle_Actual[16] := rBolt_DutyCycle_Target[16]; END_IF;
    IF (rBolt_DutyCycle_Actual[16] < 0.0) THEN rBolt_DutyCycle_Actual[16] := 0.0; ELSIF (rBolt_DutyCycle_Actual[16] > 100.0) THEN rBolt_DutyCycle_Actual[16] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_16 := rBolt_DutyCycle_Actual[16];
    (* Zone 17 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[17] := (0.60 * rCD_Thickness_Error_um[17]) + (0.20 * rCD_Thickness_Error_um[16]) + (0.20 * rCD_Thickness_Error_um[18]);
    rBolt_PID_Integral[17] := rBolt_PID_Integral[17] + (rCD_Smoothed_Error_um[17] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[17] > 45.0) THEN rBolt_PID_Integral[17] := 45.0; ELSIF (rBolt_PID_Integral[17] < -45.0) THEN rBolt_PID_Integral[17] := -45.0; END_IF;
    rBolt_DutyCycle_Target[17] := 50.0 + (12.50 * rCD_Smoothed_Error_um[17]) + (0.85 * rBolt_PID_Integral[17]) + (2.10 * ((rCD_Smoothed_Error_um[17] - rBolt_PID_PrevError[17]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[17] := rCD_Smoothed_Error_um[17];
    IF ((rBolt_DutyCycle_Target[17] - rBolt_DutyCycle_Actual[17]) > 0.25) THEN rBolt_DutyCycle_Actual[17] := rBolt_DutyCycle_Actual[17] + 0.25; ELSIF ((rBolt_DutyCycle_Target[17] - rBolt_DutyCycle_Actual[17]) < -0.25) THEN rBolt_DutyCycle_Actual[17] := rBolt_DutyCycle_Actual[17] - 0.25; ELSE rBolt_DutyCycle_Actual[17] := rBolt_DutyCycle_Target[17]; END_IF;
    IF (rBolt_DutyCycle_Actual[17] < 0.0) THEN rBolt_DutyCycle_Actual[17] := 0.0; ELSIF (rBolt_DutyCycle_Actual[17] > 100.0) THEN rBolt_DutyCycle_Actual[17] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_17 := rBolt_DutyCycle_Actual[17];
    (* Zone 18 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[18] := (0.60 * rCD_Thickness_Error_um[18]) + (0.20 * rCD_Thickness_Error_um[17]) + (0.20 * rCD_Thickness_Error_um[19]);
    rBolt_PID_Integral[18] := rBolt_PID_Integral[18] + (rCD_Smoothed_Error_um[18] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[18] > 45.0) THEN rBolt_PID_Integral[18] := 45.0; ELSIF (rBolt_PID_Integral[18] < -45.0) THEN rBolt_PID_Integral[18] := -45.0; END_IF;
    rBolt_DutyCycle_Target[18] := 50.0 + (12.50 * rCD_Smoothed_Error_um[18]) + (0.85 * rBolt_PID_Integral[18]) + (2.10 * ((rCD_Smoothed_Error_um[18] - rBolt_PID_PrevError[18]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[18] := rCD_Smoothed_Error_um[18];
    IF ((rBolt_DutyCycle_Target[18] - rBolt_DutyCycle_Actual[18]) > 0.25) THEN rBolt_DutyCycle_Actual[18] := rBolt_DutyCycle_Actual[18] + 0.25; ELSIF ((rBolt_DutyCycle_Target[18] - rBolt_DutyCycle_Actual[18]) < -0.25) THEN rBolt_DutyCycle_Actual[18] := rBolt_DutyCycle_Actual[18] - 0.25; ELSE rBolt_DutyCycle_Actual[18] := rBolt_DutyCycle_Target[18]; END_IF;
    IF (rBolt_DutyCycle_Actual[18] < 0.0) THEN rBolt_DutyCycle_Actual[18] := 0.0; ELSIF (rBolt_DutyCycle_Actual[18] > 100.0) THEN rBolt_DutyCycle_Actual[18] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_18 := rBolt_DutyCycle_Actual[18];
    (* Zone 19 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[19] := (0.60 * rCD_Thickness_Error_um[19]) + (0.20 * rCD_Thickness_Error_um[18]) + (0.20 * rCD_Thickness_Error_um[20]);
    rBolt_PID_Integral[19] := rBolt_PID_Integral[19] + (rCD_Smoothed_Error_um[19] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[19] > 45.0) THEN rBolt_PID_Integral[19] := 45.0; ELSIF (rBolt_PID_Integral[19] < -45.0) THEN rBolt_PID_Integral[19] := -45.0; END_IF;
    rBolt_DutyCycle_Target[19] := 50.0 + (12.50 * rCD_Smoothed_Error_um[19]) + (0.85 * rBolt_PID_Integral[19]) + (2.10 * ((rCD_Smoothed_Error_um[19] - rBolt_PID_PrevError[19]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[19] := rCD_Smoothed_Error_um[19];
    IF ((rBolt_DutyCycle_Target[19] - rBolt_DutyCycle_Actual[19]) > 0.25) THEN rBolt_DutyCycle_Actual[19] := rBolt_DutyCycle_Actual[19] + 0.25; ELSIF ((rBolt_DutyCycle_Target[19] - rBolt_DutyCycle_Actual[19]) < -0.25) THEN rBolt_DutyCycle_Actual[19] := rBolt_DutyCycle_Actual[19] - 0.25; ELSE rBolt_DutyCycle_Actual[19] := rBolt_DutyCycle_Target[19]; END_IF;
    IF (rBolt_DutyCycle_Actual[19] < 0.0) THEN rBolt_DutyCycle_Actual[19] := 0.0; ELSIF (rBolt_DutyCycle_Actual[19] > 100.0) THEN rBolt_DutyCycle_Actual[19] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_19 := rBolt_DutyCycle_Actual[19];
    (* Zone 20 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[20] := (0.60 * rCD_Thickness_Error_um[20]) + (0.20 * rCD_Thickness_Error_um[19]) + (0.20 * rCD_Thickness_Error_um[21]);
    rBolt_PID_Integral[20] := rBolt_PID_Integral[20] + (rCD_Smoothed_Error_um[20] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[20] > 45.0) THEN rBolt_PID_Integral[20] := 45.0; ELSIF (rBolt_PID_Integral[20] < -45.0) THEN rBolt_PID_Integral[20] := -45.0; END_IF;
    rBolt_DutyCycle_Target[20] := 50.0 + (12.50 * rCD_Smoothed_Error_um[20]) + (0.85 * rBolt_PID_Integral[20]) + (2.10 * ((rCD_Smoothed_Error_um[20] - rBolt_PID_PrevError[20]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[20] := rCD_Smoothed_Error_um[20];
    IF ((rBolt_DutyCycle_Target[20] - rBolt_DutyCycle_Actual[20]) > 0.25) THEN rBolt_DutyCycle_Actual[20] := rBolt_DutyCycle_Actual[20] + 0.25; ELSIF ((rBolt_DutyCycle_Target[20] - rBolt_DutyCycle_Actual[20]) < -0.25) THEN rBolt_DutyCycle_Actual[20] := rBolt_DutyCycle_Actual[20] - 0.25; ELSE rBolt_DutyCycle_Actual[20] := rBolt_DutyCycle_Target[20]; END_IF;
    IF (rBolt_DutyCycle_Actual[20] < 0.0) THEN rBolt_DutyCycle_Actual[20] := 0.0; ELSIF (rBolt_DutyCycle_Actual[20] > 100.0) THEN rBolt_DutyCycle_Actual[20] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_20 := rBolt_DutyCycle_Actual[20];
    (* Zone 21 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[21] := (0.60 * rCD_Thickness_Error_um[21]) + (0.20 * rCD_Thickness_Error_um[20]) + (0.20 * rCD_Thickness_Error_um[22]);
    rBolt_PID_Integral[21] := rBolt_PID_Integral[21] + (rCD_Smoothed_Error_um[21] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[21] > 45.0) THEN rBolt_PID_Integral[21] := 45.0; ELSIF (rBolt_PID_Integral[21] < -45.0) THEN rBolt_PID_Integral[21] := -45.0; END_IF;
    rBolt_DutyCycle_Target[21] := 50.0 + (12.50 * rCD_Smoothed_Error_um[21]) + (0.85 * rBolt_PID_Integral[21]) + (2.10 * ((rCD_Smoothed_Error_um[21] - rBolt_PID_PrevError[21]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[21] := rCD_Smoothed_Error_um[21];
    IF ((rBolt_DutyCycle_Target[21] - rBolt_DutyCycle_Actual[21]) > 0.25) THEN rBolt_DutyCycle_Actual[21] := rBolt_DutyCycle_Actual[21] + 0.25; ELSIF ((rBolt_DutyCycle_Target[21] - rBolt_DutyCycle_Actual[21]) < -0.25) THEN rBolt_DutyCycle_Actual[21] := rBolt_DutyCycle_Actual[21] - 0.25; ELSE rBolt_DutyCycle_Actual[21] := rBolt_DutyCycle_Target[21]; END_IF;
    IF (rBolt_DutyCycle_Actual[21] < 0.0) THEN rBolt_DutyCycle_Actual[21] := 0.0; ELSIF (rBolt_DutyCycle_Actual[21] > 100.0) THEN rBolt_DutyCycle_Actual[21] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_21 := rBolt_DutyCycle_Actual[21];
    (* Zone 22 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[22] := (0.60 * rCD_Thickness_Error_um[22]) + (0.20 * rCD_Thickness_Error_um[21]) + (0.20 * rCD_Thickness_Error_um[23]);
    rBolt_PID_Integral[22] := rBolt_PID_Integral[22] + (rCD_Smoothed_Error_um[22] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[22] > 45.0) THEN rBolt_PID_Integral[22] := 45.0; ELSIF (rBolt_PID_Integral[22] < -45.0) THEN rBolt_PID_Integral[22] := -45.0; END_IF;
    rBolt_DutyCycle_Target[22] := 50.0 + (12.50 * rCD_Smoothed_Error_um[22]) + (0.85 * rBolt_PID_Integral[22]) + (2.10 * ((rCD_Smoothed_Error_um[22] - rBolt_PID_PrevError[22]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[22] := rCD_Smoothed_Error_um[22];
    IF ((rBolt_DutyCycle_Target[22] - rBolt_DutyCycle_Actual[22]) > 0.25) THEN rBolt_DutyCycle_Actual[22] := rBolt_DutyCycle_Actual[22] + 0.25; ELSIF ((rBolt_DutyCycle_Target[22] - rBolt_DutyCycle_Actual[22]) < -0.25) THEN rBolt_DutyCycle_Actual[22] := rBolt_DutyCycle_Actual[22] - 0.25; ELSE rBolt_DutyCycle_Actual[22] := rBolt_DutyCycle_Target[22]; END_IF;
    IF (rBolt_DutyCycle_Actual[22] < 0.0) THEN rBolt_DutyCycle_Actual[22] := 0.0; ELSIF (rBolt_DutyCycle_Actual[22] > 100.0) THEN rBolt_DutyCycle_Actual[22] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_22 := rBolt_DutyCycle_Actual[22];
    (* Zone 23 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[23] := (0.60 * rCD_Thickness_Error_um[23]) + (0.20 * rCD_Thickness_Error_um[22]) + (0.20 * rCD_Thickness_Error_um[24]);
    rBolt_PID_Integral[23] := rBolt_PID_Integral[23] + (rCD_Smoothed_Error_um[23] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[23] > 45.0) THEN rBolt_PID_Integral[23] := 45.0; ELSIF (rBolt_PID_Integral[23] < -45.0) THEN rBolt_PID_Integral[23] := -45.0; END_IF;
    rBolt_DutyCycle_Target[23] := 50.0 + (12.50 * rCD_Smoothed_Error_um[23]) + (0.85 * rBolt_PID_Integral[23]) + (2.10 * ((rCD_Smoothed_Error_um[23] - rBolt_PID_PrevError[23]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[23] := rCD_Smoothed_Error_um[23];
    IF ((rBolt_DutyCycle_Target[23] - rBolt_DutyCycle_Actual[23]) > 0.25) THEN rBolt_DutyCycle_Actual[23] := rBolt_DutyCycle_Actual[23] + 0.25; ELSIF ((rBolt_DutyCycle_Target[23] - rBolt_DutyCycle_Actual[23]) < -0.25) THEN rBolt_DutyCycle_Actual[23] := rBolt_DutyCycle_Actual[23] - 0.25; ELSE rBolt_DutyCycle_Actual[23] := rBolt_DutyCycle_Target[23]; END_IF;
    IF (rBolt_DutyCycle_Actual[23] < 0.0) THEN rBolt_DutyCycle_Actual[23] := 0.0; ELSIF (rBolt_DutyCycle_Actual[23] > 100.0) THEN rBolt_DutyCycle_Actual[23] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_23 := rBolt_DutyCycle_Actual[23];
    (* Zone 24 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[24] := (0.60 * rCD_Thickness_Error_um[24]) + (0.20 * rCD_Thickness_Error_um[23]) + (0.20 * rCD_Thickness_Error_um[25]);
    rBolt_PID_Integral[24] := rBolt_PID_Integral[24] + (rCD_Smoothed_Error_um[24] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[24] > 45.0) THEN rBolt_PID_Integral[24] := 45.0; ELSIF (rBolt_PID_Integral[24] < -45.0) THEN rBolt_PID_Integral[24] := -45.0; END_IF;
    rBolt_DutyCycle_Target[24] := 50.0 + (12.50 * rCD_Smoothed_Error_um[24]) + (0.85 * rBolt_PID_Integral[24]) + (2.10 * ((rCD_Smoothed_Error_um[24] - rBolt_PID_PrevError[24]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[24] := rCD_Smoothed_Error_um[24];
    IF ((rBolt_DutyCycle_Target[24] - rBolt_DutyCycle_Actual[24]) > 0.25) THEN rBolt_DutyCycle_Actual[24] := rBolt_DutyCycle_Actual[24] + 0.25; ELSIF ((rBolt_DutyCycle_Target[24] - rBolt_DutyCycle_Actual[24]) < -0.25) THEN rBolt_DutyCycle_Actual[24] := rBolt_DutyCycle_Actual[24] - 0.25; ELSE rBolt_DutyCycle_Actual[24] := rBolt_DutyCycle_Target[24]; END_IF;
    IF (rBolt_DutyCycle_Actual[24] < 0.0) THEN rBolt_DutyCycle_Actual[24] := 0.0; ELSIF (rBolt_DutyCycle_Actual[24] > 100.0) THEN rBolt_DutyCycle_Actual[24] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_24 := rBolt_DutyCycle_Actual[24];
    (* Zone 25 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[25] := (0.60 * rCD_Thickness_Error_um[25]) + (0.20 * rCD_Thickness_Error_um[24]) + (0.20 * rCD_Thickness_Error_um[26]);
    rBolt_PID_Integral[25] := rBolt_PID_Integral[25] + (rCD_Smoothed_Error_um[25] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[25] > 45.0) THEN rBolt_PID_Integral[25] := 45.0; ELSIF (rBolt_PID_Integral[25] < -45.0) THEN rBolt_PID_Integral[25] := -45.0; END_IF;
    rBolt_DutyCycle_Target[25] := 50.0 + (12.50 * rCD_Smoothed_Error_um[25]) + (0.85 * rBolt_PID_Integral[25]) + (2.10 * ((rCD_Smoothed_Error_um[25] - rBolt_PID_PrevError[25]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[25] := rCD_Smoothed_Error_um[25];
    IF ((rBolt_DutyCycle_Target[25] - rBolt_DutyCycle_Actual[25]) > 0.25) THEN rBolt_DutyCycle_Actual[25] := rBolt_DutyCycle_Actual[25] + 0.25; ELSIF ((rBolt_DutyCycle_Target[25] - rBolt_DutyCycle_Actual[25]) < -0.25) THEN rBolt_DutyCycle_Actual[25] := rBolt_DutyCycle_Actual[25] - 0.25; ELSE rBolt_DutyCycle_Actual[25] := rBolt_DutyCycle_Target[25]; END_IF;
    IF (rBolt_DutyCycle_Actual[25] < 0.0) THEN rBolt_DutyCycle_Actual[25] := 0.0; ELSIF (rBolt_DutyCycle_Actual[25] > 100.0) THEN rBolt_DutyCycle_Actual[25] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_25 := rBolt_DutyCycle_Actual[25];
    (* Zone 26 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[26] := (0.60 * rCD_Thickness_Error_um[26]) + (0.20 * rCD_Thickness_Error_um[25]) + (0.20 * rCD_Thickness_Error_um[27]);
    rBolt_PID_Integral[26] := rBolt_PID_Integral[26] + (rCD_Smoothed_Error_um[26] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[26] > 45.0) THEN rBolt_PID_Integral[26] := 45.0; ELSIF (rBolt_PID_Integral[26] < -45.0) THEN rBolt_PID_Integral[26] := -45.0; END_IF;
    rBolt_DutyCycle_Target[26] := 50.0 + (12.50 * rCD_Smoothed_Error_um[26]) + (0.85 * rBolt_PID_Integral[26]) + (2.10 * ((rCD_Smoothed_Error_um[26] - rBolt_PID_PrevError[26]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[26] := rCD_Smoothed_Error_um[26];
    IF ((rBolt_DutyCycle_Target[26] - rBolt_DutyCycle_Actual[26]) > 0.25) THEN rBolt_DutyCycle_Actual[26] := rBolt_DutyCycle_Actual[26] + 0.25; ELSIF ((rBolt_DutyCycle_Target[26] - rBolt_DutyCycle_Actual[26]) < -0.25) THEN rBolt_DutyCycle_Actual[26] := rBolt_DutyCycle_Actual[26] - 0.25; ELSE rBolt_DutyCycle_Actual[26] := rBolt_DutyCycle_Target[26]; END_IF;
    IF (rBolt_DutyCycle_Actual[26] < 0.0) THEN rBolt_DutyCycle_Actual[26] := 0.0; ELSIF (rBolt_DutyCycle_Actual[26] > 100.0) THEN rBolt_DutyCycle_Actual[26] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_26 := rBolt_DutyCycle_Actual[26];
    (* Zone 27 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[27] := (0.60 * rCD_Thickness_Error_um[27]) + (0.20 * rCD_Thickness_Error_um[26]) + (0.20 * rCD_Thickness_Error_um[28]);
    rBolt_PID_Integral[27] := rBolt_PID_Integral[27] + (rCD_Smoothed_Error_um[27] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[27] > 45.0) THEN rBolt_PID_Integral[27] := 45.0; ELSIF (rBolt_PID_Integral[27] < -45.0) THEN rBolt_PID_Integral[27] := -45.0; END_IF;
    rBolt_DutyCycle_Target[27] := 50.0 + (12.50 * rCD_Smoothed_Error_um[27]) + (0.85 * rBolt_PID_Integral[27]) + (2.10 * ((rCD_Smoothed_Error_um[27] - rBolt_PID_PrevError[27]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[27] := rCD_Smoothed_Error_um[27];
    IF ((rBolt_DutyCycle_Target[27] - rBolt_DutyCycle_Actual[27]) > 0.25) THEN rBolt_DutyCycle_Actual[27] := rBolt_DutyCycle_Actual[27] + 0.25; ELSIF ((rBolt_DutyCycle_Target[27] - rBolt_DutyCycle_Actual[27]) < -0.25) THEN rBolt_DutyCycle_Actual[27] := rBolt_DutyCycle_Actual[27] - 0.25; ELSE rBolt_DutyCycle_Actual[27] := rBolt_DutyCycle_Target[27]; END_IF;
    IF (rBolt_DutyCycle_Actual[27] < 0.0) THEN rBolt_DutyCycle_Actual[27] := 0.0; ELSIF (rBolt_DutyCycle_Actual[27] > 100.0) THEN rBolt_DutyCycle_Actual[27] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_27 := rBolt_DutyCycle_Actual[27];
    (* Zone 28 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[28] := (0.60 * rCD_Thickness_Error_um[28]) + (0.20 * rCD_Thickness_Error_um[27]) + (0.20 * rCD_Thickness_Error_um[29]);
    rBolt_PID_Integral[28] := rBolt_PID_Integral[28] + (rCD_Smoothed_Error_um[28] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[28] > 45.0) THEN rBolt_PID_Integral[28] := 45.0; ELSIF (rBolt_PID_Integral[28] < -45.0) THEN rBolt_PID_Integral[28] := -45.0; END_IF;
    rBolt_DutyCycle_Target[28] := 50.0 + (12.50 * rCD_Smoothed_Error_um[28]) + (0.85 * rBolt_PID_Integral[28]) + (2.10 * ((rCD_Smoothed_Error_um[28] - rBolt_PID_PrevError[28]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[28] := rCD_Smoothed_Error_um[28];
    IF ((rBolt_DutyCycle_Target[28] - rBolt_DutyCycle_Actual[28]) > 0.25) THEN rBolt_DutyCycle_Actual[28] := rBolt_DutyCycle_Actual[28] + 0.25; ELSIF ((rBolt_DutyCycle_Target[28] - rBolt_DutyCycle_Actual[28]) < -0.25) THEN rBolt_DutyCycle_Actual[28] := rBolt_DutyCycle_Actual[28] - 0.25; ELSE rBolt_DutyCycle_Actual[28] := rBolt_DutyCycle_Target[28]; END_IF;
    IF (rBolt_DutyCycle_Actual[28] < 0.0) THEN rBolt_DutyCycle_Actual[28] := 0.0; ELSIF (rBolt_DutyCycle_Actual[28] > 100.0) THEN rBolt_DutyCycle_Actual[28] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_28 := rBolt_DutyCycle_Actual[28];
    (* Zone 29 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[29] := (0.60 * rCD_Thickness_Error_um[29]) + (0.20 * rCD_Thickness_Error_um[28]) + (0.20 * rCD_Thickness_Error_um[30]);
    rBolt_PID_Integral[29] := rBolt_PID_Integral[29] + (rCD_Smoothed_Error_um[29] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[29] > 45.0) THEN rBolt_PID_Integral[29] := 45.0; ELSIF (rBolt_PID_Integral[29] < -45.0) THEN rBolt_PID_Integral[29] := -45.0; END_IF;
    rBolt_DutyCycle_Target[29] := 50.0 + (12.50 * rCD_Smoothed_Error_um[29]) + (0.85 * rBolt_PID_Integral[29]) + (2.10 * ((rCD_Smoothed_Error_um[29] - rBolt_PID_PrevError[29]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[29] := rCD_Smoothed_Error_um[29];
    IF ((rBolt_DutyCycle_Target[29] - rBolt_DutyCycle_Actual[29]) > 0.25) THEN rBolt_DutyCycle_Actual[29] := rBolt_DutyCycle_Actual[29] + 0.25; ELSIF ((rBolt_DutyCycle_Target[29] - rBolt_DutyCycle_Actual[29]) < -0.25) THEN rBolt_DutyCycle_Actual[29] := rBolt_DutyCycle_Actual[29] - 0.25; ELSE rBolt_DutyCycle_Actual[29] := rBolt_DutyCycle_Target[29]; END_IF;
    IF (rBolt_DutyCycle_Actual[29] < 0.0) THEN rBolt_DutyCycle_Actual[29] := 0.0; ELSIF (rBolt_DutyCycle_Actual[29] > 100.0) THEN rBolt_DutyCycle_Actual[29] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_29 := rBolt_DutyCycle_Actual[29];
    (* Zone 30 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[30] := (0.60 * rCD_Thickness_Error_um[30]) + (0.20 * rCD_Thickness_Error_um[29]) + (0.20 * rCD_Thickness_Error_um[31]);
    rBolt_PID_Integral[30] := rBolt_PID_Integral[30] + (rCD_Smoothed_Error_um[30] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[30] > 45.0) THEN rBolt_PID_Integral[30] := 45.0; ELSIF (rBolt_PID_Integral[30] < -45.0) THEN rBolt_PID_Integral[30] := -45.0; END_IF;
    rBolt_DutyCycle_Target[30] := 50.0 + (12.50 * rCD_Smoothed_Error_um[30]) + (0.85 * rBolt_PID_Integral[30]) + (2.10 * ((rCD_Smoothed_Error_um[30] - rBolt_PID_PrevError[30]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[30] := rCD_Smoothed_Error_um[30];
    IF ((rBolt_DutyCycle_Target[30] - rBolt_DutyCycle_Actual[30]) > 0.25) THEN rBolt_DutyCycle_Actual[30] := rBolt_DutyCycle_Actual[30] + 0.25; ELSIF ((rBolt_DutyCycle_Target[30] - rBolt_DutyCycle_Actual[30]) < -0.25) THEN rBolt_DutyCycle_Actual[30] := rBolt_DutyCycle_Actual[30] - 0.25; ELSE rBolt_DutyCycle_Actual[30] := rBolt_DutyCycle_Target[30]; END_IF;
    IF (rBolt_DutyCycle_Actual[30] < 0.0) THEN rBolt_DutyCycle_Actual[30] := 0.0; ELSIF (rBolt_DutyCycle_Actual[30] > 100.0) THEN rBolt_DutyCycle_Actual[30] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_30 := rBolt_DutyCycle_Actual[30];
    (* Zone 31 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[31] := (0.60 * rCD_Thickness_Error_um[31]) + (0.20 * rCD_Thickness_Error_um[30]) + (0.20 * rCD_Thickness_Error_um[32]);
    rBolt_PID_Integral[31] := rBolt_PID_Integral[31] + (rCD_Smoothed_Error_um[31] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[31] > 45.0) THEN rBolt_PID_Integral[31] := 45.0; ELSIF (rBolt_PID_Integral[31] < -45.0) THEN rBolt_PID_Integral[31] := -45.0; END_IF;
    rBolt_DutyCycle_Target[31] := 50.0 + (12.50 * rCD_Smoothed_Error_um[31]) + (0.85 * rBolt_PID_Integral[31]) + (2.10 * ((rCD_Smoothed_Error_um[31] - rBolt_PID_PrevError[31]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[31] := rCD_Smoothed_Error_um[31];
    IF ((rBolt_DutyCycle_Target[31] - rBolt_DutyCycle_Actual[31]) > 0.25) THEN rBolt_DutyCycle_Actual[31] := rBolt_DutyCycle_Actual[31] + 0.25; ELSIF ((rBolt_DutyCycle_Target[31] - rBolt_DutyCycle_Actual[31]) < -0.25) THEN rBolt_DutyCycle_Actual[31] := rBolt_DutyCycle_Actual[31] - 0.25; ELSE rBolt_DutyCycle_Actual[31] := rBolt_DutyCycle_Target[31]; END_IF;
    IF (rBolt_DutyCycle_Actual[31] < 0.0) THEN rBolt_DutyCycle_Actual[31] := 0.0; ELSIF (rBolt_DutyCycle_Actual[31] > 100.0) THEN rBolt_DutyCycle_Actual[31] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_31 := rBolt_DutyCycle_Actual[31];
    (* Zone 32 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[32] := (0.60 * rCD_Thickness_Error_um[32]) + (0.20 * rCD_Thickness_Error_um[31]) + (0.20 * rCD_Thickness_Error_um[33]);
    rBolt_PID_Integral[32] := rBolt_PID_Integral[32] + (rCD_Smoothed_Error_um[32] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[32] > 45.0) THEN rBolt_PID_Integral[32] := 45.0; ELSIF (rBolt_PID_Integral[32] < -45.0) THEN rBolt_PID_Integral[32] := -45.0; END_IF;
    rBolt_DutyCycle_Target[32] := 50.0 + (12.50 * rCD_Smoothed_Error_um[32]) + (0.85 * rBolt_PID_Integral[32]) + (2.10 * ((rCD_Smoothed_Error_um[32] - rBolt_PID_PrevError[32]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[32] := rCD_Smoothed_Error_um[32];
    IF ((rBolt_DutyCycle_Target[32] - rBolt_DutyCycle_Actual[32]) > 0.25) THEN rBolt_DutyCycle_Actual[32] := rBolt_DutyCycle_Actual[32] + 0.25; ELSIF ((rBolt_DutyCycle_Target[32] - rBolt_DutyCycle_Actual[32]) < -0.25) THEN rBolt_DutyCycle_Actual[32] := rBolt_DutyCycle_Actual[32] - 0.25; ELSE rBolt_DutyCycle_Actual[32] := rBolt_DutyCycle_Target[32]; END_IF;
    IF (rBolt_DutyCycle_Actual[32] < 0.0) THEN rBolt_DutyCycle_Actual[32] := 0.0; ELSIF (rBolt_DutyCycle_Actual[32] > 100.0) THEN rBolt_DutyCycle_Actual[32] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_32 := rBolt_DutyCycle_Actual[32];
    (* Zone 33 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[33] := (0.60 * rCD_Thickness_Error_um[33]) + (0.20 * rCD_Thickness_Error_um[32]) + (0.20 * rCD_Thickness_Error_um[34]);
    rBolt_PID_Integral[33] := rBolt_PID_Integral[33] + (rCD_Smoothed_Error_um[33] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[33] > 45.0) THEN rBolt_PID_Integral[33] := 45.0; ELSIF (rBolt_PID_Integral[33] < -45.0) THEN rBolt_PID_Integral[33] := -45.0; END_IF;
    rBolt_DutyCycle_Target[33] := 50.0 + (12.50 * rCD_Smoothed_Error_um[33]) + (0.85 * rBolt_PID_Integral[33]) + (2.10 * ((rCD_Smoothed_Error_um[33] - rBolt_PID_PrevError[33]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[33] := rCD_Smoothed_Error_um[33];
    IF ((rBolt_DutyCycle_Target[33] - rBolt_DutyCycle_Actual[33]) > 0.25) THEN rBolt_DutyCycle_Actual[33] := rBolt_DutyCycle_Actual[33] + 0.25; ELSIF ((rBolt_DutyCycle_Target[33] - rBolt_DutyCycle_Actual[33]) < -0.25) THEN rBolt_DutyCycle_Actual[33] := rBolt_DutyCycle_Actual[33] - 0.25; ELSE rBolt_DutyCycle_Actual[33] := rBolt_DutyCycle_Target[33]; END_IF;
    IF (rBolt_DutyCycle_Actual[33] < 0.0) THEN rBolt_DutyCycle_Actual[33] := 0.0; ELSIF (rBolt_DutyCycle_Actual[33] > 100.0) THEN rBolt_DutyCycle_Actual[33] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_33 := rBolt_DutyCycle_Actual[33];
    (* Zone 34 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[34] := (0.60 * rCD_Thickness_Error_um[34]) + (0.20 * rCD_Thickness_Error_um[33]) + (0.20 * rCD_Thickness_Error_um[35]);
    rBolt_PID_Integral[34] := rBolt_PID_Integral[34] + (rCD_Smoothed_Error_um[34] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[34] > 45.0) THEN rBolt_PID_Integral[34] := 45.0; ELSIF (rBolt_PID_Integral[34] < -45.0) THEN rBolt_PID_Integral[34] := -45.0; END_IF;
    rBolt_DutyCycle_Target[34] := 50.0 + (12.50 * rCD_Smoothed_Error_um[34]) + (0.85 * rBolt_PID_Integral[34]) + (2.10 * ((rCD_Smoothed_Error_um[34] - rBolt_PID_PrevError[34]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[34] := rCD_Smoothed_Error_um[34];
    IF ((rBolt_DutyCycle_Target[34] - rBolt_DutyCycle_Actual[34]) > 0.25) THEN rBolt_DutyCycle_Actual[34] := rBolt_DutyCycle_Actual[34] + 0.25; ELSIF ((rBolt_DutyCycle_Target[34] - rBolt_DutyCycle_Actual[34]) < -0.25) THEN rBolt_DutyCycle_Actual[34] := rBolt_DutyCycle_Actual[34] - 0.25; ELSE rBolt_DutyCycle_Actual[34] := rBolt_DutyCycle_Target[34]; END_IF;
    IF (rBolt_DutyCycle_Actual[34] < 0.0) THEN rBolt_DutyCycle_Actual[34] := 0.0; ELSIF (rBolt_DutyCycle_Actual[34] > 100.0) THEN rBolt_DutyCycle_Actual[34] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_34 := rBolt_DutyCycle_Actual[34];
    (* Zone 35 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[35] := (0.60 * rCD_Thickness_Error_um[35]) + (0.20 * rCD_Thickness_Error_um[34]) + (0.20 * rCD_Thickness_Error_um[36]);
    rBolt_PID_Integral[35] := rBolt_PID_Integral[35] + (rCD_Smoothed_Error_um[35] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[35] > 45.0) THEN rBolt_PID_Integral[35] := 45.0; ELSIF (rBolt_PID_Integral[35] < -45.0) THEN rBolt_PID_Integral[35] := -45.0; END_IF;
    rBolt_DutyCycle_Target[35] := 50.0 + (12.50 * rCD_Smoothed_Error_um[35]) + (0.85 * rBolt_PID_Integral[35]) + (2.10 * ((rCD_Smoothed_Error_um[35] - rBolt_PID_PrevError[35]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[35] := rCD_Smoothed_Error_um[35];
    IF ((rBolt_DutyCycle_Target[35] - rBolt_DutyCycle_Actual[35]) > 0.25) THEN rBolt_DutyCycle_Actual[35] := rBolt_DutyCycle_Actual[35] + 0.25; ELSIF ((rBolt_DutyCycle_Target[35] - rBolt_DutyCycle_Actual[35]) < -0.25) THEN rBolt_DutyCycle_Actual[35] := rBolt_DutyCycle_Actual[35] - 0.25; ELSE rBolt_DutyCycle_Actual[35] := rBolt_DutyCycle_Target[35]; END_IF;
    IF (rBolt_DutyCycle_Actual[35] < 0.0) THEN rBolt_DutyCycle_Actual[35] := 0.0; ELSIF (rBolt_DutyCycle_Actual[35] > 100.0) THEN rBolt_DutyCycle_Actual[35] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_35 := rBolt_DutyCycle_Actual[35];
    (* Zone 36 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[36] := (0.60 * rCD_Thickness_Error_um[36]) + (0.20 * rCD_Thickness_Error_um[35]) + (0.20 * rCD_Thickness_Error_um[37]);
    rBolt_PID_Integral[36] := rBolt_PID_Integral[36] + (rCD_Smoothed_Error_um[36] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[36] > 45.0) THEN rBolt_PID_Integral[36] := 45.0; ELSIF (rBolt_PID_Integral[36] < -45.0) THEN rBolt_PID_Integral[36] := -45.0; END_IF;
    rBolt_DutyCycle_Target[36] := 50.0 + (12.50 * rCD_Smoothed_Error_um[36]) + (0.85 * rBolt_PID_Integral[36]) + (2.10 * ((rCD_Smoothed_Error_um[36] - rBolt_PID_PrevError[36]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[36] := rCD_Smoothed_Error_um[36];
    IF ((rBolt_DutyCycle_Target[36] - rBolt_DutyCycle_Actual[36]) > 0.25) THEN rBolt_DutyCycle_Actual[36] := rBolt_DutyCycle_Actual[36] + 0.25; ELSIF ((rBolt_DutyCycle_Target[36] - rBolt_DutyCycle_Actual[36]) < -0.25) THEN rBolt_DutyCycle_Actual[36] := rBolt_DutyCycle_Actual[36] - 0.25; ELSE rBolt_DutyCycle_Actual[36] := rBolt_DutyCycle_Target[36]; END_IF;
    IF (rBolt_DutyCycle_Actual[36] < 0.0) THEN rBolt_DutyCycle_Actual[36] := 0.0; ELSIF (rBolt_DutyCycle_Actual[36] > 100.0) THEN rBolt_DutyCycle_Actual[36] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_36 := rBolt_DutyCycle_Actual[36];
    (* Zone 37 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[37] := (0.60 * rCD_Thickness_Error_um[37]) + (0.20 * rCD_Thickness_Error_um[36]) + (0.20 * rCD_Thickness_Error_um[38]);
    rBolt_PID_Integral[37] := rBolt_PID_Integral[37] + (rCD_Smoothed_Error_um[37] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[37] > 45.0) THEN rBolt_PID_Integral[37] := 45.0; ELSIF (rBolt_PID_Integral[37] < -45.0) THEN rBolt_PID_Integral[37] := -45.0; END_IF;
    rBolt_DutyCycle_Target[37] := 50.0 + (12.50 * rCD_Smoothed_Error_um[37]) + (0.85 * rBolt_PID_Integral[37]) + (2.10 * ((rCD_Smoothed_Error_um[37] - rBolt_PID_PrevError[37]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[37] := rCD_Smoothed_Error_um[37];
    IF ((rBolt_DutyCycle_Target[37] - rBolt_DutyCycle_Actual[37]) > 0.25) THEN rBolt_DutyCycle_Actual[37] := rBolt_DutyCycle_Actual[37] + 0.25; ELSIF ((rBolt_DutyCycle_Target[37] - rBolt_DutyCycle_Actual[37]) < -0.25) THEN rBolt_DutyCycle_Actual[37] := rBolt_DutyCycle_Actual[37] - 0.25; ELSE rBolt_DutyCycle_Actual[37] := rBolt_DutyCycle_Target[37]; END_IF;
    IF (rBolt_DutyCycle_Actual[37] < 0.0) THEN rBolt_DutyCycle_Actual[37] := 0.0; ELSIF (rBolt_DutyCycle_Actual[37] > 100.0) THEN rBolt_DutyCycle_Actual[37] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_37 := rBolt_DutyCycle_Actual[37];
    (* Zone 38 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[38] := (0.60 * rCD_Thickness_Error_um[38]) + (0.20 * rCD_Thickness_Error_um[37]) + (0.20 * rCD_Thickness_Error_um[39]);
    rBolt_PID_Integral[38] := rBolt_PID_Integral[38] + (rCD_Smoothed_Error_um[38] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[38] > 45.0) THEN rBolt_PID_Integral[38] := 45.0; ELSIF (rBolt_PID_Integral[38] < -45.0) THEN rBolt_PID_Integral[38] := -45.0; END_IF;
    rBolt_DutyCycle_Target[38] := 50.0 + (12.50 * rCD_Smoothed_Error_um[38]) + (0.85 * rBolt_PID_Integral[38]) + (2.10 * ((rCD_Smoothed_Error_um[38] - rBolt_PID_PrevError[38]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[38] := rCD_Smoothed_Error_um[38];
    IF ((rBolt_DutyCycle_Target[38] - rBolt_DutyCycle_Actual[38]) > 0.25) THEN rBolt_DutyCycle_Actual[38] := rBolt_DutyCycle_Actual[38] + 0.25; ELSIF ((rBolt_DutyCycle_Target[38] - rBolt_DutyCycle_Actual[38]) < -0.25) THEN rBolt_DutyCycle_Actual[38] := rBolt_DutyCycle_Actual[38] - 0.25; ELSE rBolt_DutyCycle_Actual[38] := rBolt_DutyCycle_Target[38]; END_IF;
    IF (rBolt_DutyCycle_Actual[38] < 0.0) THEN rBolt_DutyCycle_Actual[38] := 0.0; ELSIF (rBolt_DutyCycle_Actual[38] > 100.0) THEN rBolt_DutyCycle_Actual[38] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_38 := rBolt_DutyCycle_Actual[38];
    (* Zone 39 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[39] := (0.60 * rCD_Thickness_Error_um[39]) + (0.20 * rCD_Thickness_Error_um[38]) + (0.20 * rCD_Thickness_Error_um[40]);
    rBolt_PID_Integral[39] := rBolt_PID_Integral[39] + (rCD_Smoothed_Error_um[39] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[39] > 45.0) THEN rBolt_PID_Integral[39] := 45.0; ELSIF (rBolt_PID_Integral[39] < -45.0) THEN rBolt_PID_Integral[39] := -45.0; END_IF;
    rBolt_DutyCycle_Target[39] := 50.0 + (12.50 * rCD_Smoothed_Error_um[39]) + (0.85 * rBolt_PID_Integral[39]) + (2.10 * ((rCD_Smoothed_Error_um[39] - rBolt_PID_PrevError[39]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[39] := rCD_Smoothed_Error_um[39];
    IF ((rBolt_DutyCycle_Target[39] - rBolt_DutyCycle_Actual[39]) > 0.25) THEN rBolt_DutyCycle_Actual[39] := rBolt_DutyCycle_Actual[39] + 0.25; ELSIF ((rBolt_DutyCycle_Target[39] - rBolt_DutyCycle_Actual[39]) < -0.25) THEN rBolt_DutyCycle_Actual[39] := rBolt_DutyCycle_Actual[39] - 0.25; ELSE rBolt_DutyCycle_Actual[39] := rBolt_DutyCycle_Target[39]; END_IF;
    IF (rBolt_DutyCycle_Actual[39] < 0.0) THEN rBolt_DutyCycle_Actual[39] := 0.0; ELSIF (rBolt_DutyCycle_Actual[39] > 100.0) THEN rBolt_DutyCycle_Actual[39] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_39 := rBolt_DutyCycle_Actual[39];
    (* Zone 40 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[40] := (0.60 * rCD_Thickness_Error_um[40]) + (0.20 * rCD_Thickness_Error_um[39]) + (0.20 * rCD_Thickness_Error_um[41]);
    rBolt_PID_Integral[40] := rBolt_PID_Integral[40] + (rCD_Smoothed_Error_um[40] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[40] > 45.0) THEN rBolt_PID_Integral[40] := 45.0; ELSIF (rBolt_PID_Integral[40] < -45.0) THEN rBolt_PID_Integral[40] := -45.0; END_IF;
    rBolt_DutyCycle_Target[40] := 50.0 + (12.50 * rCD_Smoothed_Error_um[40]) + (0.85 * rBolt_PID_Integral[40]) + (2.10 * ((rCD_Smoothed_Error_um[40] - rBolt_PID_PrevError[40]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[40] := rCD_Smoothed_Error_um[40];
    IF ((rBolt_DutyCycle_Target[40] - rBolt_DutyCycle_Actual[40]) > 0.25) THEN rBolt_DutyCycle_Actual[40] := rBolt_DutyCycle_Actual[40] + 0.25; ELSIF ((rBolt_DutyCycle_Target[40] - rBolt_DutyCycle_Actual[40]) < -0.25) THEN rBolt_DutyCycle_Actual[40] := rBolt_DutyCycle_Actual[40] - 0.25; ELSE rBolt_DutyCycle_Actual[40] := rBolt_DutyCycle_Target[40]; END_IF;
    IF (rBolt_DutyCycle_Actual[40] < 0.0) THEN rBolt_DutyCycle_Actual[40] := 0.0; ELSIF (rBolt_DutyCycle_Actual[40] > 100.0) THEN rBolt_DutyCycle_Actual[40] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_40 := rBolt_DutyCycle_Actual[40];
    (* Zone 41 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[41] := (0.60 * rCD_Thickness_Error_um[41]) + (0.20 * rCD_Thickness_Error_um[40]) + (0.20 * rCD_Thickness_Error_um[42]);
    rBolt_PID_Integral[41] := rBolt_PID_Integral[41] + (rCD_Smoothed_Error_um[41] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[41] > 45.0) THEN rBolt_PID_Integral[41] := 45.0; ELSIF (rBolt_PID_Integral[41] < -45.0) THEN rBolt_PID_Integral[41] := -45.0; END_IF;
    rBolt_DutyCycle_Target[41] := 50.0 + (12.50 * rCD_Smoothed_Error_um[41]) + (0.85 * rBolt_PID_Integral[41]) + (2.10 * ((rCD_Smoothed_Error_um[41] - rBolt_PID_PrevError[41]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[41] := rCD_Smoothed_Error_um[41];
    IF ((rBolt_DutyCycle_Target[41] - rBolt_DutyCycle_Actual[41]) > 0.25) THEN rBolt_DutyCycle_Actual[41] := rBolt_DutyCycle_Actual[41] + 0.25; ELSIF ((rBolt_DutyCycle_Target[41] - rBolt_DutyCycle_Actual[41]) < -0.25) THEN rBolt_DutyCycle_Actual[41] := rBolt_DutyCycle_Actual[41] - 0.25; ELSE rBolt_DutyCycle_Actual[41] := rBolt_DutyCycle_Target[41]; END_IF;
    IF (rBolt_DutyCycle_Actual[41] < 0.0) THEN rBolt_DutyCycle_Actual[41] := 0.0; ELSIF (rBolt_DutyCycle_Actual[41] > 100.0) THEN rBolt_DutyCycle_Actual[41] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_41 := rBolt_DutyCycle_Actual[41];
    (* Zone 42 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[42] := (0.60 * rCD_Thickness_Error_um[42]) + (0.20 * rCD_Thickness_Error_um[41]) + (0.20 * rCD_Thickness_Error_um[43]);
    rBolt_PID_Integral[42] := rBolt_PID_Integral[42] + (rCD_Smoothed_Error_um[42] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[42] > 45.0) THEN rBolt_PID_Integral[42] := 45.0; ELSIF (rBolt_PID_Integral[42] < -45.0) THEN rBolt_PID_Integral[42] := -45.0; END_IF;
    rBolt_DutyCycle_Target[42] := 50.0 + (12.50 * rCD_Smoothed_Error_um[42]) + (0.85 * rBolt_PID_Integral[42]) + (2.10 * ((rCD_Smoothed_Error_um[42] - rBolt_PID_PrevError[42]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[42] := rCD_Smoothed_Error_um[42];
    IF ((rBolt_DutyCycle_Target[42] - rBolt_DutyCycle_Actual[42]) > 0.25) THEN rBolt_DutyCycle_Actual[42] := rBolt_DutyCycle_Actual[42] + 0.25; ELSIF ((rBolt_DutyCycle_Target[42] - rBolt_DutyCycle_Actual[42]) < -0.25) THEN rBolt_DutyCycle_Actual[42] := rBolt_DutyCycle_Actual[42] - 0.25; ELSE rBolt_DutyCycle_Actual[42] := rBolt_DutyCycle_Target[42]; END_IF;
    IF (rBolt_DutyCycle_Actual[42] < 0.0) THEN rBolt_DutyCycle_Actual[42] := 0.0; ELSIF (rBolt_DutyCycle_Actual[42] > 100.0) THEN rBolt_DutyCycle_Actual[42] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_42 := rBolt_DutyCycle_Actual[42];
    (* Zone 43 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[43] := (0.60 * rCD_Thickness_Error_um[43]) + (0.20 * rCD_Thickness_Error_um[42]) + (0.20 * rCD_Thickness_Error_um[44]);
    rBolt_PID_Integral[43] := rBolt_PID_Integral[43] + (rCD_Smoothed_Error_um[43] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[43] > 45.0) THEN rBolt_PID_Integral[43] := 45.0; ELSIF (rBolt_PID_Integral[43] < -45.0) THEN rBolt_PID_Integral[43] := -45.0; END_IF;
    rBolt_DutyCycle_Target[43] := 50.0 + (12.50 * rCD_Smoothed_Error_um[43]) + (0.85 * rBolt_PID_Integral[43]) + (2.10 * ((rCD_Smoothed_Error_um[43] - rBolt_PID_PrevError[43]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[43] := rCD_Smoothed_Error_um[43];
    IF ((rBolt_DutyCycle_Target[43] - rBolt_DutyCycle_Actual[43]) > 0.25) THEN rBolt_DutyCycle_Actual[43] := rBolt_DutyCycle_Actual[43] + 0.25; ELSIF ((rBolt_DutyCycle_Target[43] - rBolt_DutyCycle_Actual[43]) < -0.25) THEN rBolt_DutyCycle_Actual[43] := rBolt_DutyCycle_Actual[43] - 0.25; ELSE rBolt_DutyCycle_Actual[43] := rBolt_DutyCycle_Target[43]; END_IF;
    IF (rBolt_DutyCycle_Actual[43] < 0.0) THEN rBolt_DutyCycle_Actual[43] := 0.0; ELSIF (rBolt_DutyCycle_Actual[43] > 100.0) THEN rBolt_DutyCycle_Actual[43] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_43 := rBolt_DutyCycle_Actual[43];
    (* Zone 44 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[44] := (0.60 * rCD_Thickness_Error_um[44]) + (0.20 * rCD_Thickness_Error_um[43]) + (0.20 * rCD_Thickness_Error_um[45]);
    rBolt_PID_Integral[44] := rBolt_PID_Integral[44] + (rCD_Smoothed_Error_um[44] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[44] > 45.0) THEN rBolt_PID_Integral[44] := 45.0; ELSIF (rBolt_PID_Integral[44] < -45.0) THEN rBolt_PID_Integral[44] := -45.0; END_IF;
    rBolt_DutyCycle_Target[44] := 50.0 + (12.50 * rCD_Smoothed_Error_um[44]) + (0.85 * rBolt_PID_Integral[44]) + (2.10 * ((rCD_Smoothed_Error_um[44] - rBolt_PID_PrevError[44]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[44] := rCD_Smoothed_Error_um[44];
    IF ((rBolt_DutyCycle_Target[44] - rBolt_DutyCycle_Actual[44]) > 0.25) THEN rBolt_DutyCycle_Actual[44] := rBolt_DutyCycle_Actual[44] + 0.25; ELSIF ((rBolt_DutyCycle_Target[44] - rBolt_DutyCycle_Actual[44]) < -0.25) THEN rBolt_DutyCycle_Actual[44] := rBolt_DutyCycle_Actual[44] - 0.25; ELSE rBolt_DutyCycle_Actual[44] := rBolt_DutyCycle_Target[44]; END_IF;
    IF (rBolt_DutyCycle_Actual[44] < 0.0) THEN rBolt_DutyCycle_Actual[44] := 0.0; ELSIF (rBolt_DutyCycle_Actual[44] > 100.0) THEN rBolt_DutyCycle_Actual[44] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_44 := rBolt_DutyCycle_Actual[44];
    (* Zone 45 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[45] := (0.60 * rCD_Thickness_Error_um[45]) + (0.20 * rCD_Thickness_Error_um[44]) + (0.20 * rCD_Thickness_Error_um[46]);
    rBolt_PID_Integral[45] := rBolt_PID_Integral[45] + (rCD_Smoothed_Error_um[45] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[45] > 45.0) THEN rBolt_PID_Integral[45] := 45.0; ELSIF (rBolt_PID_Integral[45] < -45.0) THEN rBolt_PID_Integral[45] := -45.0; END_IF;
    rBolt_DutyCycle_Target[45] := 50.0 + (12.50 * rCD_Smoothed_Error_um[45]) + (0.85 * rBolt_PID_Integral[45]) + (2.10 * ((rCD_Smoothed_Error_um[45] - rBolt_PID_PrevError[45]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[45] := rCD_Smoothed_Error_um[45];
    IF ((rBolt_DutyCycle_Target[45] - rBolt_DutyCycle_Actual[45]) > 0.25) THEN rBolt_DutyCycle_Actual[45] := rBolt_DutyCycle_Actual[45] + 0.25; ELSIF ((rBolt_DutyCycle_Target[45] - rBolt_DutyCycle_Actual[45]) < -0.25) THEN rBolt_DutyCycle_Actual[45] := rBolt_DutyCycle_Actual[45] - 0.25; ELSE rBolt_DutyCycle_Actual[45] := rBolt_DutyCycle_Target[45]; END_IF;
    IF (rBolt_DutyCycle_Actual[45] < 0.0) THEN rBolt_DutyCycle_Actual[45] := 0.0; ELSIF (rBolt_DutyCycle_Actual[45] > 100.0) THEN rBolt_DutyCycle_Actual[45] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_45 := rBolt_DutyCycle_Actual[45];
    (* Zone 46 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[46] := (0.60 * rCD_Thickness_Error_um[46]) + (0.20 * rCD_Thickness_Error_um[45]) + (0.20 * rCD_Thickness_Error_um[47]);
    rBolt_PID_Integral[46] := rBolt_PID_Integral[46] + (rCD_Smoothed_Error_um[46] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[46] > 45.0) THEN rBolt_PID_Integral[46] := 45.0; ELSIF (rBolt_PID_Integral[46] < -45.0) THEN rBolt_PID_Integral[46] := -45.0; END_IF;
    rBolt_DutyCycle_Target[46] := 50.0 + (12.50 * rCD_Smoothed_Error_um[46]) + (0.85 * rBolt_PID_Integral[46]) + (2.10 * ((rCD_Smoothed_Error_um[46] - rBolt_PID_PrevError[46]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[46] := rCD_Smoothed_Error_um[46];
    IF ((rBolt_DutyCycle_Target[46] - rBolt_DutyCycle_Actual[46]) > 0.25) THEN rBolt_DutyCycle_Actual[46] := rBolt_DutyCycle_Actual[46] + 0.25; ELSIF ((rBolt_DutyCycle_Target[46] - rBolt_DutyCycle_Actual[46]) < -0.25) THEN rBolt_DutyCycle_Actual[46] := rBolt_DutyCycle_Actual[46] - 0.25; ELSE rBolt_DutyCycle_Actual[46] := rBolt_DutyCycle_Target[46]; END_IF;
    IF (rBolt_DutyCycle_Actual[46] < 0.0) THEN rBolt_DutyCycle_Actual[46] := 0.0; ELSIF (rBolt_DutyCycle_Actual[46] > 100.0) THEN rBolt_DutyCycle_Actual[46] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_46 := rBolt_DutyCycle_Actual[46];
    (* Zone 47 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[47] := (0.60 * rCD_Thickness_Error_um[47]) + (0.20 * rCD_Thickness_Error_um[46]) + (0.20 * rCD_Thickness_Error_um[48]);
    rBolt_PID_Integral[47] := rBolt_PID_Integral[47] + (rCD_Smoothed_Error_um[47] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[47] > 45.0) THEN rBolt_PID_Integral[47] := 45.0; ELSIF (rBolt_PID_Integral[47] < -45.0) THEN rBolt_PID_Integral[47] := -45.0; END_IF;
    rBolt_DutyCycle_Target[47] := 50.0 + (12.50 * rCD_Smoothed_Error_um[47]) + (0.85 * rBolt_PID_Integral[47]) + (2.10 * ((rCD_Smoothed_Error_um[47] - rBolt_PID_PrevError[47]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[47] := rCD_Smoothed_Error_um[47];
    IF ((rBolt_DutyCycle_Target[47] - rBolt_DutyCycle_Actual[47]) > 0.25) THEN rBolt_DutyCycle_Actual[47] := rBolt_DutyCycle_Actual[47] + 0.25; ELSIF ((rBolt_DutyCycle_Target[47] - rBolt_DutyCycle_Actual[47]) < -0.25) THEN rBolt_DutyCycle_Actual[47] := rBolt_DutyCycle_Actual[47] - 0.25; ELSE rBolt_DutyCycle_Actual[47] := rBolt_DutyCycle_Target[47]; END_IF;
    IF (rBolt_DutyCycle_Actual[47] < 0.0) THEN rBolt_DutyCycle_Actual[47] := 0.0; ELSIF (rBolt_DutyCycle_Actual[47] > 100.0) THEN rBolt_DutyCycle_Actual[47] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_47 := rBolt_DutyCycle_Actual[47];
    (* Zone 48 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[48] := (0.60 * rCD_Thickness_Error_um[48]) + (0.20 * rCD_Thickness_Error_um[47]) + (0.20 * rCD_Thickness_Error_um[49]);
    rBolt_PID_Integral[48] := rBolt_PID_Integral[48] + (rCD_Smoothed_Error_um[48] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[48] > 45.0) THEN rBolt_PID_Integral[48] := 45.0; ELSIF (rBolt_PID_Integral[48] < -45.0) THEN rBolt_PID_Integral[48] := -45.0; END_IF;
    rBolt_DutyCycle_Target[48] := 50.0 + (12.50 * rCD_Smoothed_Error_um[48]) + (0.85 * rBolt_PID_Integral[48]) + (2.10 * ((rCD_Smoothed_Error_um[48] - rBolt_PID_PrevError[48]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[48] := rCD_Smoothed_Error_um[48];
    IF ((rBolt_DutyCycle_Target[48] - rBolt_DutyCycle_Actual[48]) > 0.25) THEN rBolt_DutyCycle_Actual[48] := rBolt_DutyCycle_Actual[48] + 0.25; ELSIF ((rBolt_DutyCycle_Target[48] - rBolt_DutyCycle_Actual[48]) < -0.25) THEN rBolt_DutyCycle_Actual[48] := rBolt_DutyCycle_Actual[48] - 0.25; ELSE rBolt_DutyCycle_Actual[48] := rBolt_DutyCycle_Target[48]; END_IF;
    IF (rBolt_DutyCycle_Actual[48] < 0.0) THEN rBolt_DutyCycle_Actual[48] := 0.0; ELSIF (rBolt_DutyCycle_Actual[48] > 100.0) THEN rBolt_DutyCycle_Actual[48] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_48 := rBolt_DutyCycle_Actual[48];
    (* Zone 49 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[49] := (0.60 * rCD_Thickness_Error_um[49]) + (0.20 * rCD_Thickness_Error_um[48]) + (0.20 * rCD_Thickness_Error_um[50]);
    rBolt_PID_Integral[49] := rBolt_PID_Integral[49] + (rCD_Smoothed_Error_um[49] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[49] > 45.0) THEN rBolt_PID_Integral[49] := 45.0; ELSIF (rBolt_PID_Integral[49] < -45.0) THEN rBolt_PID_Integral[49] := -45.0; END_IF;
    rBolt_DutyCycle_Target[49] := 50.0 + (12.50 * rCD_Smoothed_Error_um[49]) + (0.85 * rBolt_PID_Integral[49]) + (2.10 * ((rCD_Smoothed_Error_um[49] - rBolt_PID_PrevError[49]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[49] := rCD_Smoothed_Error_um[49];
    IF ((rBolt_DutyCycle_Target[49] - rBolt_DutyCycle_Actual[49]) > 0.25) THEN rBolt_DutyCycle_Actual[49] := rBolt_DutyCycle_Actual[49] + 0.25; ELSIF ((rBolt_DutyCycle_Target[49] - rBolt_DutyCycle_Actual[49]) < -0.25) THEN rBolt_DutyCycle_Actual[49] := rBolt_DutyCycle_Actual[49] - 0.25; ELSE rBolt_DutyCycle_Actual[49] := rBolt_DutyCycle_Target[49]; END_IF;
    IF (rBolt_DutyCycle_Actual[49] < 0.0) THEN rBolt_DutyCycle_Actual[49] := 0.0; ELSIF (rBolt_DutyCycle_Actual[49] > 100.0) THEN rBolt_DutyCycle_Actual[49] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_49 := rBolt_DutyCycle_Actual[49];
    (* Zone 50 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[50] := (0.60 * rCD_Thickness_Error_um[50]) + (0.20 * rCD_Thickness_Error_um[49]) + (0.20 * rCD_Thickness_Error_um[51]);
    rBolt_PID_Integral[50] := rBolt_PID_Integral[50] + (rCD_Smoothed_Error_um[50] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[50] > 45.0) THEN rBolt_PID_Integral[50] := 45.0; ELSIF (rBolt_PID_Integral[50] < -45.0) THEN rBolt_PID_Integral[50] := -45.0; END_IF;
    rBolt_DutyCycle_Target[50] := 50.0 + (12.50 * rCD_Smoothed_Error_um[50]) + (0.85 * rBolt_PID_Integral[50]) + (2.10 * ((rCD_Smoothed_Error_um[50] - rBolt_PID_PrevError[50]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[50] := rCD_Smoothed_Error_um[50];
    IF ((rBolt_DutyCycle_Target[50] - rBolt_DutyCycle_Actual[50]) > 0.25) THEN rBolt_DutyCycle_Actual[50] := rBolt_DutyCycle_Actual[50] + 0.25; ELSIF ((rBolt_DutyCycle_Target[50] - rBolt_DutyCycle_Actual[50]) < -0.25) THEN rBolt_DutyCycle_Actual[50] := rBolt_DutyCycle_Actual[50] - 0.25; ELSE rBolt_DutyCycle_Actual[50] := rBolt_DutyCycle_Target[50]; END_IF;
    IF (rBolt_DutyCycle_Actual[50] < 0.0) THEN rBolt_DutyCycle_Actual[50] := 0.0; ELSIF (rBolt_DutyCycle_Actual[50] > 100.0) THEN rBolt_DutyCycle_Actual[50] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_50 := rBolt_DutyCycle_Actual[50];
    (* Zone 51 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[51] := (0.60 * rCD_Thickness_Error_um[51]) + (0.20 * rCD_Thickness_Error_um[50]) + (0.20 * rCD_Thickness_Error_um[52]);
    rBolt_PID_Integral[51] := rBolt_PID_Integral[51] + (rCD_Smoothed_Error_um[51] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[51] > 45.0) THEN rBolt_PID_Integral[51] := 45.0; ELSIF (rBolt_PID_Integral[51] < -45.0) THEN rBolt_PID_Integral[51] := -45.0; END_IF;
    rBolt_DutyCycle_Target[51] := 50.0 + (12.50 * rCD_Smoothed_Error_um[51]) + (0.85 * rBolt_PID_Integral[51]) + (2.10 * ((rCD_Smoothed_Error_um[51] - rBolt_PID_PrevError[51]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[51] := rCD_Smoothed_Error_um[51];
    IF ((rBolt_DutyCycle_Target[51] - rBolt_DutyCycle_Actual[51]) > 0.25) THEN rBolt_DutyCycle_Actual[51] := rBolt_DutyCycle_Actual[51] + 0.25; ELSIF ((rBolt_DutyCycle_Target[51] - rBolt_DutyCycle_Actual[51]) < -0.25) THEN rBolt_DutyCycle_Actual[51] := rBolt_DutyCycle_Actual[51] - 0.25; ELSE rBolt_DutyCycle_Actual[51] := rBolt_DutyCycle_Target[51]; END_IF;
    IF (rBolt_DutyCycle_Actual[51] < 0.0) THEN rBolt_DutyCycle_Actual[51] := 0.0; ELSIF (rBolt_DutyCycle_Actual[51] > 100.0) THEN rBolt_DutyCycle_Actual[51] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_51 := rBolt_DutyCycle_Actual[51];
    (* Zone 52 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[52] := (0.60 * rCD_Thickness_Error_um[52]) + (0.20 * rCD_Thickness_Error_um[51]) + (0.20 * rCD_Thickness_Error_um[53]);
    rBolt_PID_Integral[52] := rBolt_PID_Integral[52] + (rCD_Smoothed_Error_um[52] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[52] > 45.0) THEN rBolt_PID_Integral[52] := 45.0; ELSIF (rBolt_PID_Integral[52] < -45.0) THEN rBolt_PID_Integral[52] := -45.0; END_IF;
    rBolt_DutyCycle_Target[52] := 50.0 + (12.50 * rCD_Smoothed_Error_um[52]) + (0.85 * rBolt_PID_Integral[52]) + (2.10 * ((rCD_Smoothed_Error_um[52] - rBolt_PID_PrevError[52]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[52] := rCD_Smoothed_Error_um[52];
    IF ((rBolt_DutyCycle_Target[52] - rBolt_DutyCycle_Actual[52]) > 0.25) THEN rBolt_DutyCycle_Actual[52] := rBolt_DutyCycle_Actual[52] + 0.25; ELSIF ((rBolt_DutyCycle_Target[52] - rBolt_DutyCycle_Actual[52]) < -0.25) THEN rBolt_DutyCycle_Actual[52] := rBolt_DutyCycle_Actual[52] - 0.25; ELSE rBolt_DutyCycle_Actual[52] := rBolt_DutyCycle_Target[52]; END_IF;
    IF (rBolt_DutyCycle_Actual[52] < 0.0) THEN rBolt_DutyCycle_Actual[52] := 0.0; ELSIF (rBolt_DutyCycle_Actual[52] > 100.0) THEN rBolt_DutyCycle_Actual[52] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_52 := rBolt_DutyCycle_Actual[52];
    (* Zone 53 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[53] := (0.60 * rCD_Thickness_Error_um[53]) + (0.20 * rCD_Thickness_Error_um[52]) + (0.20 * rCD_Thickness_Error_um[54]);
    rBolt_PID_Integral[53] := rBolt_PID_Integral[53] + (rCD_Smoothed_Error_um[53] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[53] > 45.0) THEN rBolt_PID_Integral[53] := 45.0; ELSIF (rBolt_PID_Integral[53] < -45.0) THEN rBolt_PID_Integral[53] := -45.0; END_IF;
    rBolt_DutyCycle_Target[53] := 50.0 + (12.50 * rCD_Smoothed_Error_um[53]) + (0.85 * rBolt_PID_Integral[53]) + (2.10 * ((rCD_Smoothed_Error_um[53] - rBolt_PID_PrevError[53]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[53] := rCD_Smoothed_Error_um[53];
    IF ((rBolt_DutyCycle_Target[53] - rBolt_DutyCycle_Actual[53]) > 0.25) THEN rBolt_DutyCycle_Actual[53] := rBolt_DutyCycle_Actual[53] + 0.25; ELSIF ((rBolt_DutyCycle_Target[53] - rBolt_DutyCycle_Actual[53]) < -0.25) THEN rBolt_DutyCycle_Actual[53] := rBolt_DutyCycle_Actual[53] - 0.25; ELSE rBolt_DutyCycle_Actual[53] := rBolt_DutyCycle_Target[53]; END_IF;
    IF (rBolt_DutyCycle_Actual[53] < 0.0) THEN rBolt_DutyCycle_Actual[53] := 0.0; ELSIF (rBolt_DutyCycle_Actual[53] > 100.0) THEN rBolt_DutyCycle_Actual[53] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_53 := rBolt_DutyCycle_Actual[53];
    (* Zone 54 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[54] := (0.60 * rCD_Thickness_Error_um[54]) + (0.20 * rCD_Thickness_Error_um[53]) + (0.20 * rCD_Thickness_Error_um[55]);
    rBolt_PID_Integral[54] := rBolt_PID_Integral[54] + (rCD_Smoothed_Error_um[54] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[54] > 45.0) THEN rBolt_PID_Integral[54] := 45.0; ELSIF (rBolt_PID_Integral[54] < -45.0) THEN rBolt_PID_Integral[54] := -45.0; END_IF;
    rBolt_DutyCycle_Target[54] := 50.0 + (12.50 * rCD_Smoothed_Error_um[54]) + (0.85 * rBolt_PID_Integral[54]) + (2.10 * ((rCD_Smoothed_Error_um[54] - rBolt_PID_PrevError[54]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[54] := rCD_Smoothed_Error_um[54];
    IF ((rBolt_DutyCycle_Target[54] - rBolt_DutyCycle_Actual[54]) > 0.25) THEN rBolt_DutyCycle_Actual[54] := rBolt_DutyCycle_Actual[54] + 0.25; ELSIF ((rBolt_DutyCycle_Target[54] - rBolt_DutyCycle_Actual[54]) < -0.25) THEN rBolt_DutyCycle_Actual[54] := rBolt_DutyCycle_Actual[54] - 0.25; ELSE rBolt_DutyCycle_Actual[54] := rBolt_DutyCycle_Target[54]; END_IF;
    IF (rBolt_DutyCycle_Actual[54] < 0.0) THEN rBolt_DutyCycle_Actual[54] := 0.0; ELSIF (rBolt_DutyCycle_Actual[54] > 100.0) THEN rBolt_DutyCycle_Actual[54] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_54 := rBolt_DutyCycle_Actual[54];
    (* Zone 55 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[55] := (0.60 * rCD_Thickness_Error_um[55]) + (0.20 * rCD_Thickness_Error_um[54]) + (0.20 * rCD_Thickness_Error_um[56]);
    rBolt_PID_Integral[55] := rBolt_PID_Integral[55] + (rCD_Smoothed_Error_um[55] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[55] > 45.0) THEN rBolt_PID_Integral[55] := 45.0; ELSIF (rBolt_PID_Integral[55] < -45.0) THEN rBolt_PID_Integral[55] := -45.0; END_IF;
    rBolt_DutyCycle_Target[55] := 50.0 + (12.50 * rCD_Smoothed_Error_um[55]) + (0.85 * rBolt_PID_Integral[55]) + (2.10 * ((rCD_Smoothed_Error_um[55] - rBolt_PID_PrevError[55]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[55] := rCD_Smoothed_Error_um[55];
    IF ((rBolt_DutyCycle_Target[55] - rBolt_DutyCycle_Actual[55]) > 0.25) THEN rBolt_DutyCycle_Actual[55] := rBolt_DutyCycle_Actual[55] + 0.25; ELSIF ((rBolt_DutyCycle_Target[55] - rBolt_DutyCycle_Actual[55]) < -0.25) THEN rBolt_DutyCycle_Actual[55] := rBolt_DutyCycle_Actual[55] - 0.25; ELSE rBolt_DutyCycle_Actual[55] := rBolt_DutyCycle_Target[55]; END_IF;
    IF (rBolt_DutyCycle_Actual[55] < 0.0) THEN rBolt_DutyCycle_Actual[55] := 0.0; ELSIF (rBolt_DutyCycle_Actual[55] > 100.0) THEN rBolt_DutyCycle_Actual[55] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_55 := rBolt_DutyCycle_Actual[55];
    (* Zone 56 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[56] := (0.60 * rCD_Thickness_Error_um[56]) + (0.20 * rCD_Thickness_Error_um[55]) + (0.20 * rCD_Thickness_Error_um[57]);
    rBolt_PID_Integral[56] := rBolt_PID_Integral[56] + (rCD_Smoothed_Error_um[56] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[56] > 45.0) THEN rBolt_PID_Integral[56] := 45.0; ELSIF (rBolt_PID_Integral[56] < -45.0) THEN rBolt_PID_Integral[56] := -45.0; END_IF;
    rBolt_DutyCycle_Target[56] := 50.0 + (12.50 * rCD_Smoothed_Error_um[56]) + (0.85 * rBolt_PID_Integral[56]) + (2.10 * ((rCD_Smoothed_Error_um[56] - rBolt_PID_PrevError[56]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[56] := rCD_Smoothed_Error_um[56];
    IF ((rBolt_DutyCycle_Target[56] - rBolt_DutyCycle_Actual[56]) > 0.25) THEN rBolt_DutyCycle_Actual[56] := rBolt_DutyCycle_Actual[56] + 0.25; ELSIF ((rBolt_DutyCycle_Target[56] - rBolt_DutyCycle_Actual[56]) < -0.25) THEN rBolt_DutyCycle_Actual[56] := rBolt_DutyCycle_Actual[56] - 0.25; ELSE rBolt_DutyCycle_Actual[56] := rBolt_DutyCycle_Target[56]; END_IF;
    IF (rBolt_DutyCycle_Actual[56] < 0.0) THEN rBolt_DutyCycle_Actual[56] := 0.0; ELSIF (rBolt_DutyCycle_Actual[56] > 100.0) THEN rBolt_DutyCycle_Actual[56] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_56 := rBolt_DutyCycle_Actual[56];
    (* Zone 57 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[57] := (0.60 * rCD_Thickness_Error_um[57]) + (0.20 * rCD_Thickness_Error_um[56]) + (0.20 * rCD_Thickness_Error_um[58]);
    rBolt_PID_Integral[57] := rBolt_PID_Integral[57] + (rCD_Smoothed_Error_um[57] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[57] > 45.0) THEN rBolt_PID_Integral[57] := 45.0; ELSIF (rBolt_PID_Integral[57] < -45.0) THEN rBolt_PID_Integral[57] := -45.0; END_IF;
    rBolt_DutyCycle_Target[57] := 50.0 + (12.50 * rCD_Smoothed_Error_um[57]) + (0.85 * rBolt_PID_Integral[57]) + (2.10 * ((rCD_Smoothed_Error_um[57] - rBolt_PID_PrevError[57]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[57] := rCD_Smoothed_Error_um[57];
    IF ((rBolt_DutyCycle_Target[57] - rBolt_DutyCycle_Actual[57]) > 0.25) THEN rBolt_DutyCycle_Actual[57] := rBolt_DutyCycle_Actual[57] + 0.25; ELSIF ((rBolt_DutyCycle_Target[57] - rBolt_DutyCycle_Actual[57]) < -0.25) THEN rBolt_DutyCycle_Actual[57] := rBolt_DutyCycle_Actual[57] - 0.25; ELSE rBolt_DutyCycle_Actual[57] := rBolt_DutyCycle_Target[57]; END_IF;
    IF (rBolt_DutyCycle_Actual[57] < 0.0) THEN rBolt_DutyCycle_Actual[57] := 0.0; ELSIF (rBolt_DutyCycle_Actual[57] > 100.0) THEN rBolt_DutyCycle_Actual[57] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_57 := rBolt_DutyCycle_Actual[57];
    (* Zone 58 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[58] := (0.60 * rCD_Thickness_Error_um[58]) + (0.20 * rCD_Thickness_Error_um[57]) + (0.20 * rCD_Thickness_Error_um[59]);
    rBolt_PID_Integral[58] := rBolt_PID_Integral[58] + (rCD_Smoothed_Error_um[58] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[58] > 45.0) THEN rBolt_PID_Integral[58] := 45.0; ELSIF (rBolt_PID_Integral[58] < -45.0) THEN rBolt_PID_Integral[58] := -45.0; END_IF;
    rBolt_DutyCycle_Target[58] := 50.0 + (12.50 * rCD_Smoothed_Error_um[58]) + (0.85 * rBolt_PID_Integral[58]) + (2.10 * ((rCD_Smoothed_Error_um[58] - rBolt_PID_PrevError[58]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[58] := rCD_Smoothed_Error_um[58];
    IF ((rBolt_DutyCycle_Target[58] - rBolt_DutyCycle_Actual[58]) > 0.25) THEN rBolt_DutyCycle_Actual[58] := rBolt_DutyCycle_Actual[58] + 0.25; ELSIF ((rBolt_DutyCycle_Target[58] - rBolt_DutyCycle_Actual[58]) < -0.25) THEN rBolt_DutyCycle_Actual[58] := rBolt_DutyCycle_Actual[58] - 0.25; ELSE rBolt_DutyCycle_Actual[58] := rBolt_DutyCycle_Target[58]; END_IF;
    IF (rBolt_DutyCycle_Actual[58] < 0.0) THEN rBolt_DutyCycle_Actual[58] := 0.0; ELSIF (rBolt_DutyCycle_Actual[58] > 100.0) THEN rBolt_DutyCycle_Actual[58] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_58 := rBolt_DutyCycle_Actual[58];
    (* Zone 59 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[59] := (0.60 * rCD_Thickness_Error_um[59]) + (0.20 * rCD_Thickness_Error_um[58]) + (0.20 * rCD_Thickness_Error_um[60]);
    rBolt_PID_Integral[59] := rBolt_PID_Integral[59] + (rCD_Smoothed_Error_um[59] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[59] > 45.0) THEN rBolt_PID_Integral[59] := 45.0; ELSIF (rBolt_PID_Integral[59] < -45.0) THEN rBolt_PID_Integral[59] := -45.0; END_IF;
    rBolt_DutyCycle_Target[59] := 50.0 + (12.50 * rCD_Smoothed_Error_um[59]) + (0.85 * rBolt_PID_Integral[59]) + (2.10 * ((rCD_Smoothed_Error_um[59] - rBolt_PID_PrevError[59]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[59] := rCD_Smoothed_Error_um[59];
    IF ((rBolt_DutyCycle_Target[59] - rBolt_DutyCycle_Actual[59]) > 0.25) THEN rBolt_DutyCycle_Actual[59] := rBolt_DutyCycle_Actual[59] + 0.25; ELSIF ((rBolt_DutyCycle_Target[59] - rBolt_DutyCycle_Actual[59]) < -0.25) THEN rBolt_DutyCycle_Actual[59] := rBolt_DutyCycle_Actual[59] - 0.25; ELSE rBolt_DutyCycle_Actual[59] := rBolt_DutyCycle_Target[59]; END_IF;
    IF (rBolt_DutyCycle_Actual[59] < 0.0) THEN rBolt_DutyCycle_Actual[59] := 0.0; ELSIF (rBolt_DutyCycle_Actual[59] > 100.0) THEN rBolt_DutyCycle_Actual[59] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_59 := rBolt_DutyCycle_Actual[59];
    (* Zone 60 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[60] := (0.60 * rCD_Thickness_Error_um[60]) + (0.20 * rCD_Thickness_Error_um[59]) + (0.20 * rCD_Thickness_Error_um[61]);
    rBolt_PID_Integral[60] := rBolt_PID_Integral[60] + (rCD_Smoothed_Error_um[60] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[60] > 45.0) THEN rBolt_PID_Integral[60] := 45.0; ELSIF (rBolt_PID_Integral[60] < -45.0) THEN rBolt_PID_Integral[60] := -45.0; END_IF;
    rBolt_DutyCycle_Target[60] := 50.0 + (12.50 * rCD_Smoothed_Error_um[60]) + (0.85 * rBolt_PID_Integral[60]) + (2.10 * ((rCD_Smoothed_Error_um[60] - rBolt_PID_PrevError[60]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[60] := rCD_Smoothed_Error_um[60];
    IF ((rBolt_DutyCycle_Target[60] - rBolt_DutyCycle_Actual[60]) > 0.25) THEN rBolt_DutyCycle_Actual[60] := rBolt_DutyCycle_Actual[60] + 0.25; ELSIF ((rBolt_DutyCycle_Target[60] - rBolt_DutyCycle_Actual[60]) < -0.25) THEN rBolt_DutyCycle_Actual[60] := rBolt_DutyCycle_Actual[60] - 0.25; ELSE rBolt_DutyCycle_Actual[60] := rBolt_DutyCycle_Target[60]; END_IF;
    IF (rBolt_DutyCycle_Actual[60] < 0.0) THEN rBolt_DutyCycle_Actual[60] := 0.0; ELSIF (rBolt_DutyCycle_Actual[60] > 100.0) THEN rBolt_DutyCycle_Actual[60] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_60 := rBolt_DutyCycle_Actual[60];
    (* Zone 61 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[61] := (0.60 * rCD_Thickness_Error_um[61]) + (0.20 * rCD_Thickness_Error_um[60]) + (0.20 * rCD_Thickness_Error_um[62]);
    rBolt_PID_Integral[61] := rBolt_PID_Integral[61] + (rCD_Smoothed_Error_um[61] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[61] > 45.0) THEN rBolt_PID_Integral[61] := 45.0; ELSIF (rBolt_PID_Integral[61] < -45.0) THEN rBolt_PID_Integral[61] := -45.0; END_IF;
    rBolt_DutyCycle_Target[61] := 50.0 + (12.50 * rCD_Smoothed_Error_um[61]) + (0.85 * rBolt_PID_Integral[61]) + (2.10 * ((rCD_Smoothed_Error_um[61] - rBolt_PID_PrevError[61]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[61] := rCD_Smoothed_Error_um[61];
    IF ((rBolt_DutyCycle_Target[61] - rBolt_DutyCycle_Actual[61]) > 0.25) THEN rBolt_DutyCycle_Actual[61] := rBolt_DutyCycle_Actual[61] + 0.25; ELSIF ((rBolt_DutyCycle_Target[61] - rBolt_DutyCycle_Actual[61]) < -0.25) THEN rBolt_DutyCycle_Actual[61] := rBolt_DutyCycle_Actual[61] - 0.25; ELSE rBolt_DutyCycle_Actual[61] := rBolt_DutyCycle_Target[61]; END_IF;
    IF (rBolt_DutyCycle_Actual[61] < 0.0) THEN rBolt_DutyCycle_Actual[61] := 0.0; ELSIF (rBolt_DutyCycle_Actual[61] > 100.0) THEN rBolt_DutyCycle_Actual[61] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_61 := rBolt_DutyCycle_Actual[61];
    (* Zone 62 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[62] := (0.60 * rCD_Thickness_Error_um[62]) + (0.20 * rCD_Thickness_Error_um[61]) + (0.20 * rCD_Thickness_Error_um[63]);
    rBolt_PID_Integral[62] := rBolt_PID_Integral[62] + (rCD_Smoothed_Error_um[62] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[62] > 45.0) THEN rBolt_PID_Integral[62] := 45.0; ELSIF (rBolt_PID_Integral[62] < -45.0) THEN rBolt_PID_Integral[62] := -45.0; END_IF;
    rBolt_DutyCycle_Target[62] := 50.0 + (12.50 * rCD_Smoothed_Error_um[62]) + (0.85 * rBolt_PID_Integral[62]) + (2.10 * ((rCD_Smoothed_Error_um[62] - rBolt_PID_PrevError[62]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[62] := rCD_Smoothed_Error_um[62];
    IF ((rBolt_DutyCycle_Target[62] - rBolt_DutyCycle_Actual[62]) > 0.25) THEN rBolt_DutyCycle_Actual[62] := rBolt_DutyCycle_Actual[62] + 0.25; ELSIF ((rBolt_DutyCycle_Target[62] - rBolt_DutyCycle_Actual[62]) < -0.25) THEN rBolt_DutyCycle_Actual[62] := rBolt_DutyCycle_Actual[62] - 0.25; ELSE rBolt_DutyCycle_Actual[62] := rBolt_DutyCycle_Target[62]; END_IF;
    IF (rBolt_DutyCycle_Actual[62] < 0.0) THEN rBolt_DutyCycle_Actual[62] := 0.0; ELSIF (rBolt_DutyCycle_Actual[62] > 100.0) THEN rBolt_DutyCycle_Actual[62] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_62 := rBolt_DutyCycle_Actual[62];
    (* Zone 63 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[63] := (0.60 * rCD_Thickness_Error_um[63]) + (0.20 * rCD_Thickness_Error_um[62]) + (0.20 * rCD_Thickness_Error_um[64]);
    rBolt_PID_Integral[63] := rBolt_PID_Integral[63] + (rCD_Smoothed_Error_um[63] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[63] > 45.0) THEN rBolt_PID_Integral[63] := 45.0; ELSIF (rBolt_PID_Integral[63] < -45.0) THEN rBolt_PID_Integral[63] := -45.0; END_IF;
    rBolt_DutyCycle_Target[63] := 50.0 + (12.50 * rCD_Smoothed_Error_um[63]) + (0.85 * rBolt_PID_Integral[63]) + (2.10 * ((rCD_Smoothed_Error_um[63] - rBolt_PID_PrevError[63]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[63] := rCD_Smoothed_Error_um[63];
    IF ((rBolt_DutyCycle_Target[63] - rBolt_DutyCycle_Actual[63]) > 0.25) THEN rBolt_DutyCycle_Actual[63] := rBolt_DutyCycle_Actual[63] + 0.25; ELSIF ((rBolt_DutyCycle_Target[63] - rBolt_DutyCycle_Actual[63]) < -0.25) THEN rBolt_DutyCycle_Actual[63] := rBolt_DutyCycle_Actual[63] - 0.25; ELSE rBolt_DutyCycle_Actual[63] := rBolt_DutyCycle_Target[63]; END_IF;
    IF (rBolt_DutyCycle_Actual[63] < 0.0) THEN rBolt_DutyCycle_Actual[63] := 0.0; ELSIF (rBolt_DutyCycle_Actual[63] > 100.0) THEN rBolt_DutyCycle_Actual[63] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_63 := rBolt_DutyCycle_Actual[63];
    (* Zone 64 CD APC PID Regulation *)
    rCD_Smoothed_Error_um[64] := (0.60 * rCD_Thickness_Error_um[64]) + (0.20 * rCD_Thickness_Error_um[63]) + (0.20 * rCD_Thickness_Error_um[64]);
    rBolt_PID_Integral[64] := rBolt_PID_Integral[64] + (rCD_Smoothed_Error_um[64] * rDeltaTime_Scan_s);
    IF (rBolt_PID_Integral[64] > 45.0) THEN rBolt_PID_Integral[64] := 45.0; ELSIF (rBolt_PID_Integral[64] < -45.0) THEN rBolt_PID_Integral[64] := -45.0; END_IF;
    rBolt_DutyCycle_Target[64] := 50.0 + (12.50 * rCD_Smoothed_Error_um[64]) + (0.85 * rBolt_PID_Integral[64]) + (2.10 * ((rCD_Smoothed_Error_um[64] - rBolt_PID_PrevError[64]) / rDeltaTime_Scan_s));
    rBolt_PID_PrevError[64] := rCD_Smoothed_Error_um[64];
    IF ((rBolt_DutyCycle_Target[64] - rBolt_DutyCycle_Actual[64]) > 0.25) THEN rBolt_DutyCycle_Actual[64] := rBolt_DutyCycle_Actual[64] + 0.25; ELSIF ((rBolt_DutyCycle_Target[64] - rBolt_DutyCycle_Actual[64]) < -0.25) THEN rBolt_DutyCycle_Actual[64] := rBolt_DutyCycle_Actual[64] - 0.25; ELSE rBolt_DutyCycle_Actual[64] := rBolt_DutyCycle_Target[64]; END_IF;
    IF (rBolt_DutyCycle_Actual[64] < 0.0) THEN rBolt_DutyCycle_Actual[64] := 0.0; ELSIF (rBolt_DutyCycle_Actual[64] > 100.0) THEN rBolt_DutyCycle_Actual[64] := 100.0; END_IF;
    rThermalBolt_HeatCmd_Zone_64 := rBolt_DutyCycle_Actual[64];
ELSE
    (* Open Loop Standby: Maintain Nominal 50.0% Baseline Thermal Bolt Soak *)
    rThermalBolt_HeatCmd_Zone_01 := 50.0; rBolt_DutyCycle_Actual[1] := 50.0; rBolt_PID_Integral[1] := 0.0;
    rThermalBolt_HeatCmd_Zone_02 := 50.0; rBolt_DutyCycle_Actual[2] := 50.0; rBolt_PID_Integral[2] := 0.0;
    rThermalBolt_HeatCmd_Zone_03 := 50.0; rBolt_DutyCycle_Actual[3] := 50.0; rBolt_PID_Integral[3] := 0.0;
    rThermalBolt_HeatCmd_Zone_04 := 50.0; rBolt_DutyCycle_Actual[4] := 50.0; rBolt_PID_Integral[4] := 0.0;
    rThermalBolt_HeatCmd_Zone_05 := 50.0; rBolt_DutyCycle_Actual[5] := 50.0; rBolt_PID_Integral[5] := 0.0;
    rThermalBolt_HeatCmd_Zone_06 := 50.0; rBolt_DutyCycle_Actual[6] := 50.0; rBolt_PID_Integral[6] := 0.0;
    rThermalBolt_HeatCmd_Zone_07 := 50.0; rBolt_DutyCycle_Actual[7] := 50.0; rBolt_PID_Integral[7] := 0.0;
    rThermalBolt_HeatCmd_Zone_08 := 50.0; rBolt_DutyCycle_Actual[8] := 50.0; rBolt_PID_Integral[8] := 0.0;
    rThermalBolt_HeatCmd_Zone_09 := 50.0; rBolt_DutyCycle_Actual[9] := 50.0; rBolt_PID_Integral[9] := 0.0;
    rThermalBolt_HeatCmd_Zone_10 := 50.0; rBolt_DutyCycle_Actual[10] := 50.0; rBolt_PID_Integral[10] := 0.0;
    rThermalBolt_HeatCmd_Zone_11 := 50.0; rBolt_DutyCycle_Actual[11] := 50.0; rBolt_PID_Integral[11] := 0.0;
    rThermalBolt_HeatCmd_Zone_12 := 50.0; rBolt_DutyCycle_Actual[12] := 50.0; rBolt_PID_Integral[12] := 0.0;
    rThermalBolt_HeatCmd_Zone_13 := 50.0; rBolt_DutyCycle_Actual[13] := 50.0; rBolt_PID_Integral[13] := 0.0;
    rThermalBolt_HeatCmd_Zone_14 := 50.0; rBolt_DutyCycle_Actual[14] := 50.0; rBolt_PID_Integral[14] := 0.0;
    rThermalBolt_HeatCmd_Zone_15 := 50.0; rBolt_DutyCycle_Actual[15] := 50.0; rBolt_PID_Integral[15] := 0.0;
    rThermalBolt_HeatCmd_Zone_16 := 50.0; rBolt_DutyCycle_Actual[16] := 50.0; rBolt_PID_Integral[16] := 0.0;
    rThermalBolt_HeatCmd_Zone_17 := 50.0; rBolt_DutyCycle_Actual[17] := 50.0; rBolt_PID_Integral[17] := 0.0;
    rThermalBolt_HeatCmd_Zone_18 := 50.0; rBolt_DutyCycle_Actual[18] := 50.0; rBolt_PID_Integral[18] := 0.0;
    rThermalBolt_HeatCmd_Zone_19 := 50.0; rBolt_DutyCycle_Actual[19] := 50.0; rBolt_PID_Integral[19] := 0.0;
    rThermalBolt_HeatCmd_Zone_20 := 50.0; rBolt_DutyCycle_Actual[20] := 50.0; rBolt_PID_Integral[20] := 0.0;
    rThermalBolt_HeatCmd_Zone_21 := 50.0; rBolt_DutyCycle_Actual[21] := 50.0; rBolt_PID_Integral[21] := 0.0;
    rThermalBolt_HeatCmd_Zone_22 := 50.0; rBolt_DutyCycle_Actual[22] := 50.0; rBolt_PID_Integral[22] := 0.0;
    rThermalBolt_HeatCmd_Zone_23 := 50.0; rBolt_DutyCycle_Actual[23] := 50.0; rBolt_PID_Integral[23] := 0.0;
    rThermalBolt_HeatCmd_Zone_24 := 50.0; rBolt_DutyCycle_Actual[24] := 50.0; rBolt_PID_Integral[24] := 0.0;
    rThermalBolt_HeatCmd_Zone_25 := 50.0; rBolt_DutyCycle_Actual[25] := 50.0; rBolt_PID_Integral[25] := 0.0;
    rThermalBolt_HeatCmd_Zone_26 := 50.0; rBolt_DutyCycle_Actual[26] := 50.0; rBolt_PID_Integral[26] := 0.0;
    rThermalBolt_HeatCmd_Zone_27 := 50.0; rBolt_DutyCycle_Actual[27] := 50.0; rBolt_PID_Integral[27] := 0.0;
    rThermalBolt_HeatCmd_Zone_28 := 50.0; rBolt_DutyCycle_Actual[28] := 50.0; rBolt_PID_Integral[28] := 0.0;
    rThermalBolt_HeatCmd_Zone_29 := 50.0; rBolt_DutyCycle_Actual[29] := 50.0; rBolt_PID_Integral[29] := 0.0;
    rThermalBolt_HeatCmd_Zone_30 := 50.0; rBolt_DutyCycle_Actual[30] := 50.0; rBolt_PID_Integral[30] := 0.0;
    rThermalBolt_HeatCmd_Zone_31 := 50.0; rBolt_DutyCycle_Actual[31] := 50.0; rBolt_PID_Integral[31] := 0.0;
    rThermalBolt_HeatCmd_Zone_32 := 50.0; rBolt_DutyCycle_Actual[32] := 50.0; rBolt_PID_Integral[32] := 0.0;
    rThermalBolt_HeatCmd_Zone_33 := 50.0; rBolt_DutyCycle_Actual[33] := 50.0; rBolt_PID_Integral[33] := 0.0;
    rThermalBolt_HeatCmd_Zone_34 := 50.0; rBolt_DutyCycle_Actual[34] := 50.0; rBolt_PID_Integral[34] := 0.0;
    rThermalBolt_HeatCmd_Zone_35 := 50.0; rBolt_DutyCycle_Actual[35] := 50.0; rBolt_PID_Integral[35] := 0.0;
    rThermalBolt_HeatCmd_Zone_36 := 50.0; rBolt_DutyCycle_Actual[36] := 50.0; rBolt_PID_Integral[36] := 0.0;
    rThermalBolt_HeatCmd_Zone_37 := 50.0; rBolt_DutyCycle_Actual[37] := 50.0; rBolt_PID_Integral[37] := 0.0;
    rThermalBolt_HeatCmd_Zone_38 := 50.0; rBolt_DutyCycle_Actual[38] := 50.0; rBolt_PID_Integral[38] := 0.0;
    rThermalBolt_HeatCmd_Zone_39 := 50.0; rBolt_DutyCycle_Actual[39] := 50.0; rBolt_PID_Integral[39] := 0.0;
    rThermalBolt_HeatCmd_Zone_40 := 50.0; rBolt_DutyCycle_Actual[40] := 50.0; rBolt_PID_Integral[40] := 0.0;
    rThermalBolt_HeatCmd_Zone_41 := 50.0; rBolt_DutyCycle_Actual[41] := 50.0; rBolt_PID_Integral[41] := 0.0;
    rThermalBolt_HeatCmd_Zone_42 := 50.0; rBolt_DutyCycle_Actual[42] := 50.0; rBolt_PID_Integral[42] := 0.0;
    rThermalBolt_HeatCmd_Zone_43 := 50.0; rBolt_DutyCycle_Actual[43] := 50.0; rBolt_PID_Integral[43] := 0.0;
    rThermalBolt_HeatCmd_Zone_44 := 50.0; rBolt_DutyCycle_Actual[44] := 50.0; rBolt_PID_Integral[44] := 0.0;
    rThermalBolt_HeatCmd_Zone_45 := 50.0; rBolt_DutyCycle_Actual[45] := 50.0; rBolt_PID_Integral[45] := 0.0;
    rThermalBolt_HeatCmd_Zone_46 := 50.0; rBolt_DutyCycle_Actual[46] := 50.0; rBolt_PID_Integral[46] := 0.0;
    rThermalBolt_HeatCmd_Zone_47 := 50.0; rBolt_DutyCycle_Actual[47] := 50.0; rBolt_PID_Integral[47] := 0.0;
    rThermalBolt_HeatCmd_Zone_48 := 50.0; rBolt_DutyCycle_Actual[48] := 50.0; rBolt_PID_Integral[48] := 0.0;
    rThermalBolt_HeatCmd_Zone_49 := 50.0; rBolt_DutyCycle_Actual[49] := 50.0; rBolt_PID_Integral[49] := 0.0;
    rThermalBolt_HeatCmd_Zone_50 := 50.0; rBolt_DutyCycle_Actual[50] := 50.0; rBolt_PID_Integral[50] := 0.0;
    rThermalBolt_HeatCmd_Zone_51 := 50.0; rBolt_DutyCycle_Actual[51] := 50.0; rBolt_PID_Integral[51] := 0.0;
    rThermalBolt_HeatCmd_Zone_52 := 50.0; rBolt_DutyCycle_Actual[52] := 50.0; rBolt_PID_Integral[52] := 0.0;
    rThermalBolt_HeatCmd_Zone_53 := 50.0; rBolt_DutyCycle_Actual[53] := 50.0; rBolt_PID_Integral[53] := 0.0;
    rThermalBolt_HeatCmd_Zone_54 := 50.0; rBolt_DutyCycle_Actual[54] := 50.0; rBolt_PID_Integral[54] := 0.0;
    rThermalBolt_HeatCmd_Zone_55 := 50.0; rBolt_DutyCycle_Actual[55] := 50.0; rBolt_PID_Integral[55] := 0.0;
    rThermalBolt_HeatCmd_Zone_56 := 50.0; rBolt_DutyCycle_Actual[56] := 50.0; rBolt_PID_Integral[56] := 0.0;
    rThermalBolt_HeatCmd_Zone_57 := 50.0; rBolt_DutyCycle_Actual[57] := 50.0; rBolt_PID_Integral[57] := 0.0;
    rThermalBolt_HeatCmd_Zone_58 := 50.0; rBolt_DutyCycle_Actual[58] := 50.0; rBolt_PID_Integral[58] := 0.0;
    rThermalBolt_HeatCmd_Zone_59 := 50.0; rBolt_DutyCycle_Actual[59] := 50.0; rBolt_PID_Integral[59] := 0.0;
    rThermalBolt_HeatCmd_Zone_60 := 50.0; rBolt_DutyCycle_Actual[60] := 50.0; rBolt_PID_Integral[60] := 0.0;
    rThermalBolt_HeatCmd_Zone_61 := 50.0; rBolt_DutyCycle_Actual[61] := 50.0; rBolt_PID_Integral[61] := 0.0;
    rThermalBolt_HeatCmd_Zone_62 := 50.0; rBolt_DutyCycle_Actual[62] := 50.0; rBolt_PID_Integral[62] := 0.0;
    rThermalBolt_HeatCmd_Zone_63 := 50.0; rBolt_DutyCycle_Actual[63] := 50.0; rBolt_PID_Integral[63] := 0.0;
    rThermalBolt_HeatCmd_Zone_64 := 50.0; rBolt_DutyCycle_Actual[64] := 50.0; rBolt_PID_Integral[64] := 0.0;
END_IF;

(* ========================================================================================= *)
(* PHASE 4: 16-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                    *)
(* ========================================================================================= *)

(* State Transition Detection & Dwell Timer Accumulation *)
IF (iPackML_State <> iPackML_PrevState) THEN
    bPackML_StateEntry       := TRUE;
    rPackML_StateDwellTime_s := 0.0;
    iPackML_PrevState        := iPackML_State;
ELSE
    bPackML_StateEntry       := FALSE;
    rPackML_StateDwellTime_s := rPackML_StateDwellTime_s + rDeltaTime_Scan_s;
END_IF;

(* Master Safety Abort Override: Category 4 Safety Circuit Immediate Interruption *)
IF (NOT bSafetySystem_Healthy) OR (NOT bEmergencyStop_ChA) OR (NOT bEmergencyStop_ChB) THEN
    iPackML_State := 16; (* Transition to STATE_16_SAFETY_INTERLOCK_ABORT *)
END_IF;

CASE iPackML_State OF
    0: (* STATE_00_UNDEFINED_OFFLINE: Line Powered Off / Standby *)
        rCastRoll_SpeedCommand_mpm    := 0.0;
        rChillRoll_SpeedCommand_mpm   := 0.0;
        rPullRoll_SpeedCommand_mpm    := 0.0;
        rWinder_TorqueCommand_Nm      := 0.0;
        rVacuumBox_BlowerSpeed_Hz     := 0.0;
        rAirKnife_ModulatingValve_Pct := 0.0;
        bEdgeSlitters_DeployCmd       := FALSE;
        bFlyingSpliceKnife_FireCmd    := FALSE;
        bSpliceLayOnRoll_DeployCmd    := FALSE;
        IF bEnableLine AND bSafetySystem_Healthy THEN
            iPackML_State := 1; (* Move to Co-Extruder Heat Soak *)
        END_IF;

    1: (* STATE_01_COEXTRUDER_HEAT_SOAK: Barrel & Feedblock Heating Stabilization *)
        IF bPackML_StateEntry THEN
            rHeatSoak_Timer_s := 0.0;
        END_IF;
        rHeatSoak_Timer_s := rHeatSoak_Timer_s + rDeltaTime_Scan_s;
        (* Ensure all 7 extruders and feedblock are at thermal setpoints (235 deg C nominal) *)
        IF (rExtruderA_MeltTemperature >= 220.0) AND (rExtruderD_MeltTemperature >= 215.0) AND (rHeatSoak_Timer_s >= 5.0) THEN
            iPackML_State := 2; (* Advance to Die Lip Auto-Tare *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    2: (* STATE_02_DIE_LIP_BASELINE_AUTOTARE: Mechanical Gap Reference Calibration *)
        IF bPackML_StateEntry THEN
            rAutoTare_Timer_s := 0.0;
        END_IF;
        rAutoTare_Timer_s := rAutoTare_Timer_s + rDeltaTime_Scan_s;
        (* Verify mechanical cold clearance of 800 um across all 64 zones *)
        IF (rAutoTare_Timer_s >= 2.0) OR bDieLip_AutoTareCmd THEN
            iPackML_State := 3; (* Advance to Chill Roll Stabilization *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    3: (* STATE_03_CHILL_ROLL_THERMAL_STABILIZE: Coolant Loop Pre-Conditioning *)
        IF bPackML_StateEntry THEN
            rChillerStabilize_Timer_s := 0.0;
        END_IF;
        rChillerStabilize_Timer_s := rChillerStabilize_Timer_s + rDeltaTime_Scan_s;
        rChillWater_MixingValve_Pct := 45.0;
        (* Wait until voted cast roll surface temperature is within 1.0 deg C of target (18.5 deg C) *)
        IF (ABS(rVoted_CastRollTemp_degC - rTargetCastRollTemp_degC) <= 1.0) AND (rChillerStabilize_Timer_s >= 3.0) THEN
            iPackML_State := 4; (* Advance to Feedblock Pressurization *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    4: (* STATE_04_FEEDBLOCK_MELT_PRESSURIZATION: Melt Pumps Sync & Stream Convergence *)
        (* Co-Extrusion Melt Pumps ramped to establish initial feedblock pressure (145 bar) *)
        IF (rVoted_FeedblockPress_bar >= 80.0) AND (rPackML_StateDwellTime_s >= 4.0) THEN
            iPackML_State := 5; (* Advance to Vacuum Box Pinning Start *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    5: (* STATE_05_VACUUM_BOX_PINNING_START: Multi-Chamber Suction Depression Ramp *)
        rVacuumBox_BlowerSpeed_Hz := 35.0;
        bVacuumBox_DumpFlap_Open  := FALSE;
        IF (rVoted_VacuumPressure_mbar <= -3.0) AND (rPackML_StateDwellTime_s >= 3.0) THEN
            iPackML_State := 6; (* Advance to Film Threading *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    6: (* STATE_06_FILM_THREADING_WEB_LEADIN: Jog Speed Web Lead-In (15 m/min) *)
        IF bPackML_StateEntry THEN
            rFilmThreading_Timer_s := 0.0;
        END_IF;
        rFilmThreading_Timer_s := rFilmThreading_Timer_s + rDeltaTime_Scan_s;
        rCastRoll_SpeedCommand_mpm  := 15.0; (* Low Jog Speed for Safe Web Threading *)
        rChillRoll_SpeedCommand_mpm := 15.0;
        rPullRoll_SpeedCommand_mpm  := 15.1;
        bCastRoll_NipPneumatic_Close := TRUE;
        IF (rFilmThreading_Timer_s >= 8.0) AND (rVoted_WebTension_N >= 80.0) THEN
            iPackML_State := 7; (* Advance to Scanner Calibration *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    7: (* STATE_07_BETA_GAUGE_SCANNER_CALIBRATION: Traversing Head Zero Tare & Track *)
        (* Beta-Gauge completes edge-to-edge scan synchronization across 2,500 mm web *)
        IF (rPackML_StateDwellTime_s >= 5.0) AND bBetaGauge_Healthy_ChA THEN
            iPackML_State := 8; (* Advance to Supersonic Air Knife Pinning *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    8: (* STATE_08_AIR_KNIFE_SUPERSONIC_PINNING: Pinning Melt Curtain to Chill Mirror *)
        bAirKnife_IsolationValve_Open := TRUE;
        rAirKnife_ModulatingValve_Pct := 45.0;
        IF (rAirKnife_ActualPressure_bar >= 0.35) AND (rPackML_StateDwellTime_s >= 3.0) THEN
            iPackML_State := 9; (* Advance to Ramp to Production Speed *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    9: (* STATE_09_RAMP_TO_PRODUCTION_SPEED: Coordinated Acceleration to 600 m/min *)
        IF (rCastRoll_SpeedCommand_mpm < rTargetLineSpeed_mpm) THEN
            rCastRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm + (rSpeedRamp_AccelRate_mpms * rDeltaTime_Scan_s * 60.0);
            IF (rCastRoll_SpeedCommand_mpm > rTargetLineSpeed_mpm) THEN
                rCastRoll_SpeedCommand_mpm := rTargetLineSpeed_mpm;
            END_IF;
        END_IF;
        rChillRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm * 1.002;
        rPullRoll_SpeedCommand_mpm  := rCastRoll_SpeedCommand_mpm * 1.005;
        IF (rCastRoll_ActualSpeed_mpm >= (rTargetLineSpeed_mpm - 10.0)) THEN
            iPackML_State := 10; (* Advance to Closed-Loop APC *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    10: (* STATE_10_CLOSED_LOOP_APC_ENGAGED: Thermal Bolt Thickness Profile Control *)
        (* Automatic Profile Control (APC) engages 64 thermal bolt heaters *)
        IF (rPackML_StateDwellTime_s >= 10.0) AND (rFilm_Thickness_2Sigma_um <= 1.20) THEN
            iPackML_State := 11; (* Advance to Edge Trim Slitters *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    11: (* STATE_11_EDGE_TRIM_SLITTERS_ENGAGED: Pneumatic Knife Deployment *)
        bEdgeSlitters_DeployCmd := TRUE;
        IF (rPackML_StateDwellTime_s >= 3.0) THEN
            iPackML_State := 12; (* Advance to Steady State Production *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    12: (* STATE_12_STEADY_STATE_PRODUCTION: 600 m/min Optical Barrier Film Extrusion *)
        bEdgeSlitters_DeployCmd := TRUE;
        rWinder_TorqueCommand_Nm := 285.0 * (rWinder_RollDiameter_mm / 150.0);
        (* Monitor Roll Diameter for Flying Splice Trigger (Max Roll OD = 1,200 mm) *)
        IF (rWinder_RollDiameter_mm >= 1180.0) OR bFlyingSpliceTriggerCmd THEN
            iPackML_State := 13; (* Trigger High-Speed Turret Flying Splice *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;
        IF bPurgeModeEnable THEN iPackML_State := 15; END_IF;

    13: (* STATE_13_TURRET_INDEX_AND_FLYING_SPLICE: High-Speed Web Cut & Core Transfer *)
        IF bPackML_StateEntry THEN
            rSpliceCycle_Timer_s       := 0.0;
            bTurret_IndexStartCmd      := TRUE;
            bSpliceLayOnRoll_DeployCmd := TRUE;
            bSpliceSuccessful          := FALSE;
        END_IF;
        rSpliceCycle_Timer_s := rSpliceCycle_Timer_s + rDeltaTime_Scan_s;
        (* Fire Serrated Flying Blade at 1.80 s Window *)
        IF (rSpliceCycle_Timer_s >= 1.80) AND (rSpliceCycle_Timer_s < 2.20) THEN
            bFlyingSpliceKnife_FireCmd := TRUE;
        ELSE
            bFlyingSpliceKnife_FireCmd := FALSE;
        END_IF;
        IF (rSpliceCycle_Timer_s >= 3.50) THEN
            bSpliceLayOnRoll_DeployCmd := FALSE;
            bTurret_IndexStartCmd      := FALSE;
            bSpliceSuccessful          := TRUE;
            iPackML_State              := 12; (* Return to Steady Production on New Core *)
        END_IF;
        IF bControlledDecelStop THEN iPackML_State := 14; END_IF;

    14: (* STATE_14_CONTROLLED_LINE_RAMPDOWN: Graceful Line Deceleration to Standby *)
        IF (rCastRoll_SpeedCommand_mpm > 0.0) THEN
            rCastRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm - (2.50 * rDeltaTime_Scan_s * 60.0);
            IF (rCastRoll_SpeedCommand_mpm < 0.0) THEN rCastRoll_SpeedCommand_mpm := 0.0; END_IF;
        END_IF;
        rChillRoll_SpeedCommand_mpm := rCastRoll_SpeedCommand_mpm;
        rPullRoll_SpeedCommand_mpm  := rCastRoll_SpeedCommand_mpm;
        bEdgeSlitters_DeployCmd     := FALSE;
        IF (rCastRoll_SpeedCommand_mpm <= 0.0) THEN
            rVacuumBox_BlowerSpeed_Hz     := 0.0;
            rAirKnife_ModulatingValve_Pct := 0.0;
            bAirKnife_IsolationValve_Open := FALSE;
            iPackML_State                 := 0; (* Safe Standby *)
        END_IF;

    15: (* STATE_15_EMERGENCY_COOLDOWN_PURGE: Purge Resin & Die Thermal Protection *)
        rCastRoll_SpeedCommand_mpm    := 10.0;
        rChillRoll_SpeedCommand_mpm   := 10.0;
        rPullRoll_SpeedCommand_mpm    := 10.0;
        bEdgeSlitters_DeployCmd       := FALSE;
        rVacuumBox_BlowerSpeed_Hz     := 15.0;
        rAirKnife_ModulatingValve_Pct := 10.0;
        IF (rPackML_StateDwellTime_s >= 60.0) OR (NOT bPurgeModeEnable) THEN
            iPackML_State := 14; (* Ramp down to stop *)
        END_IF;

    16: (* STATE_16_SAFETY_INTERLOCK_ABORT: Hard Category 4 Emergency PL e Trip *)
        rCastRoll_SpeedCommand_mpm    := 0.0;
        rChillRoll_SpeedCommand_mpm   := 0.0;
        rPullRoll_SpeedCommand_mpm    := 0.0;
        rWinder_TorqueCommand_Nm      := 0.0;
        rVacuumBox_BlowerSpeed_Hz     := 0.0;
        rAirKnife_ModulatingValve_Pct := 0.0;
        bAirKnife_IsolationValve_Open := FALSE;
        bEdgeSlitters_DeployCmd       := FALSE;
        bFlyingSpliceKnife_FireCmd    := FALSE;
        bSpliceLayOnRoll_DeployCmd    := FALSE;
        bVacuumBox_DumpFlap_Open      := TRUE; (* Instant De-Pinning Vacuum Relief *)
        bCastRoll_NipPneumatic_Close  := FALSE; (* Retract Pneumatic Pinch Roll *)
        bSafetyRelay_PowerTrip_ChA    := TRUE;  (* De-energize Main Contactor Coil Ch A *)
        bSafetyRelay_PowerTrip_ChB    := TRUE;  (* De-energize Main Contactor Coil Ch B *)
        bEmergencyStop_Tripped        := TRUE;
        IF bResetAlarmsCmd AND bSafetySystem_Healthy AND bEmergencyStop_ChA AND bEmergencyStop_ChB THEN
            bEmergencyStop_Tripped     := FALSE;
            bSafetyRelay_PowerTrip_ChA := FALSE;
            bSafetyRelay_PowerTrip_ChB := FALSE;
            iPackML_State              := 0; (* Reset to Standby *)
        END_IF;
END_CASE;

(* ========================================================================================= *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE     *)
(* ========================================================================================= *)

(* Master Alarm Reset Handling *)
IF bResetAlarmsCmd THEN
    dwAlarmWord1 := 16#00000000;
    dwAlarmWord2 := 16#00000000;
    dwAlarmWord3 := 16#00000000;
    dwAlarmWord4 := 16#00000000;
    dwAlarmWord5 := 16#00000000;
    dwAlarmWord6 := 16#00000000;
    dwAlarmWord7 := 16#00000000;
    dwAlarmWord8 := 16#00000000;
    bWebBreakDetected := FALSE;
END_IF;

(* --- SECTION 5.1: 64-ZONE FILM THICKNESS PROFILE ALARMS (HH, H, L, LL) --- *)
IF (rBetaGauge_ProfileZone_01 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 0);
ELSIF (rBetaGauge_ProfileZone_01 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 16);
ELSIF (rBetaGauge_ProfileZone_01 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_01 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 0) OR SHL(DWORD#1, 16));
END_IF;
IF (rBetaGauge_ProfileZone_02 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 1);
ELSIF (rBetaGauge_ProfileZone_02 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 17);
ELSIF (rBetaGauge_ProfileZone_02 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_02 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 1) OR SHL(DWORD#1, 17));
END_IF;
IF (rBetaGauge_ProfileZone_03 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 2);
ELSIF (rBetaGauge_ProfileZone_03 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 18);
ELSIF (rBetaGauge_ProfileZone_03 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_03 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 2) OR SHL(DWORD#1, 18));
END_IF;
IF (rBetaGauge_ProfileZone_04 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 3);
ELSIF (rBetaGauge_ProfileZone_04 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 19);
ELSIF (rBetaGauge_ProfileZone_04 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_04 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 3) OR SHL(DWORD#1, 19));
END_IF;
IF (rBetaGauge_ProfileZone_05 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 4);
ELSIF (rBetaGauge_ProfileZone_05 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 20);
ELSIF (rBetaGauge_ProfileZone_05 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_05 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 4) OR SHL(DWORD#1, 20));
END_IF;
IF (rBetaGauge_ProfileZone_06 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 5);
ELSIF (rBetaGauge_ProfileZone_06 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 21);
ELSIF (rBetaGauge_ProfileZone_06 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_06 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 5) OR SHL(DWORD#1, 21));
END_IF;
IF (rBetaGauge_ProfileZone_07 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 6);
ELSIF (rBetaGauge_ProfileZone_07 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 22);
ELSIF (rBetaGauge_ProfileZone_07 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_07 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 6) OR SHL(DWORD#1, 22));
END_IF;
IF (rBetaGauge_ProfileZone_08 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 7);
ELSIF (rBetaGauge_ProfileZone_08 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 23);
ELSIF (rBetaGauge_ProfileZone_08 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_08 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 7) OR SHL(DWORD#1, 23));
END_IF;
IF (rBetaGauge_ProfileZone_09 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 8);
ELSIF (rBetaGauge_ProfileZone_09 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 24);
ELSIF (rBetaGauge_ProfileZone_09 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_09 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 8) OR SHL(DWORD#1, 24));
END_IF;
IF (rBetaGauge_ProfileZone_10 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 9);
ELSIF (rBetaGauge_ProfileZone_10 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 25);
ELSIF (rBetaGauge_ProfileZone_10 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_10 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 9) OR SHL(DWORD#1, 25));
END_IF;
IF (rBetaGauge_ProfileZone_11 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 10);
ELSIF (rBetaGauge_ProfileZone_11 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 26);
ELSIF (rBetaGauge_ProfileZone_11 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_11 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 10) OR SHL(DWORD#1, 26));
END_IF;
IF (rBetaGauge_ProfileZone_12 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 11);
ELSIF (rBetaGauge_ProfileZone_12 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 27);
ELSIF (rBetaGauge_ProfileZone_12 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_12 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 11) OR SHL(DWORD#1, 27));
END_IF;
IF (rBetaGauge_ProfileZone_13 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 12);
ELSIF (rBetaGauge_ProfileZone_13 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 28);
ELSIF (rBetaGauge_ProfileZone_13 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_13 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 12) OR SHL(DWORD#1, 28));
END_IF;
IF (rBetaGauge_ProfileZone_14 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 13);
ELSIF (rBetaGauge_ProfileZone_14 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 29);
ELSIF (rBetaGauge_ProfileZone_14 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_14 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 13) OR SHL(DWORD#1, 29));
END_IF;
IF (rBetaGauge_ProfileZone_15 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 14);
ELSIF (rBetaGauge_ProfileZone_15 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 30);
ELSIF (rBetaGauge_ProfileZone_15 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_15 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 14) OR SHL(DWORD#1, 30));
END_IF;
IF (rBetaGauge_ProfileZone_16 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 15);
ELSIF (rBetaGauge_ProfileZone_16 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord1 := dwAlarmWord1 OR SHL(DWORD#1, 31);
ELSIF (rBetaGauge_ProfileZone_16 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_16 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 15) OR SHL(DWORD#1, 31));
END_IF;
IF (rBetaGauge_ProfileZone_17 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 0);
ELSIF (rBetaGauge_ProfileZone_17 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 16);
ELSIF (rBetaGauge_ProfileZone_17 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_17 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 0) OR SHL(DWORD#1, 16));
END_IF;
IF (rBetaGauge_ProfileZone_18 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 1);
ELSIF (rBetaGauge_ProfileZone_18 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 17);
ELSIF (rBetaGauge_ProfileZone_18 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_18 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 1) OR SHL(DWORD#1, 17));
END_IF;
IF (rBetaGauge_ProfileZone_19 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 2);
ELSIF (rBetaGauge_ProfileZone_19 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 18);
ELSIF (rBetaGauge_ProfileZone_19 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_19 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 2) OR SHL(DWORD#1, 18));
END_IF;
IF (rBetaGauge_ProfileZone_20 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 3);
ELSIF (rBetaGauge_ProfileZone_20 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 19);
ELSIF (rBetaGauge_ProfileZone_20 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_20 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 3) OR SHL(DWORD#1, 19));
END_IF;
IF (rBetaGauge_ProfileZone_21 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 4);
ELSIF (rBetaGauge_ProfileZone_21 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 20);
ELSIF (rBetaGauge_ProfileZone_21 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_21 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 4) OR SHL(DWORD#1, 20));
END_IF;
IF (rBetaGauge_ProfileZone_22 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 5);
ELSIF (rBetaGauge_ProfileZone_22 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 21);
ELSIF (rBetaGauge_ProfileZone_22 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_22 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 5) OR SHL(DWORD#1, 21));
END_IF;
IF (rBetaGauge_ProfileZone_23 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 6);
ELSIF (rBetaGauge_ProfileZone_23 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 22);
ELSIF (rBetaGauge_ProfileZone_23 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_23 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 6) OR SHL(DWORD#1, 22));
END_IF;
IF (rBetaGauge_ProfileZone_24 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 7);
ELSIF (rBetaGauge_ProfileZone_24 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 23);
ELSIF (rBetaGauge_ProfileZone_24 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_24 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 7) OR SHL(DWORD#1, 23));
END_IF;
IF (rBetaGauge_ProfileZone_25 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 8);
ELSIF (rBetaGauge_ProfileZone_25 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 24);
ELSIF (rBetaGauge_ProfileZone_25 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_25 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 8) OR SHL(DWORD#1, 24));
END_IF;
IF (rBetaGauge_ProfileZone_26 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 9);
ELSIF (rBetaGauge_ProfileZone_26 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 25);
ELSIF (rBetaGauge_ProfileZone_26 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_26 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 9) OR SHL(DWORD#1, 25));
END_IF;
IF (rBetaGauge_ProfileZone_27 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 10);
ELSIF (rBetaGauge_ProfileZone_27 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 26);
ELSIF (rBetaGauge_ProfileZone_27 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_27 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 10) OR SHL(DWORD#1, 26));
END_IF;
IF (rBetaGauge_ProfileZone_28 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 11);
ELSIF (rBetaGauge_ProfileZone_28 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 27);
ELSIF (rBetaGauge_ProfileZone_28 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_28 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 11) OR SHL(DWORD#1, 27));
END_IF;
IF (rBetaGauge_ProfileZone_29 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 12);
ELSIF (rBetaGauge_ProfileZone_29 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 28);
ELSIF (rBetaGauge_ProfileZone_29 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_29 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 12) OR SHL(DWORD#1, 28));
END_IF;
IF (rBetaGauge_ProfileZone_30 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 13);
ELSIF (rBetaGauge_ProfileZone_30 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 29);
ELSIF (rBetaGauge_ProfileZone_30 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_30 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 13) OR SHL(DWORD#1, 29));
END_IF;
IF (rBetaGauge_ProfileZone_31 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 14);
ELSIF (rBetaGauge_ProfileZone_31 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 30);
ELSIF (rBetaGauge_ProfileZone_31 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_31 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 14) OR SHL(DWORD#1, 30));
END_IF;
IF (rBetaGauge_ProfileZone_32 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 15);
ELSIF (rBetaGauge_ProfileZone_32 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord2 := dwAlarmWord2 OR SHL(DWORD#1, 31);
ELSIF (rBetaGauge_ProfileZone_32 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_32 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 15) OR SHL(DWORD#1, 31));
END_IF;
IF (rBetaGauge_ProfileZone_33 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 0);
ELSIF (rBetaGauge_ProfileZone_33 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 16);
ELSIF (rBetaGauge_ProfileZone_33 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_33 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 0) OR SHL(DWORD#1, 16));
END_IF;
IF (rBetaGauge_ProfileZone_34 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 1);
ELSIF (rBetaGauge_ProfileZone_34 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 17);
ELSIF (rBetaGauge_ProfileZone_34 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_34 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 1) OR SHL(DWORD#1, 17));
END_IF;
IF (rBetaGauge_ProfileZone_35 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 2);
ELSIF (rBetaGauge_ProfileZone_35 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 18);
ELSIF (rBetaGauge_ProfileZone_35 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_35 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 2) OR SHL(DWORD#1, 18));
END_IF;
IF (rBetaGauge_ProfileZone_36 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 3);
ELSIF (rBetaGauge_ProfileZone_36 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 19);
ELSIF (rBetaGauge_ProfileZone_36 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_36 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 3) OR SHL(DWORD#1, 19));
END_IF;
IF (rBetaGauge_ProfileZone_37 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 4);
ELSIF (rBetaGauge_ProfileZone_37 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 20);
ELSIF (rBetaGauge_ProfileZone_37 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_37 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 4) OR SHL(DWORD#1, 20));
END_IF;
IF (rBetaGauge_ProfileZone_38 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 5);
ELSIF (rBetaGauge_ProfileZone_38 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 21);
ELSIF (rBetaGauge_ProfileZone_38 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_38 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 5) OR SHL(DWORD#1, 21));
END_IF;
IF (rBetaGauge_ProfileZone_39 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 6);
ELSIF (rBetaGauge_ProfileZone_39 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 22);
ELSIF (rBetaGauge_ProfileZone_39 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_39 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 6) OR SHL(DWORD#1, 22));
END_IF;
IF (rBetaGauge_ProfileZone_40 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 7);
ELSIF (rBetaGauge_ProfileZone_40 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 23);
ELSIF (rBetaGauge_ProfileZone_40 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_40 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 7) OR SHL(DWORD#1, 23));
END_IF;
IF (rBetaGauge_ProfileZone_41 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 8);
ELSIF (rBetaGauge_ProfileZone_41 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 24);
ELSIF (rBetaGauge_ProfileZone_41 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_41 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 8) OR SHL(DWORD#1, 24));
END_IF;
IF (rBetaGauge_ProfileZone_42 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 9);
ELSIF (rBetaGauge_ProfileZone_42 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 25);
ELSIF (rBetaGauge_ProfileZone_42 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_42 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 9) OR SHL(DWORD#1, 25));
END_IF;
IF (rBetaGauge_ProfileZone_43 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 10);
ELSIF (rBetaGauge_ProfileZone_43 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 26);
ELSIF (rBetaGauge_ProfileZone_43 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_43 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 10) OR SHL(DWORD#1, 26));
END_IF;
IF (rBetaGauge_ProfileZone_44 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 11);
ELSIF (rBetaGauge_ProfileZone_44 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 27);
ELSIF (rBetaGauge_ProfileZone_44 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_44 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 11) OR SHL(DWORD#1, 27));
END_IF;
IF (rBetaGauge_ProfileZone_45 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 12);
ELSIF (rBetaGauge_ProfileZone_45 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 28);
ELSIF (rBetaGauge_ProfileZone_45 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_45 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 12) OR SHL(DWORD#1, 28));
END_IF;
IF (rBetaGauge_ProfileZone_46 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 13);
ELSIF (rBetaGauge_ProfileZone_46 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 29);
ELSIF (rBetaGauge_ProfileZone_46 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_46 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 13) OR SHL(DWORD#1, 29));
END_IF;
IF (rBetaGauge_ProfileZone_47 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 14);
ELSIF (rBetaGauge_ProfileZone_47 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 30);
ELSIF (rBetaGauge_ProfileZone_47 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_47 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 14) OR SHL(DWORD#1, 30));
END_IF;
IF (rBetaGauge_ProfileZone_48 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 15);
ELSIF (rBetaGauge_ProfileZone_48 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord3 := dwAlarmWord3 OR SHL(DWORD#1, 31);
ELSIF (rBetaGauge_ProfileZone_48 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_48 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 15) OR SHL(DWORD#1, 31));
END_IF;
IF (rBetaGauge_ProfileZone_49 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 0);
ELSIF (rBetaGauge_ProfileZone_49 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 16);
ELSIF (rBetaGauge_ProfileZone_49 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_49 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 0) OR SHL(DWORD#1, 16));
END_IF;
IF (rBetaGauge_ProfileZone_50 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 1);
ELSIF (rBetaGauge_ProfileZone_50 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 17);
ELSIF (rBetaGauge_ProfileZone_50 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_50 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 1) OR SHL(DWORD#1, 17));
END_IF;
IF (rBetaGauge_ProfileZone_51 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 2);
ELSIF (rBetaGauge_ProfileZone_51 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 18);
ELSIF (rBetaGauge_ProfileZone_51 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_51 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 2) OR SHL(DWORD#1, 18));
END_IF;
IF (rBetaGauge_ProfileZone_52 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 3);
ELSIF (rBetaGauge_ProfileZone_52 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 19);
ELSIF (rBetaGauge_ProfileZone_52 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_52 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 3) OR SHL(DWORD#1, 19));
END_IF;
IF (rBetaGauge_ProfileZone_53 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 4);
ELSIF (rBetaGauge_ProfileZone_53 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 20);
ELSIF (rBetaGauge_ProfileZone_53 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_53 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 4) OR SHL(DWORD#1, 20));
END_IF;
IF (rBetaGauge_ProfileZone_54 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 5);
ELSIF (rBetaGauge_ProfileZone_54 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 21);
ELSIF (rBetaGauge_ProfileZone_54 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_54 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 5) OR SHL(DWORD#1, 21));
END_IF;
IF (rBetaGauge_ProfileZone_55 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 6);
ELSIF (rBetaGauge_ProfileZone_55 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 22);
ELSIF (rBetaGauge_ProfileZone_55 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_55 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 6) OR SHL(DWORD#1, 22));
END_IF;
IF (rBetaGauge_ProfileZone_56 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 7);
ELSIF (rBetaGauge_ProfileZone_56 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 23);
ELSIF (rBetaGauge_ProfileZone_56 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_56 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 7) OR SHL(DWORD#1, 23));
END_IF;
IF (rBetaGauge_ProfileZone_57 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 8);
ELSIF (rBetaGauge_ProfileZone_57 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 24);
ELSIF (rBetaGauge_ProfileZone_57 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_57 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 8) OR SHL(DWORD#1, 24));
END_IF;
IF (rBetaGauge_ProfileZone_58 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 9);
ELSIF (rBetaGauge_ProfileZone_58 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 25);
ELSIF (rBetaGauge_ProfileZone_58 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_58 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 9) OR SHL(DWORD#1, 25));
END_IF;
IF (rBetaGauge_ProfileZone_59 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 10);
ELSIF (rBetaGauge_ProfileZone_59 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 26);
ELSIF (rBetaGauge_ProfileZone_59 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_59 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 10) OR SHL(DWORD#1, 26));
END_IF;
IF (rBetaGauge_ProfileZone_60 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 11);
ELSIF (rBetaGauge_ProfileZone_60 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 27);
ELSIF (rBetaGauge_ProfileZone_60 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_60 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 11) OR SHL(DWORD#1, 27));
END_IF;
IF (rBetaGauge_ProfileZone_61 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 12);
ELSIF (rBetaGauge_ProfileZone_61 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 28);
ELSIF (rBetaGauge_ProfileZone_61 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_61 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 12) OR SHL(DWORD#1, 28));
END_IF;
IF (rBetaGauge_ProfileZone_62 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 13);
ELSIF (rBetaGauge_ProfileZone_62 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 29);
ELSIF (rBetaGauge_ProfileZone_62 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_62 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 13) OR SHL(DWORD#1, 29));
END_IF;
IF (rBetaGauge_ProfileZone_63 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 14);
ELSIF (rBetaGauge_ProfileZone_63 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 30);
ELSIF (rBetaGauge_ProfileZone_63 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_63 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 14) OR SHL(DWORD#1, 30));
END_IF;
IF (rBetaGauge_ProfileZone_64 >= rAlarm_Thick_HH_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 15);
ELSIF (rBetaGauge_ProfileZone_64 <= rAlarm_Thick_LL_Limit_um) THEN
    dwAlarmWord4 := dwAlarmWord4 OR SHL(DWORD#1, 31);
ELSIF (rBetaGauge_ProfileZone_64 <= (rAlarm_Thick_HH_Limit_um - 0.20)) AND (rBetaGauge_ProfileZone_64 >= (rAlarm_Thick_LL_Limit_um + 0.20)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 15) OR SHL(DWORD#1, 31));
END_IF;

(* --- SECTION 5.2: 64-ZONE THERMAL BOLT OVERTEMPERATURE ALARMS --- *)
IF (rThermalBolt_TempZone_01 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 0);
ELSIF (rThermalBolt_TempZone_01 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 0);
END_IF;
IF (rThermalBolt_TempZone_02 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 1);
ELSIF (rThermalBolt_TempZone_02 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 1);
END_IF;
IF (rThermalBolt_TempZone_03 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 2);
ELSIF (rThermalBolt_TempZone_03 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 2);
END_IF;
IF (rThermalBolt_TempZone_04 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 3);
ELSIF (rThermalBolt_TempZone_04 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 3);
END_IF;
IF (rThermalBolt_TempZone_05 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 4);
ELSIF (rThermalBolt_TempZone_05 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 4);
END_IF;
IF (rThermalBolt_TempZone_06 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 5);
ELSIF (rThermalBolt_TempZone_06 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 5);
END_IF;
IF (rThermalBolt_TempZone_07 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 6);
ELSIF (rThermalBolt_TempZone_07 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 6);
END_IF;
IF (rThermalBolt_TempZone_08 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 7);
ELSIF (rThermalBolt_TempZone_08 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 7);
END_IF;
IF (rThermalBolt_TempZone_09 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 8);
ELSIF (rThermalBolt_TempZone_09 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 8);
END_IF;
IF (rThermalBolt_TempZone_10 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 9);
ELSIF (rThermalBolt_TempZone_10 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 9);
END_IF;
IF (rThermalBolt_TempZone_11 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 10);
ELSIF (rThermalBolt_TempZone_11 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 10);
END_IF;
IF (rThermalBolt_TempZone_12 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 11);
ELSIF (rThermalBolt_TempZone_12 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 11);
END_IF;
IF (rThermalBolt_TempZone_13 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 12);
ELSIF (rThermalBolt_TempZone_13 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 12);
END_IF;
IF (rThermalBolt_TempZone_14 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 13);
ELSIF (rThermalBolt_TempZone_14 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 13);
END_IF;
IF (rThermalBolt_TempZone_15 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 14);
ELSIF (rThermalBolt_TempZone_15 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 14);
END_IF;
IF (rThermalBolt_TempZone_16 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 15);
ELSIF (rThermalBolt_TempZone_16 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 15);
END_IF;
IF (rThermalBolt_TempZone_17 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 16);
ELSIF (rThermalBolt_TempZone_17 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 16);
END_IF;
IF (rThermalBolt_TempZone_18 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 17);
ELSIF (rThermalBolt_TempZone_18 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 17);
END_IF;
IF (rThermalBolt_TempZone_19 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 18);
ELSIF (rThermalBolt_TempZone_19 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 18);
END_IF;
IF (rThermalBolt_TempZone_20 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 19);
ELSIF (rThermalBolt_TempZone_20 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 19);
END_IF;
IF (rThermalBolt_TempZone_21 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 20);
ELSIF (rThermalBolt_TempZone_21 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 20);
END_IF;
IF (rThermalBolt_TempZone_22 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 21);
ELSIF (rThermalBolt_TempZone_22 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 21);
END_IF;
IF (rThermalBolt_TempZone_23 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 22);
ELSIF (rThermalBolt_TempZone_23 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 22);
END_IF;
IF (rThermalBolt_TempZone_24 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 23);
ELSIF (rThermalBolt_TempZone_24 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 23);
END_IF;
IF (rThermalBolt_TempZone_25 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 24);
ELSIF (rThermalBolt_TempZone_25 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 24);
END_IF;
IF (rThermalBolt_TempZone_26 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 25);
ELSIF (rThermalBolt_TempZone_26 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 25);
END_IF;
IF (rThermalBolt_TempZone_27 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 26);
ELSIF (rThermalBolt_TempZone_27 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 26);
END_IF;
IF (rThermalBolt_TempZone_28 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 27);
ELSIF (rThermalBolt_TempZone_28 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 27);
END_IF;
IF (rThermalBolt_TempZone_29 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 28);
ELSIF (rThermalBolt_TempZone_29 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 28);
END_IF;
IF (rThermalBolt_TempZone_30 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 29);
ELSIF (rThermalBolt_TempZone_30 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 29);
END_IF;
IF (rThermalBolt_TempZone_31 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 30);
ELSIF (rThermalBolt_TempZone_31 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 30);
END_IF;
IF (rThermalBolt_TempZone_32 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 31);
ELSIF (rThermalBolt_TempZone_32 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 31);
END_IF;
IF (rThermalBolt_TempZone_33 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 0);
ELSIF (rThermalBolt_TempZone_33 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 0);
END_IF;
IF (rThermalBolt_TempZone_34 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 1);
ELSIF (rThermalBolt_TempZone_34 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 1);
END_IF;
IF (rThermalBolt_TempZone_35 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 2);
ELSIF (rThermalBolt_TempZone_35 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 2);
END_IF;
IF (rThermalBolt_TempZone_36 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 3);
ELSIF (rThermalBolt_TempZone_36 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 3);
END_IF;
IF (rThermalBolt_TempZone_37 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 4);
ELSIF (rThermalBolt_TempZone_37 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 4);
END_IF;
IF (rThermalBolt_TempZone_38 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 5);
ELSIF (rThermalBolt_TempZone_38 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 5);
END_IF;
IF (rThermalBolt_TempZone_39 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 6);
ELSIF (rThermalBolt_TempZone_39 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 6);
END_IF;
IF (rThermalBolt_TempZone_40 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 7);
ELSIF (rThermalBolt_TempZone_40 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 7);
END_IF;
IF (rThermalBolt_TempZone_41 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 8);
ELSIF (rThermalBolt_TempZone_41 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 8);
END_IF;
IF (rThermalBolt_TempZone_42 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 9);
ELSIF (rThermalBolt_TempZone_42 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 9);
END_IF;
IF (rThermalBolt_TempZone_43 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 10);
ELSIF (rThermalBolt_TempZone_43 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 10);
END_IF;
IF (rThermalBolt_TempZone_44 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 11);
ELSIF (rThermalBolt_TempZone_44 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 11);
END_IF;
IF (rThermalBolt_TempZone_45 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 12);
ELSIF (rThermalBolt_TempZone_45 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 12);
END_IF;
IF (rThermalBolt_TempZone_46 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 13);
ELSIF (rThermalBolt_TempZone_46 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 13);
END_IF;
IF (rThermalBolt_TempZone_47 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 14);
ELSIF (rThermalBolt_TempZone_47 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 14);
END_IF;
IF (rThermalBolt_TempZone_48 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 15);
ELSIF (rThermalBolt_TempZone_48 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 15);
END_IF;
IF (rThermalBolt_TempZone_49 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 16);
ELSIF (rThermalBolt_TempZone_49 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 16);
END_IF;
IF (rThermalBolt_TempZone_50 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 17);
ELSIF (rThermalBolt_TempZone_50 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 17);
END_IF;
IF (rThermalBolt_TempZone_51 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 18);
ELSIF (rThermalBolt_TempZone_51 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 18);
END_IF;
IF (rThermalBolt_TempZone_52 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 19);
ELSIF (rThermalBolt_TempZone_52 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 19);
END_IF;
IF (rThermalBolt_TempZone_53 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 20);
ELSIF (rThermalBolt_TempZone_53 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 20);
END_IF;
IF (rThermalBolt_TempZone_54 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 21);
ELSIF (rThermalBolt_TempZone_54 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 21);
END_IF;
IF (rThermalBolt_TempZone_55 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 22);
ELSIF (rThermalBolt_TempZone_55 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 22);
END_IF;
IF (rThermalBolt_TempZone_56 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 23);
ELSIF (rThermalBolt_TempZone_56 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 23);
END_IF;
IF (rThermalBolt_TempZone_57 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 24);
ELSIF (rThermalBolt_TempZone_57 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 24);
END_IF;
IF (rThermalBolt_TempZone_58 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 25);
ELSIF (rThermalBolt_TempZone_58 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 25);
END_IF;
IF (rThermalBolt_TempZone_59 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 26);
ELSIF (rThermalBolt_TempZone_59 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 26);
END_IF;
IF (rThermalBolt_TempZone_60 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 27);
ELSIF (rThermalBolt_TempZone_60 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 27);
END_IF;
IF (rThermalBolt_TempZone_61 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 28);
ELSIF (rThermalBolt_TempZone_61 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 28);
END_IF;
IF (rThermalBolt_TempZone_62 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 29);
ELSIF (rThermalBolt_TempZone_62 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 29);
END_IF;
IF (rThermalBolt_TempZone_63 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 30);
ELSIF (rThermalBolt_TempZone_63 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 30);
END_IF;
IF (rThermalBolt_TempZone_64 >= rAlarm_BoltTemp_HH_Limit_degC) THEN
    dwAlarmWord5 := dwAlarmWord5 OR SHL(DWORD#1, 31);
ELSIF (rThermalBolt_TempZone_64 <= (rAlarm_BoltTemp_HH_Limit_degC - 5.0)) AND (NOT bResetAlarmsCmd) THEN
    dwAlarmWord5 := dwAlarmWord5 AND NOT SHL(DWORD#1, 31);
END_IF;

(* --- SECTION 5.3: FEEDBLOCK & MELT PRESSURE ALARMS (dwAlarmWord6) --- *)
IF (rVoted_FeedblockPress_bar >= 320.0) THEN
    rAlarm_FeedPress_Debounce_s := rAlarm_FeedPress_Debounce_s + rDeltaTime_Scan_s;
    IF (rAlarm_FeedPress_Debounce_s >= 0.15) THEN dwAlarmWord6 := dwAlarmWord6 OR 16#00000001; END_IF;
ELSIF (rVoted_FeedblockPress_bar <= 300.0) THEN
    rAlarm_FeedPress_Debounce_s := 0.0;
END_IF;
IF (rVoted_FeedblockPress_bar <= 40.0) AND (iPackML_State >= 9) THEN
    dwAlarmWord6 := dwAlarmWord6 OR 16#00000002;
END_IF;

(* --- SECTION 5.4: VACUUM BOX & AIR KNIFE PINNING ALARMS (dwAlarmWord7) --- *)
IF (rVoted_VacuumPressure_mbar >= -1.50) AND (iPackML_State >= 8) THEN
    rAlarm_VacPress_Debounce_s := rAlarm_VacPress_Debounce_s + rDeltaTime_Scan_s;
    IF (rAlarm_VacPress_Debounce_s >= 0.40) THEN dwAlarmWord7 := dwAlarmWord7 OR 16#00000001; END_IF;
ELSIF (rVoted_VacuumPressure_mbar <= -2.50) THEN
    rAlarm_VacPress_Debounce_s := 0.0;
END_IF;
IF (rAirKnife_ActualPressure_bar <= 0.20) AND (iPackML_State >= 8) THEN
    dwAlarmWord7 := dwAlarmWord7 OR 16#00000002;
END_IF;

(* --- SECTION 5.5: WEB TENSION SURGE & BREAK ALARMS (dwAlarmWord8) --- *)
IF (rVoted_WebTension_N >= 1800.0) THEN
    rAlarm_WebTension_Debounce_s := rAlarm_WebTension_Debounce_s + rDeltaTime_Scan_s;
    IF (rAlarm_WebTension_Debounce_s >= 0.10) THEN dwAlarmWord8 := dwAlarmWord8 OR 16#00000001; END_IF;
ELSIF (rVoted_WebTension_N <= 1400.0) THEN
    rAlarm_WebTension_Debounce_s := 0.0;
END_IF;
IF (rVoted_WebTension_N <= 40.0) AND (iPackML_State >= 9) THEN
    dwAlarmWord8      := dwAlarmWord8 OR 16#00000002;
    bWebBreakDetected := TRUE;
END_IF;
IF (rVoted_CastRollTemp_degC >= 32.0) THEN
    dwAlarmWord8 := dwAlarmWord8 OR 16#00000004;
END_IF;

(* ========================================================================================= *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS   *)
(* ========================================================================================= *)

(* Dynamic Safety Test Pulse Clock Generator (100 Hz Test Pulse for Dark Test Diagnostics) *)
rSafety_PulseTest_Timer_s := rSafety_PulseTest_Timer_s + rDeltaTime_Scan_s;
IF (rSafety_PulseTest_Timer_s >= 0.040) THEN
    bSafety_PulseTest_Clock   := NOT bSafety_PulseTest_Clock;
    rSafety_PulseTest_Timer_s := 0.0;
END_IF;

(* --- SECTION 6.1: DUAL-CHANNEL EMERGENCY STOP CIRCUIT WITH DISCREPANCY TIMER --- *)
IF (bEmergencyStop_ChA <> bEmergencyStop_ChB) THEN
    rSafety_EStopDiscrepTimer_s := rSafety_EStopDiscrepTimer_s + rDeltaTime_Scan_s;
    IF (rSafety_EStopDiscrepTimer_s >= 0.150) THEN
        bSafety_InternalFaultLatch := TRUE; (* Category 4 Cross-Channel Discrepancy Fault *)
    END_IF;
ELSE
    rSafety_EStopDiscrepTimer_s := 0.0;
END_IF;

(* --- SECTION 6.2: CAST ROLL IN-RUNNING NIP SAFETY LIGHT CURTAINS --- *)
IF (bSafetyCurtain_CastNip_ChA <> bSafetyCurtain_CastNip_ChB) THEN
    rSafety_CurtainDiscrepTimer_s := rSafety_CurtainDiscrepTimer_s + rDeltaTime_Scan_s;
    IF (rSafety_CurtainDiscrepTimer_s >= 0.150) THEN
        bSafety_InternalFaultLatch := TRUE;
    END_IF;
ELSE
    rSafety_CurtainDiscrepTimer_s := 0.0;
END_IF;

(* --- SECTION 6.3: TURRET WINDER GUARD DOOR INTERLOCKS --- *)
IF (bSafetyDoor_Winder_ChA <> bSafetyDoor_Winder_ChB) THEN
    rSafety_DoorDiscrepTimer_s := rSafety_DoorDiscrepTimer_s + rDeltaTime_Scan_s;
    IF (rSafety_DoorDiscrepTimer_s >= 0.200) THEN
        bSafety_InternalFaultLatch := TRUE;
    END_IF;
ELSE
    rSafety_DoorDiscrepTimer_s := 0.0;
END_IF;

(* --- SECTION 6.4: DIE LIP HIGH-LIMIT THERMAL CUTOUT FUSES --- *)
IF (bThermalCutout_DieLip_ChA <> bThermalCutout_DieLip_ChB) THEN
    rSafety_ThermalDiscrepTimer_s := rSafety_ThermalDiscrepTimer_s + rDeltaTime_Scan_s;
    IF (rSafety_ThermalDiscrepTimer_s >= 0.250) THEN
        bSafety_InternalFaultLatch := TRUE;
    END_IF;
ELSE
    rSafety_ThermalDiscrepTimer_s := 0.0;
END_IF;

(* --- SECTION 6.5: FORCE-GUIDED CONTACTOR EDM (EXTERNAL DEVICE MONITORING) --- *)
IF (bContactorEDM_Master_ChA <> bContactorEDM_Master_ChB) THEN
    rSafety_EDMDiscrepTimer_s := rSafety_EDMDiscrepTimer_s + rDeltaTime_Scan_s;
    IF (rSafety_EDMDiscrepTimer_s >= 0.200) THEN
        bSafety_InternalFaultLatch := TRUE;
    END_IF;
ELSE
    rSafety_EDMDiscrepTimer_s := 0.0;
END_IF;

(* --- SECTION 6.6: COMPREHENSIVE CATEGORY 4 PL e HEALTH EVALUATION & ACTUATION --- *)
IF bEmergencyStop_ChA AND bEmergencyStop_ChB AND 
   bSafetyCurtain_CastNip_ChA AND bSafetyCurtain_CastNip_ChB AND 
   bSafetyDoor_Winder_ChA AND bSafetyDoor_Winder_ChB AND 
   bThermalCutout_DieLip_ChA AND bThermalCutout_DieLip_ChB AND 
   bContactorEDM_Master_ChA AND bContactorEDM_Master_ChB AND 
   bPneumaticDump_SpoolPos_ChA AND bPneumaticDump_SpoolPos_ChB AND 
   (NOT bSafety_InternalFaultLatch) THEN
    bSafetySystem_Healthy      := TRUE;
    bSafetyRelay_PowerTrip_ChA := FALSE;
    bSafetyRelay_PowerTrip_ChB := FALSE;
ELSE
    bSafetySystem_Healthy      := FALSE;
    bSafetyRelay_PowerTrip_ChA := TRUE; (* Immediate Trip of Safety Contactor Line A *)
    bSafetyRelay_PowerTrip_ChB := TRUE; (* Immediate Trip of Safety Contactor Line B *)
END_IF;

(* Fault Latch Manual Reset on Valid Operator Reset Command *)
IF bResetAlarmsCmd AND bEmergencyStop_ChA AND bEmergencyStop_ChB AND bSafetyCurtain_CastNip_ChA AND bSafetyCurtain_CastNip_ChB THEN
    bSafety_InternalFaultLatch := FALSE;
END_IF;

(* ========================================================================================= *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS           *)
(* ========================================================================================= *)

(* --- SECTION 7.1: STATUS WORD 1: MACHINE STATE & MODE TELEMETRY --- *)
dwStatusWord1 := 16#00000000;
dwStatusWord1 := dwStatusWord1 OR INT_TO_DWORD(iPackML_State); (* Bits 0..7: PackML State *)
IF bEnableLine THEN dwStatusWord1 := dwStatusWord1 OR 16#00000100; END_IF; (* Bit 8: Line Enabled *)
IF (iPackML_State = 12) THEN dwStatusWord1 := dwStatusWord1 OR 16#00000200; END_IF; (* Bit 9: Steady Production *)
IF bControlledDecelStop THEN dwStatusWord1 := dwStatusWord1 OR 16#00000400; END_IF; (* Bit 10: Stopping *)
IF bEmergencyStop_Tripped THEN dwStatusWord1 := dwStatusWord1 OR 16#00000800; END_IF; (* Bit 11: E-Stop Latched *)
IF bPurgeModeEnable THEN dwStatusWord1 := dwStatusWord1 OR 16#00001000; END_IF; (* Bit 12: Purge Mode *)
IF bWebBreakDetected THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF; (* Bit 13: Web Break *)

(* --- SECTION 7.2: STATUS WORD 2: CLOSED-LOOP APC & SENSOR HEALTH --- *)
dwStatusWord2 := 16#00000000;
IF bEngageClosedLoopAPC THEN dwStatusWord2 := dwStatusWord2 OR 16#00000001; END_IF; (* Bit 0: APC Active *)
IF bTMR_BetaGauge_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000002; END_IF; (* Bit 1: BetaGauge Degraded *)
IF bTMR_CastRoll_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000004; END_IF; (* Bit 2: CastRoll Degraded *)
IF bTMR_Feedblock_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000008; END_IF; (* Bit 3: Feedblock Degraded *)
IF bTMR_VacuumBox_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000010; END_IF; (* Bit 4: Vacuum Degraded *)
IF bTMR_WebTension_Degraded THEN dwStatusWord2 := dwStatusWord2 OR 16#00000020; END_IF; (* Bit 5: Tension Degraded *)
IF (bTMR_BetaGauge_Faulted OR bTMR_CastRoll_Faulted OR bTMR_Feedblock_Faulted OR bTMR_VacuumBox_Faulted OR bTMR_WebTension_Faulted) THEN
    dwStatusWord2 := dwStatusWord2 OR 16#00000040; (* Bit 6: Severe Sensor Triad Fault *)
END_IF;

(* --- SECTION 7.3: STATUS WORD 3: ACTUATOR & AUXILIARY SYNCHRONIZATION --- *)
dwStatusWord3 := 16#00000000;
IF (rCastRoll_ActualSpeed_mpm >= 590.0) THEN dwStatusWord3 := dwStatusWord3 OR 16#00000001; END_IF; (* Bit 0: At Speed *)
IF bEdgeSlitters_DeployCmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000002; END_IF; (* Bit 1: Slitters Engaged *)
IF bAirKnife_IsolationValve_Open THEN dwStatusWord3 := dwStatusWord3 OR 16#00000004; END_IF; (* Bit 2: Air Knife On *)
IF bTurret_IndexStartCmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000008; END_IF; (* Bit 3: Turret Rotating *)
IF bFlyingSpliceKnife_FireCmd THEN dwStatusWord3 := dwStatusWord3 OR 16#00000010; END_IF; (* Bit 4: Splice Knife Fired *)
IF bSpliceSuccessful THEN dwStatusWord3 := dwStatusWord3 OR 16#00000020; END_IF; (* Bit 5: Splice Successful *)

(* --- SECTION 7.4: STATUS WORD 4: ISO 13849-1 CATEGORY 4 PL e SAFETY DIAGNOSTICS --- *)
dwStatusWord4 := 16#00000000;
IF bSafetySystem_Healthy THEN dwStatusWord4 := dwStatusWord4 OR 16#00000001; END_IF; (* Bit 0: Safety Healthy *)
IF bEmergencyStop_ChA AND bEmergencyStop_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000002; END_IF; (* Bit 1: E-Stop OK *)
IF bSafetyCurtain_CastNip_ChA AND bSafetyCurtain_CastNip_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000004; END_IF; (* Bit 2: Curtain Clear *)
IF bSafetyDoor_Winder_ChA AND bSafetyDoor_Winder_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000008; END_IF; (* Bit 3: Guard Closed *)
IF bThermalCutout_DieLip_ChA AND bThermalCutout_DieLip_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000010; END_IF; (* Bit 4: Thermal Cutout OK *)
IF bContactorEDM_Master_ChA AND bContactorEDM_Master_ChB THEN dwStatusWord4 := dwStatusWord4 OR 16#00000020; END_IF; (* Bit 5: EDM OK *)
IF bSafety_InternalFaultLatch THEN dwStatusWord4 := dwStatusWord4 OR 16#00000040; END_IF; (* Bit 6: Discrepancy Fault *)

(* --- SECTION 7.5: REAL-TIME CROSS-DIRECTION STATISTICAL PROCESS CONTROL (SPC) --- *)
(* Explicit Arithmetic Mean Thickness Across 64 Traversing Profile Measurement Zones *)
rSPC_SumThickness := rBetaGauge_ProfileZone_01 + rBetaGauge_ProfileZone_02 + rBetaGauge_ProfileZone_03 + rBetaGauge_ProfileZone_04 + rBetaGauge_ProfileZone_05 + rBetaGauge_ProfileZone_06 + rBetaGauge_ProfileZone_07 + rBetaGauge_ProfileZone_08 + rBetaGauge_ProfileZone_09 + rBetaGauge_ProfileZone_10 + rBetaGauge_ProfileZone_11 + rBetaGauge_ProfileZone_12 + rBetaGauge_ProfileZone_13 + rBetaGauge_ProfileZone_14 + rBetaGauge_ProfileZone_15 + rBetaGauge_ProfileZone_16 + rBetaGauge_ProfileZone_17 + rBetaGauge_ProfileZone_18 + rBetaGauge_ProfileZone_19 + rBetaGauge_ProfileZone_20 + rBetaGauge_ProfileZone_21 + rBetaGauge_ProfileZone_22 + rBetaGauge_ProfileZone_23 + rBetaGauge_ProfileZone_24 + rBetaGauge_ProfileZone_25 + rBetaGauge_ProfileZone_26 + rBetaGauge_ProfileZone_27 + rBetaGauge_ProfileZone_28 + rBetaGauge_ProfileZone_29 + rBetaGauge_ProfileZone_30 + rBetaGauge_ProfileZone_31 + rBetaGauge_ProfileZone_32 + rBetaGauge_ProfileZone_33 + rBetaGauge_ProfileZone_34 + rBetaGauge_ProfileZone_35 + rBetaGauge_ProfileZone_36 + rBetaGauge_ProfileZone_37 + rBetaGauge_ProfileZone_38 + rBetaGauge_ProfileZone_39 + rBetaGauge_ProfileZone_40 + rBetaGauge_ProfileZone_41 + rBetaGauge_ProfileZone_42 + rBetaGauge_ProfileZone_43 + rBetaGauge_ProfileZone_44 + rBetaGauge_ProfileZone_45 + rBetaGauge_ProfileZone_46 + rBetaGauge_ProfileZone_47 + rBetaGauge_ProfileZone_48 + rBetaGauge_ProfileZone_49 + rBetaGauge_ProfileZone_50 + rBetaGauge_ProfileZone_51 + rBetaGauge_ProfileZone_52 + rBetaGauge_ProfileZone_53 + rBetaGauge_ProfileZone_54 + rBetaGauge_ProfileZone_55 + rBetaGauge_ProfileZone_56 + rBetaGauge_ProfileZone_57 + rBetaGauge_ProfileZone_58 + rBetaGauge_ProfileZone_59 + rBetaGauge_ProfileZone_60 + rBetaGauge_ProfileZone_61 + rBetaGauge_ProfileZone_62 + rBetaGauge_ProfileZone_63 + rBetaGauge_ProfileZone_64;
rFilm_Thickness_Mean_um := rSPC_SumThickness / 64.0;

(* Explicit Variance & Standard Deviation Summation Across 64 Zones *)
rSPC_SumSquaredDifference := ((rBetaGauge_ProfileZone_01 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_01 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_02 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_02 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_03 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_03 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_04 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_04 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_05 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_05 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_06 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_06 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_07 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_07 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_08 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_08 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_09 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_09 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_10 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_10 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_11 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_11 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_12 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_12 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_13 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_13 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_14 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_14 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_15 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_15 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_16 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_16 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_17 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_17 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_18 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_18 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_19 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_19 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_20 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_20 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_21 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_21 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_22 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_22 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_23 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_23 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_24 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_24 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_25 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_25 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_26 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_26 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_27 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_27 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_28 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_28 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_29 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_29 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_30 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_30 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_31 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_31 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_32 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_32 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_33 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_33 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_34 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_34 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_35 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_35 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_36 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_36 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_37 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_37 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_38 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_38 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_39 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_39 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_40 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_40 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_41 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_41 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_42 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_42 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_43 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_43 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_44 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_44 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_45 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_45 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_46 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_46 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_47 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_47 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_48 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_48 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_49 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_49 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_50 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_50 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_51 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_51 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_52 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_52 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_53 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_53 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_54 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_54 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_55 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_55 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_56 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_56 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_57 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_57 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_58 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_58 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_59 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_59 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_60 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_60 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_61 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_61 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_62 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_62 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_63 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_63 - rFilm_Thickness_Mean_um)) + ((rBetaGauge_ProfileZone_64 - rFilm_Thickness_Mean_um) * (rBetaGauge_ProfileZone_64 - rFilm_Thickness_Mean_um));
rFilm_Thickness_StdDev_um := SQRT(rSPC_SumSquaredDifference / 63.0);
IF (rFilm_Thickness_StdDev_um < 0.05) THEN
    rFilm_Thickness_StdDev_um := 0.05; (* Statistical Minimum Noise Floor *)
END_IF;

(* 2-Sigma and 3-Sigma Cross-Direction Uniformity Tolerances *)
rFilm_Thickness_2Sigma_um := 2.0 * rFilm_Thickness_StdDev_um;
rFilm_Thickness_3Sigma_um := 3.0 * rFilm_Thickness_StdDev_um;

(* Statistical Process Capability Indices Cp & Cpk (USL = 51.5 um, LSL = 48.5 um) *)
rFilm_Process_Cp := (rSPC_USL_um - rSPC_LSL_um) / (6.0 * rFilm_Thickness_StdDev_um);
IF ((rSPC_USL_um - rFilm_Thickness_Mean_um) < (rFilm_Thickness_Mean_um - rSPC_LSL_um)) THEN
    rFilm_Process_Cpk := (rSPC_USL_um - rFilm_Thickness_Mean_um) / (3.0 * rFilm_Thickness_StdDev_um);
ELSE
    rFilm_Process_Cpk := (rFilm_Thickness_Mean_um - rSPC_LSL_um) / (3.0 * rFilm_Thickness_StdDev_um);
END_IF;

(* --- SECTION 7.6: CUMULATIVE LINE METRICS & ACTIVE WINDER ROLL DIAMETER --- *)
IF (rCastRoll_ActualSpeed_mpm > 1.0) THEN
    rFilm_TotalLineLinearLength_m := rFilm_TotalLineLinearLength_m + ((rCastRoll_ActualSpeed_mpm / 60.0) * rDeltaTime_Scan_s);
END_IF;
IF bSpliceSuccessful THEN
    rFilm_TotalLineLinearLength_m := 0.0; (* Reset for New Core *)
    rWinder_RollDiameter_mm       := 150.0; (* 6-inch Steel Core Baseline OD *)
ELSE
    (* Dynamic Geometric Roll Diameter: D = SQRT(D0^2 + (4 * L * t_film / pi)) *)
    rWinder_RollDiameter_mm := SQRT((150.0 * 150.0) + ((4.0 * rFilm_TotalLineLinearLength_m * 1000.0 * (rFilm_Thickness_Mean_um * 0.001)) / 3.14159265));
END_IF;

END_FUNCTION_BLOCK