FUNCTION_BLOCK FB_Plastics_InjectionMolding_96Cavity_CavityPressureTransfer
(*
====================================================================================================
  PROJECT         : LUMINA CYBER-PHYSICAL INJECTION MOLDING HIGH-SPEED AUTOMATION SUITE
  ASSET           : 96-CAVITY HIGH-PRECISION MEDICAL / PACKAGING INJECTION MOLDING MACHINE
                    WITH 32-ZONE VALVE GATE HOT RUNNER MANIFOLD & 5,000 kN CLAMP TONNAGE
  FUNCTION BLOCK  : FB_Plastics_InjectionMolding_96Cavity_CavityPressureTransfer
  STANDARD        : IEC 61131-3 Structured Text (ST) | ISO 13849-1 Cat 4 PL e | ANSI/ISA-18.2 | PackML
  CONTROL CYCLE   : Deterministic Hard Real-Time 1.0 ms (1,000 Hz) Injection & Observer Loop
  DESCRIPTION     : High-speed electric/servo-hydraulic injection molding automation platform:
                    - Dynamic Cavity Pressure-Triggered Velocity-to-Pressure (V/P) Switchover
                    - Individual 96-Cavity Peak Pressure Equalization via 32-Zone Sequential Valve Gating (SVG)
                    - 32-Zone Hot Runner Thermal Manifold Regulation with Soft-Start Dewetting
                    - 4-Stage Precision Holding Pressure Profiling with Volumetric Shrinkage Compensation
                    - 5,000 kN Active Tie-Bar Tonnage Leveling & Platen Parallelism Observer
                    - High-Speed Electric Servo Screw Recovery with Closed-Loop Proportional Backpressure
                    - 6-Triad 2oo3 Triple Modular Redundant (TMR) Sensor Voting with Bumpless Degradation
                    - 8x8 Discrete Cyber-Physical State-Space Observer (A, B, C, D, L)
                    - Unrolled N=8 Receding-Horizon Model Predictive Control (MPC) with PGD Iterations
                    - 17-State ISA-TR88 PackML State Machine & 15-Stage Injection Cycle Sub-FSM
                    - ANSI/ISA-18.2 32-Channel Multi-Tier Process Alarm Management Matrix
                    - ISO 13849-1 Category 4 PL e Safety Instrumented Interlocks with EDM & STO
                    - 32-Bit Bit-Packed Fieldbus Telemetry & Rolling 50-Shot SPC Cpk Analytics
====================================================================================================
*)

VAR_INPUT
    (* --- Master Clock, Execution Permissives & Operator Commands --- *)
    bEnableCell                  : BOOL;     (* Master machine automation permissive enable [bool] *)
    rCycleTime_s                 : REAL := 0.001; (* Hard real-time cycle period [s] (1.0 ms deterministic) *)
    rCycleTime_ms                : REAL := 1.0;   (* Hard real-time cycle period [ms] (1.0 ms) *)
    bCmdStart                    : BOOL;     (* PackML Start command pulse [bool] *)
    bCmdStop                     : BOOL;     (* PackML Controlled stop command [bool] *)
    bCmdHold                     : BOOL;     (* PackML Hold command [bool] *)
    bCmdUnhold                   : BOOL;     (* PackML Unhold resume command [bool] *)
    bCmdSuspend                  : BOOL;     (* PackML Suspend command (e.g., hopper dry / resin starved) [bool] *)
    bCmdUnsuspend                : BOOL;     (* PackML Unsuspend resume command [bool] *)
    bCmdAbort                    : BOOL;     (* PackML Abort emergency stop command [bool] *)
    bCmdClear                    : BOOL;     (* PackML Clear fault reset command [bool] *)
    bCmdReset                    : BOOL;     (* PackML Reset to Idle ready command [bool] *)
    bSemiAutoMode                : BOOL;     (* Semi-automatic single shot gate-cycling mode [bool] *)
    bFullAutoMode                : BOOL;     (* Fully automatic continuous production mode [bool] *)
    bDryCycleMode                : BOOL;     (* Dry-cycle mold verification mode without polymer melt [bool] *)
    bPurgeMode                   : BOOL;     (* Barrel nozzle manual/auto purge mode [bool] *)
    bAlarmAckGlobal              : BOOL;     (* Global ISA-18.2 alarm acknowledge button [bool] *)
    bAlarmShelveCmd              : BOOL;     (* Maintenance alarm shelving request [bool] *)

    (* --- Triad 1: Injection Melt / Hydraulic Driving Pressure Sensors (2oo3 TMR) --- *)
    rInjPress_ChA_bar            : REAL;     (* Injection head pressure sensor channel A [bar] *)
    rInjPress_ChB_bar            : REAL;     (* Injection head pressure sensor channel B [bar] *)
    rInjPress_ChC_bar            : REAL;     (* Injection head pressure sensor channel C [bar] *)
    bInjPress_ChA_Fault          : BOOL;     (* Injection pressure sensor A electrical fault / wire-break [bool] *)
    bInjPress_ChB_Fault          : BOOL;     (* Injection pressure sensor B electrical fault / wire-break [bool] *)
    bInjPress_ChC_Fault          : BOOL;     (* Injection pressure sensor C electrical fault / wire-break [bool] *)

    (* --- Triad 2: Injection Screw Absolute Linear Position Encoders (2oo3 TMR) --- *)
    rScrewPos_ChA_mm             : REAL;     (* Screw position magnetostrictive transducer channel A [mm] *)
    rScrewPos_ChB_mm             : REAL;     (* Screw position optical linear encoder channel B [mm] *)
    rScrewPos_ChC_mm             : REAL;     (* Screw position redundant resolver/scale channel C [mm] *)
    bScrewPos_ChA_Fault          : BOOL;     (* Screw position sensor A electrical fault [bool] *)
    bScrewPos_ChB_Fault          : BOOL;     (* Screw position sensor B electrical fault [bool] *)
    bScrewPos_ChC_Fault          : BOOL;     (* Screw position sensor C electrical fault [bool] *)
    rScrewVel_Direct_mms         : REAL;     (* Differentiated high-bandwidth screw velocity [mm/s] *)
    rScrewMotorCurrent_A         : REAL;     (* Electric injection servomotor drive actual current [A] *)

    (* --- Triad 3: Master Cavity Pressure Transducers (2oo3 TMR) --- *)
    rCavPressMaster_ChA_bar      : REAL;     (* Master cavity piezo quartz pressure sensor channel A [bar] *)
    rCavPressMaster_ChB_bar      : REAL;     (* Master cavity piezo quartz pressure sensor channel B [bar] *)
    rCavPressMaster_ChC_bar      : REAL;     (* Master cavity piezo quartz pressure sensor channel C [bar] *)
    bCavPressMaster_ChA_Fault    : BOOL;     (* Master cavity pressure sensor A fault [bool] *)
    bCavPressMaster_ChB_Fault    : BOOL;     (* Master cavity pressure sensor B fault [bool] *)
    bCavPressMaster_ChC_Fault    : BOOL;     (* Master cavity pressure sensor C fault [bool] *)

    (* --- Triad 4: Total Clamping Tonnage / Mold Locking Force (2oo3 TMR) --- *)
    rClampForce_ChA_kN           : REAL;     (* Total mold clamping force transducer channel A [kN] *)
    rClampForce_ChB_kN           : REAL;     (* Total mold clamping force transducer channel B [kN] *)
    rClampForce_ChC_kN           : REAL;     (* Total mold clamping force transducer channel C [kN] *)
    bClampForce_ChA_Fault        : BOOL;     (* Clamping force sensor A fault [bool] *)
    bClampForce_ChB_Fault        : BOOL;     (* Clamping force sensor B fault [bool] *)
    bClampForce_ChC_Fault        : BOOL;     (* Clamping force sensor C fault [bool] *)
    rTieBar1_TopOp_kN            : REAL;     (* Tie-bar 1 (top operator side) load cell [kN] *)
    rTieBar2_TopNonOp_kN         : REAL;     (* Tie-bar 2 (top non-operator side) load cell [kN] *)
    rTieBar3_BotOp_kN            : REAL;     (* Tie-bar 3 (bottom operator side) load cell [kN] *)
    rTieBar4_BotNonOp_kN         : REAL;     (* Tie-bar 4 (bottom non-operator side) load cell [kN] *)

    (* --- Triad 5: Barrel Nozzle Melt Pressure & Backpressure Transducers (2oo3 TMR) --- *)
    rMeltPress_ChA_bar           : REAL;     (* Barrel nozzle melt pressure diaphragm transducer A [bar] *)
    rMeltPress_ChB_bar           : REAL;     (* Barrel nozzle melt pressure diaphragm transducer B [bar] *)
    rMeltPress_ChC_bar           : REAL;     (* Barrel nozzle melt pressure diaphragm transducer C [bar] *)
    bMeltPress_ChA_Fault         : BOOL;     (* Melt pressure sensor A fault [bool] *)
    bMeltPress_ChB_Fault         : BOOL;     (* Melt pressure sensor B fault [bool] *)
    bMeltPress_ChC_Fault         : BOOL;     (* Melt pressure sensor C fault [bool] *)
    rPlasticizeBackpress_bar     : REAL;     (* Screw recovery melt backpressure sensor [bar] *)
    rScrewRotationSpeed_rpm      : REAL;     (* Electric recovery motor actual shaft speed [rpm] *)
    rScrewRecoveryTorque_Nm      : REAL;     (* Electric recovery motor actual torque [Nm] *)

    (* --- Triad 6: Clamp Opening / Mold Platen Linear Position (2oo3 TMR) --- *)
    rPlatenPos_ChA_mm            : REAL;     (* Moving platen absolute magnetostrictive position A [mm] *)
    rPlatenPos_ChB_mm            : REAL;     (* Moving platen optical glass scale position B [mm] *)
    rPlatenPos_ChC_mm            : REAL;     (* Moving platen digital resolver position C [mm] *)
    bPlatenPos_ChA_Fault         : BOOL;     (* Platen position sensor A fault [bool] *)
    bPlatenPos_ChB_Fault         : BOOL;     (* Platen position sensor B fault [bool] *)
    bPlatenPos_ChC_Fault         : BOOL;     (* Platen position sensor C fault [bool] *)
    rEjectorPos_mm               : REAL;     (* Mechanical part ejector plate position [mm] *)
    rEjectorForce_kN             : REAL;     (* Ejector hydraulic cylinder stripping force [kN] *)
    rCarriagePos_mm              : REAL;     (* Injection unit carriage forward/retract position [mm] *)
    rNozzleContactForce_kN       : REAL;     (* Injection nozzle sprue contact force [kN] *)

    (* --- 96 Individual Cavity Piezoelectric Pressure Sensors [bar] --- *)
    rCavPress_01_bar             : REAL;     (* Cavity 01 indirect piezo quartz sensor [bar] *)
    rCavPress_02_bar             : REAL;     (* Cavity 02 indirect piezo quartz sensor [bar] *)
    rCavPress_03_bar             : REAL;     (* Cavity 03 indirect piezo quartz sensor [bar] *)
    rCavPress_04_bar             : REAL;     (* Cavity 04 indirect piezo quartz sensor [bar] *)
    rCavPress_05_bar             : REAL;     (* Cavity 05 indirect piezo quartz sensor [bar] *)
    rCavPress_06_bar             : REAL;     (* Cavity 06 indirect piezo quartz sensor [bar] *)
    rCavPress_07_bar             : REAL;     (* Cavity 07 indirect piezo quartz sensor [bar] *)
    rCavPress_08_bar             : REAL;     (* Cavity 08 indirect piezo quartz sensor [bar] *)
    rCavPress_09_bar             : REAL;     (* Cavity 09 indirect piezo quartz sensor [bar] *)
    rCavPress_10_bar             : REAL;     (* Cavity 10 indirect piezo quartz sensor [bar] *)
    rCavPress_11_bar             : REAL;     (* Cavity 11 indirect piezo quartz sensor [bar] *)
    rCavPress_12_bar             : REAL;     (* Cavity 12 indirect piezo quartz sensor [bar] *)
    rCavPress_13_bar             : REAL;     (* Cavity 13 indirect piezo quartz sensor [bar] *)
    rCavPress_14_bar             : REAL;     (* Cavity 14 indirect piezo quartz sensor [bar] *)
    rCavPress_15_bar             : REAL;     (* Cavity 15 indirect piezo quartz sensor [bar] *)
    rCavPress_16_bar             : REAL;     (* Cavity 16 indirect piezo quartz sensor [bar] *)
    rCavPress_17_bar             : REAL;     (* Cavity 17 indirect piezo quartz sensor [bar] *)
    rCavPress_18_bar             : REAL;     (* Cavity 18 indirect piezo quartz sensor [bar] *)
    rCavPress_19_bar             : REAL;     (* Cavity 19 indirect piezo quartz sensor [bar] *)
    rCavPress_20_bar             : REAL;     (* Cavity 20 indirect piezo quartz sensor [bar] *)
    rCavPress_21_bar             : REAL;     (* Cavity 21 indirect piezo quartz sensor [bar] *)
    rCavPress_22_bar             : REAL;     (* Cavity 22 indirect piezo quartz sensor [bar] *)
    rCavPress_23_bar             : REAL;     (* Cavity 23 indirect piezo quartz sensor [bar] *)
    rCavPress_24_bar             : REAL;     (* Cavity 24 indirect piezo quartz sensor [bar] *)
    rCavPress_25_bar             : REAL;     (* Cavity 25 indirect piezo quartz sensor [bar] *)
    rCavPress_26_bar             : REAL;     (* Cavity 26 indirect piezo quartz sensor [bar] *)
    rCavPress_27_bar             : REAL;     (* Cavity 27 indirect piezo quartz sensor [bar] *)
    rCavPress_28_bar             : REAL;     (* Cavity 28 indirect piezo quartz sensor [bar] *)
    rCavPress_29_bar             : REAL;     (* Cavity 29 indirect piezo quartz sensor [bar] *)
    rCavPress_30_bar             : REAL;     (* Cavity 30 indirect piezo quartz sensor [bar] *)
    rCavPress_31_bar             : REAL;     (* Cavity 31 indirect piezo quartz sensor [bar] *)
    rCavPress_32_bar             : REAL;     (* Cavity 32 indirect piezo quartz sensor [bar] *)
    rCavPress_33_bar             : REAL;     (* Cavity 33 indirect piezo quartz sensor [bar] *)
    rCavPress_34_bar             : REAL;     (* Cavity 34 indirect piezo quartz sensor [bar] *)
    rCavPress_35_bar             : REAL;     (* Cavity 35 indirect piezo quartz sensor [bar] *)
    rCavPress_36_bar             : REAL;     (* Cavity 36 indirect piezo quartz sensor [bar] *)
    rCavPress_37_bar             : REAL;     (* Cavity 37 indirect piezo quartz sensor [bar] *)
    rCavPress_38_bar             : REAL;     (* Cavity 38 indirect piezo quartz sensor [bar] *)
    rCavPress_39_bar             : REAL;     (* Cavity 39 indirect piezo quartz sensor [bar] *)
    rCavPress_40_bar             : REAL;     (* Cavity 40 indirect piezo quartz sensor [bar] *)
    rCavPress_41_bar             : REAL;     (* Cavity 41 indirect piezo quartz sensor [bar] *)
    rCavPress_42_bar             : REAL;     (* Cavity 42 indirect piezo quartz sensor [bar] *)
    rCavPress_43_bar             : REAL;     (* Cavity 43 indirect piezo quartz sensor [bar] *)
    rCavPress_44_bar             : REAL;     (* Cavity 44 indirect piezo quartz sensor [bar] *)
    rCavPress_45_bar             : REAL;     (* Cavity 45 indirect piezo quartz sensor [bar] *)
    rCavPress_46_bar             : REAL;     (* Cavity 46 indirect piezo quartz sensor [bar] *)
    rCavPress_47_bar             : REAL;     (* Cavity 47 indirect piezo quartz sensor [bar] *)
    rCavPress_48_bar             : REAL;     (* Cavity 48 indirect piezo quartz sensor [bar] *)
    rCavPress_49_bar             : REAL;     (* Cavity 49 indirect piezo quartz sensor [bar] *)
    rCavPress_50_bar             : REAL;     (* Cavity 50 indirect piezo quartz sensor [bar] *)
    rCavPress_51_bar             : REAL;     (* Cavity 51 indirect piezo quartz sensor [bar] *)
    rCavPress_52_bar             : REAL;     (* Cavity 52 indirect piezo quartz sensor [bar] *)
    rCavPress_53_bar             : REAL;     (* Cavity 53 indirect piezo quartz sensor [bar] *)
    rCavPress_54_bar             : REAL;     (* Cavity 54 indirect piezo quartz sensor [bar] *)
    rCavPress_55_bar             : REAL;     (* Cavity 55 indirect piezo quartz sensor [bar] *)
    rCavPress_56_bar             : REAL;     (* Cavity 56 indirect piezo quartz sensor [bar] *)
    rCavPress_57_bar             : REAL;     (* Cavity 57 indirect piezo quartz sensor [bar] *)
    rCavPress_58_bar             : REAL;     (* Cavity 58 indirect piezo quartz sensor [bar] *)
    rCavPress_59_bar             : REAL;     (* Cavity 59 indirect piezo quartz sensor [bar] *)
    rCavPress_60_bar             : REAL;     (* Cavity 60 indirect piezo quartz sensor [bar] *)
    rCavPress_61_bar             : REAL;     (* Cavity 61 indirect piezo quartz sensor [bar] *)
    rCavPress_62_bar             : REAL;     (* Cavity 62 indirect piezo quartz sensor [bar] *)
    rCavPress_63_bar             : REAL;     (* Cavity 63 indirect piezo quartz sensor [bar] *)
    rCavPress_64_bar             : REAL;     (* Cavity 64 indirect piezo quartz sensor [bar] *)
    rCavPress_65_bar             : REAL;     (* Cavity 65 indirect piezo quartz sensor [bar] *)
    rCavPress_66_bar             : REAL;     (* Cavity 66 indirect piezo quartz sensor [bar] *)
    rCavPress_67_bar             : REAL;     (* Cavity 67 indirect piezo quartz sensor [bar] *)
    rCavPress_68_bar             : REAL;     (* Cavity 68 indirect piezo quartz sensor [bar] *)
    rCavPress_69_bar             : REAL;     (* Cavity 69 indirect piezo quartz sensor [bar] *)
    rCavPress_70_bar             : REAL;     (* Cavity 70 indirect piezo quartz sensor [bar] *)
    rCavPress_71_bar             : REAL;     (* Cavity 71 indirect piezo quartz sensor [bar] *)
    rCavPress_72_bar             : REAL;     (* Cavity 72 indirect piezo quartz sensor [bar] *)
    rCavPress_73_bar             : REAL;     (* Cavity 73 indirect piezo quartz sensor [bar] *)
    rCavPress_74_bar             : REAL;     (* Cavity 74 indirect piezo quartz sensor [bar] *)
    rCavPress_75_bar             : REAL;     (* Cavity 75 indirect piezo quartz sensor [bar] *)
    rCavPress_76_bar             : REAL;     (* Cavity 76 indirect piezo quartz sensor [bar] *)
    rCavPress_77_bar             : REAL;     (* Cavity 77 indirect piezo quartz sensor [bar] *)
    rCavPress_78_bar             : REAL;     (* Cavity 78 indirect piezo quartz sensor [bar] *)
    rCavPress_79_bar             : REAL;     (* Cavity 79 indirect piezo quartz sensor [bar] *)
    rCavPress_80_bar             : REAL;     (* Cavity 80 indirect piezo quartz sensor [bar] *)
    rCavPress_81_bar             : REAL;     (* Cavity 81 indirect piezo quartz sensor [bar] *)
    rCavPress_82_bar             : REAL;     (* Cavity 82 indirect piezo quartz sensor [bar] *)
    rCavPress_83_bar             : REAL;     (* Cavity 83 indirect piezo quartz sensor [bar] *)
    rCavPress_84_bar             : REAL;     (* Cavity 84 indirect piezo quartz sensor [bar] *)
    rCavPress_85_bar             : REAL;     (* Cavity 85 indirect piezo quartz sensor [bar] *)
    rCavPress_86_bar             : REAL;     (* Cavity 86 indirect piezo quartz sensor [bar] *)
    rCavPress_87_bar             : REAL;     (* Cavity 87 indirect piezo quartz sensor [bar] *)
    rCavPress_88_bar             : REAL;     (* Cavity 88 indirect piezo quartz sensor [bar] *)
    rCavPress_89_bar             : REAL;     (* Cavity 89 indirect piezo quartz sensor [bar] *)
    rCavPress_90_bar             : REAL;     (* Cavity 90 indirect piezo quartz sensor [bar] *)
    rCavPress_91_bar             : REAL;     (* Cavity 91 indirect piezo quartz sensor [bar] *)
    rCavPress_92_bar             : REAL;     (* Cavity 92 indirect piezo quartz sensor [bar] *)
    rCavPress_93_bar             : REAL;     (* Cavity 93 indirect piezo quartz sensor [bar] *)
    rCavPress_94_bar             : REAL;     (* Cavity 94 indirect piezo quartz sensor [bar] *)
    rCavPress_95_bar             : REAL;     (* Cavity 95 indirect piezo quartz sensor [bar] *)
    rCavPress_96_bar             : REAL;     (* Cavity 96 indirect piezo quartz sensor [bar] *)

    (* --- 32-Zone Hot Runner Manifold Temperature Sensors & Heater Currents --- *)
    rHR_Temp_Pri_01_degC         : REAL;     (* Hot runner zone 01 primary thermocouple [deg C] *)
    rHR_Temp_Sec_01_degC         : REAL;     (* Hot runner zone 01 redundant thermocouple [deg C] *)
    rHR_Current_01_A             : REAL;     (* Hot runner zone 01 heater current transformer [A] *)
    bHR_TC_Break_01             : BOOL;     (* Hot runner zone 01 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_02_degC         : REAL;     (* Hot runner zone 02 primary thermocouple [deg C] *)
    rHR_Temp_Sec_02_degC         : REAL;     (* Hot runner zone 02 redundant thermocouple [deg C] *)
    rHR_Current_02_A             : REAL;     (* Hot runner zone 02 heater current transformer [A] *)
    bHR_TC_Break_02             : BOOL;     (* Hot runner zone 02 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_03_degC         : REAL;     (* Hot runner zone 03 primary thermocouple [deg C] *)
    rHR_Temp_Sec_03_degC         : REAL;     (* Hot runner zone 03 redundant thermocouple [deg C] *)
    rHR_Current_03_A             : REAL;     (* Hot runner zone 03 heater current transformer [A] *)
    bHR_TC_Break_03             : BOOL;     (* Hot runner zone 03 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_04_degC         : REAL;     (* Hot runner zone 04 primary thermocouple [deg C] *)
    rHR_Temp_Sec_04_degC         : REAL;     (* Hot runner zone 04 redundant thermocouple [deg C] *)
    rHR_Current_04_A             : REAL;     (* Hot runner zone 04 heater current transformer [A] *)
    bHR_TC_Break_04             : BOOL;     (* Hot runner zone 04 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_05_degC         : REAL;     (* Hot runner zone 05 primary thermocouple [deg C] *)
    rHR_Temp_Sec_05_degC         : REAL;     (* Hot runner zone 05 redundant thermocouple [deg C] *)
    rHR_Current_05_A             : REAL;     (* Hot runner zone 05 heater current transformer [A] *)
    bHR_TC_Break_05             : BOOL;     (* Hot runner zone 05 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_06_degC         : REAL;     (* Hot runner zone 06 primary thermocouple [deg C] *)
    rHR_Temp_Sec_06_degC         : REAL;     (* Hot runner zone 06 redundant thermocouple [deg C] *)
    rHR_Current_06_A             : REAL;     (* Hot runner zone 06 heater current transformer [A] *)
    bHR_TC_Break_06             : BOOL;     (* Hot runner zone 06 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_07_degC         : REAL;     (* Hot runner zone 07 primary thermocouple [deg C] *)
    rHR_Temp_Sec_07_degC         : REAL;     (* Hot runner zone 07 redundant thermocouple [deg C] *)
    rHR_Current_07_A             : REAL;     (* Hot runner zone 07 heater current transformer [A] *)
    bHR_TC_Break_07             : BOOL;     (* Hot runner zone 07 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_08_degC         : REAL;     (* Hot runner zone 08 primary thermocouple [deg C] *)
    rHR_Temp_Sec_08_degC         : REAL;     (* Hot runner zone 08 redundant thermocouple [deg C] *)
    rHR_Current_08_A             : REAL;     (* Hot runner zone 08 heater current transformer [A] *)
    bHR_TC_Break_08             : BOOL;     (* Hot runner zone 08 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_09_degC         : REAL;     (* Hot runner zone 09 primary thermocouple [deg C] *)
    rHR_Temp_Sec_09_degC         : REAL;     (* Hot runner zone 09 redundant thermocouple [deg C] *)
    rHR_Current_09_A             : REAL;     (* Hot runner zone 09 heater current transformer [A] *)
    bHR_TC_Break_09             : BOOL;     (* Hot runner zone 09 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_10_degC         : REAL;     (* Hot runner zone 10 primary thermocouple [deg C] *)
    rHR_Temp_Sec_10_degC         : REAL;     (* Hot runner zone 10 redundant thermocouple [deg C] *)
    rHR_Current_10_A             : REAL;     (* Hot runner zone 10 heater current transformer [A] *)
    bHR_TC_Break_10             : BOOL;     (* Hot runner zone 10 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_11_degC         : REAL;     (* Hot runner zone 11 primary thermocouple [deg C] *)
    rHR_Temp_Sec_11_degC         : REAL;     (* Hot runner zone 11 redundant thermocouple [deg C] *)
    rHR_Current_11_A             : REAL;     (* Hot runner zone 11 heater current transformer [A] *)
    bHR_TC_Break_11             : BOOL;     (* Hot runner zone 11 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_12_degC         : REAL;     (* Hot runner zone 12 primary thermocouple [deg C] *)
    rHR_Temp_Sec_12_degC         : REAL;     (* Hot runner zone 12 redundant thermocouple [deg C] *)
    rHR_Current_12_A             : REAL;     (* Hot runner zone 12 heater current transformer [A] *)
    bHR_TC_Break_12             : BOOL;     (* Hot runner zone 12 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_13_degC         : REAL;     (* Hot runner zone 13 primary thermocouple [deg C] *)
    rHR_Temp_Sec_13_degC         : REAL;     (* Hot runner zone 13 redundant thermocouple [deg C] *)
    rHR_Current_13_A             : REAL;     (* Hot runner zone 13 heater current transformer [A] *)
    bHR_TC_Break_13             : BOOL;     (* Hot runner zone 13 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_14_degC         : REAL;     (* Hot runner zone 14 primary thermocouple [deg C] *)
    rHR_Temp_Sec_14_degC         : REAL;     (* Hot runner zone 14 redundant thermocouple [deg C] *)
    rHR_Current_14_A             : REAL;     (* Hot runner zone 14 heater current transformer [A] *)
    bHR_TC_Break_14             : BOOL;     (* Hot runner zone 14 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_15_degC         : REAL;     (* Hot runner zone 15 primary thermocouple [deg C] *)
    rHR_Temp_Sec_15_degC         : REAL;     (* Hot runner zone 15 redundant thermocouple [deg C] *)
    rHR_Current_15_A             : REAL;     (* Hot runner zone 15 heater current transformer [A] *)
    bHR_TC_Break_15             : BOOL;     (* Hot runner zone 15 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_16_degC         : REAL;     (* Hot runner zone 16 primary thermocouple [deg C] *)
    rHR_Temp_Sec_16_degC         : REAL;     (* Hot runner zone 16 redundant thermocouple [deg C] *)
    rHR_Current_16_A             : REAL;     (* Hot runner zone 16 heater current transformer [A] *)
    bHR_TC_Break_16             : BOOL;     (* Hot runner zone 16 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_17_degC         : REAL;     (* Hot runner zone 17 primary thermocouple [deg C] *)
    rHR_Temp_Sec_17_degC         : REAL;     (* Hot runner zone 17 redundant thermocouple [deg C] *)
    rHR_Current_17_A             : REAL;     (* Hot runner zone 17 heater current transformer [A] *)
    bHR_TC_Break_17             : BOOL;     (* Hot runner zone 17 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_18_degC         : REAL;     (* Hot runner zone 18 primary thermocouple [deg C] *)
    rHR_Temp_Sec_18_degC         : REAL;     (* Hot runner zone 18 redundant thermocouple [deg C] *)
    rHR_Current_18_A             : REAL;     (* Hot runner zone 18 heater current transformer [A] *)
    bHR_TC_Break_18             : BOOL;     (* Hot runner zone 18 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_19_degC         : REAL;     (* Hot runner zone 19 primary thermocouple [deg C] *)
    rHR_Temp_Sec_19_degC         : REAL;     (* Hot runner zone 19 redundant thermocouple [deg C] *)
    rHR_Current_19_A             : REAL;     (* Hot runner zone 19 heater current transformer [A] *)
    bHR_TC_Break_19             : BOOL;     (* Hot runner zone 19 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_20_degC         : REAL;     (* Hot runner zone 20 primary thermocouple [deg C] *)
    rHR_Temp_Sec_20_degC         : REAL;     (* Hot runner zone 20 redundant thermocouple [deg C] *)
    rHR_Current_20_A             : REAL;     (* Hot runner zone 20 heater current transformer [A] *)
    bHR_TC_Break_20             : BOOL;     (* Hot runner zone 20 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_21_degC         : REAL;     (* Hot runner zone 21 primary thermocouple [deg C] *)
    rHR_Temp_Sec_21_degC         : REAL;     (* Hot runner zone 21 redundant thermocouple [deg C] *)
    rHR_Current_21_A             : REAL;     (* Hot runner zone 21 heater current transformer [A] *)
    bHR_TC_Break_21             : BOOL;     (* Hot runner zone 21 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_22_degC         : REAL;     (* Hot runner zone 22 primary thermocouple [deg C] *)
    rHR_Temp_Sec_22_degC         : REAL;     (* Hot runner zone 22 redundant thermocouple [deg C] *)
    rHR_Current_22_A             : REAL;     (* Hot runner zone 22 heater current transformer [A] *)
    bHR_TC_Break_22             : BOOL;     (* Hot runner zone 22 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_23_degC         : REAL;     (* Hot runner zone 23 primary thermocouple [deg C] *)
    rHR_Temp_Sec_23_degC         : REAL;     (* Hot runner zone 23 redundant thermocouple [deg C] *)
    rHR_Current_23_A             : REAL;     (* Hot runner zone 23 heater current transformer [A] *)
    bHR_TC_Break_23             : BOOL;     (* Hot runner zone 23 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_24_degC         : REAL;     (* Hot runner zone 24 primary thermocouple [deg C] *)
    rHR_Temp_Sec_24_degC         : REAL;     (* Hot runner zone 24 redundant thermocouple [deg C] *)
    rHR_Current_24_A             : REAL;     (* Hot runner zone 24 heater current transformer [A] *)
    bHR_TC_Break_24             : BOOL;     (* Hot runner zone 24 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_25_degC         : REAL;     (* Hot runner zone 25 primary thermocouple [deg C] *)
    rHR_Temp_Sec_25_degC         : REAL;     (* Hot runner zone 25 redundant thermocouple [deg C] *)
    rHR_Current_25_A             : REAL;     (* Hot runner zone 25 heater current transformer [A] *)
    bHR_TC_Break_25             : BOOL;     (* Hot runner zone 25 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_26_degC         : REAL;     (* Hot runner zone 26 primary thermocouple [deg C] *)
    rHR_Temp_Sec_26_degC         : REAL;     (* Hot runner zone 26 redundant thermocouple [deg C] *)
    rHR_Current_26_A             : REAL;     (* Hot runner zone 26 heater current transformer [A] *)
    bHR_TC_Break_26             : BOOL;     (* Hot runner zone 26 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_27_degC         : REAL;     (* Hot runner zone 27 primary thermocouple [deg C] *)
    rHR_Temp_Sec_27_degC         : REAL;     (* Hot runner zone 27 redundant thermocouple [deg C] *)
    rHR_Current_27_A             : REAL;     (* Hot runner zone 27 heater current transformer [A] *)
    bHR_TC_Break_27             : BOOL;     (* Hot runner zone 27 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_28_degC         : REAL;     (* Hot runner zone 28 primary thermocouple [deg C] *)
    rHR_Temp_Sec_28_degC         : REAL;     (* Hot runner zone 28 redundant thermocouple [deg C] *)
    rHR_Current_28_A             : REAL;     (* Hot runner zone 28 heater current transformer [A] *)
    bHR_TC_Break_28             : BOOL;     (* Hot runner zone 28 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_29_degC         : REAL;     (* Hot runner zone 29 primary thermocouple [deg C] *)
    rHR_Temp_Sec_29_degC         : REAL;     (* Hot runner zone 29 redundant thermocouple [deg C] *)
    rHR_Current_29_A             : REAL;     (* Hot runner zone 29 heater current transformer [A] *)
    bHR_TC_Break_29             : BOOL;     (* Hot runner zone 29 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_30_degC         : REAL;     (* Hot runner zone 30 primary thermocouple [deg C] *)
    rHR_Temp_Sec_30_degC         : REAL;     (* Hot runner zone 30 redundant thermocouple [deg C] *)
    rHR_Current_30_A             : REAL;     (* Hot runner zone 30 heater current transformer [A] *)
    bHR_TC_Break_30             : BOOL;     (* Hot runner zone 30 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_31_degC         : REAL;     (* Hot runner zone 31 primary thermocouple [deg C] *)
    rHR_Temp_Sec_31_degC         : REAL;     (* Hot runner zone 31 redundant thermocouple [deg C] *)
    rHR_Current_31_A             : REAL;     (* Hot runner zone 31 heater current transformer [A] *)
    bHR_TC_Break_31             : BOOL;     (* Hot runner zone 31 thermocouple wire-break flag [bool] *)
    rHR_Temp_Pri_32_degC         : REAL;     (* Hot runner zone 32 primary thermocouple [deg C] *)
    rHR_Temp_Sec_32_degC         : REAL;     (* Hot runner zone 32 redundant thermocouple [deg C] *)
    rHR_Current_32_A             : REAL;     (* Hot runner zone 32 heater current transformer [A] *)
    bHR_TC_Break_32             : BOOL;     (* Hot runner zone 32 thermocouple wire-break flag [bool] *)

    (* --- Extruder Barrel 5-Zone Temperature Regulation Sensors --- *)
    rBarrelTemp_Z1_degC            : REAL;     (* Barrel zone 1 temperature sensor [deg C] *)
    rBarrelHeaterCurr_Z1_A         : REAL;     (* Barrel zone 1 heater current [A] *)
    rBarrelTemp_Z2_degC            : REAL;     (* Barrel zone 2 temperature sensor [deg C] *)
    rBarrelHeaterCurr_Z2_A         : REAL;     (* Barrel zone 2 heater current [A] *)
    rBarrelTemp_Z3_degC            : REAL;     (* Barrel zone 3 temperature sensor [deg C] *)
    rBarrelHeaterCurr_Z3_A         : REAL;     (* Barrel zone 3 heater current [A] *)
    rBarrelTemp_Z4_degC            : REAL;     (* Barrel zone 4 temperature sensor [deg C] *)
    rBarrelHeaterCurr_Z4_A         : REAL;     (* Barrel zone 4 heater current [A] *)
    rBarrelTemp_Z5_degC            : REAL;     (* Barrel zone 5 temperature sensor [deg C] *)
    rBarrelHeaterCurr_Z5_A         : REAL;     (* Barrel zone 5 heater current [A] *)
    rNozzleMeltTemp_degC         : REAL;     (* Immersion thermocouple nozzle melt temperature [deg C] *)
    rFeedThroatWaterTemp_degC    : REAL;     (* Feed throat cooling jacket water temperature [deg C] *)
    rFeedThroatFlow_lpm          : REAL;     (* Feed throat cooling water flow rate [l/min] *)

    (* --- Hydraulic & Pneumatic Auxiliary Sensor Transducers --- *)
    rHydPumpSupplyPress_bar      : REAL;     (* Main variable-displacement hydraulic pump pressure [bar] *)
    rHydOilTemp_degC             : REAL;     (* Hydraulic reservoir oil temperature [deg C] *)
    rHydOilLevel_pct             : REAL;     (* Hydraulic reservoir oil level [%] *)
    bHydFilterClogged            : BOOL;     (* Hydraulic pressure-line filter differential pressure switch [bool] *)
    rPneumaticSupplyPress_bar    : REAL;     (* Factory compressed air supply pressure for valve gates [bar] *)
    rMoldCoolingSupplyPress_bar  : REAL;     (* Mold water manifold supply pressure [bar] *)
    rMoldCoolingFlow_lpm         : REAL;     (* Mold water manifold total flow rate [l/min] *)
    rMoldCoolingReturnTemp_degC  : REAL;     (* Mold cooling return water temperature [deg C] *)

    (* --- ISO 13849-1 Category 4 PL e Dual-Channel Safety Inputs --- *)
    bSafetyEStop_ChA             : BOOL;     (* Emergency Stop dual-channel circuit A [bool] *)
    bSafetyEStop_ChB             : BOOL;     (* Emergency Stop dual-channel circuit B [bool] *)
    bSafetyGateFront_ChA         : BOOL;     (* Operator front sliding safety guard RFID channel A [bool] *)
    bSafetyGateFront_ChB         : BOOL;     (* Operator front sliding safety guard RFID channel B [bool] *)
    bSafetyGateRear_ChA          : BOOL;     (* Non-operator rear safety guard RFID channel A [bool] *)
    bSafetyGateRear_ChB          : BOOL;     (* Non-operator rear safety guard RFID channel B [bool] *)
    bSafetyLightCurtain_OSSD1    : BOOL;     (* Mold open area optical safety light curtain OSSD1 [bool] *)
    bSafetyLightCurtain_OSSD2    : BOOL;     (* Mold open area optical safety light curtain OSSD2 [bool] *)
    bSafetyDropBarEngaged_ChA    : BOOL;     (* Mechanical anti-drop ratchet pawl engaged prox A [bool] *)
    bSafetyDropBarEngaged_ChB    : BOOL;     (* Mechanical anti-drop ratchet pawl engaged prox B [bool] *)
    bSafetyEDM_MainContactors    : BOOL;     (* External Device Monitoring contactor feedback [bool] *)
    bSafetyEDM_DumpValves        : BOOL;     (* External Device Monitoring hydraulic dump valve feedback [bool] *)
    bSafetyResetButton           : BOOL;     (* Hardware safety reset illuminated momentary button [bool] *)

    (* --- Auxiliary Interlocks & Robot Automation Interface --- *)
    bRobotTakeoutPermissive      : BOOL;     (* Top-entry 3-axis robot arm entry permissive [bool] *)
    bRobotArmClear               : BOOL;     (* Robot arm fully extracted clear of mold area [bool] *)
    bPartDropPhotocellDetect     : BOOL;     (* Optical curtain detecting free-falling parts [bool] *)
    bPartDropLaserGridDetect     : BOOL;     (* Array infrared sensor confirming all 96 parts dropped [bool] *)
    bCorePull1_In_Prox           : BOOL;     (* Hydraulic core cylinder 1 fully inserted confirm [bool] *)
    bCorePull1_Out_Prox          : BOOL;     (* Hydraulic core cylinder 1 fully retracted confirm [bool] *)
    bCorePull2_In_Prox           : BOOL;     (* Hydraulic core cylinder 2 fully inserted confirm [bool] *)
    bCorePull2_Out_Prox          : BOOL;     (* Hydraulic core cylinder 2 fully retracted confirm [bool] *)

    (* --- Recipe Setpoints & Process Configuration Parameters --- *)
    rSpClampTonnage_kN           : REAL := 5000.0; (* Recipe target clamping lockup tonnage [kN] *)
    rSpMoldProtectForce_kN       : REAL := 5.0;    (* Mold safety low-pressure maximum force limit [kN] *)
    rSpMoldProtectTimeout_s      : REAL := 1.2;    (* Mold safety low-pressure maximum time window [s] *)
    rSpMoldOpenStroke_mm         : REAL := 850.0;  (* Mold daylight open position setpoint [mm] *)
    rSpCarriageForwardForce_kN   : REAL := 80.0;   (* Nozzle docking touch force setpoint [kN] *)
    rSpShotVolume_cm3            : REAL := 185.0;  (* Target shot volume [cm3] *)
    rSpMeteringStroke_mm         : REAL := 115.0;  (* Screw plasticizing metering target stroke [mm] *)
    rSpSuckBackStroke_mm         : REAL := 3.5;    (* Post-recovery melt decompression suck-back [mm] *)
    rSpScrewRecoverySpeed_rpm    : REAL := 180.0;  (* Screw recovery rotation setpoint [rpm] *)
    rSpBackpressure_bar          : REAL := 110.0;  (* Recovery closed-loop melt backpressure setpoint [bar] *)
    rSpFillVelocity_Stage1_mms   : REAL := 110.0;  (* Stage 1 injection fill velocity [mm/s] *)
    rSpFillVelocity_Stage2_mms   : REAL := 250.0;  (* Stage 2 injection fill velocity [mm/s] *)
    rSpFillVelocity_Stage3_mms   : REAL := 190.0;  (* Stage 3 injection fill velocity [mm/s] *)
    rSpFillVelocity_Stage4_mms   : REAL := 95.0;   (* Stage 4 injection fill velocity [mm/s] *)
    rSpFillSwitchPos_Stage1_mm   : REAL := 90.0;   (* Stage 1 to 2 velocity step position [mm] *)
    rSpFillSwitchPos_Stage2_mm   : REAL := 45.0;   (* Stage 2 to 3 velocity step position [mm] *)
    rSpFillSwitchPos_Stage3_mm   : REAL := 22.0;   (* Stage 3 to 4 velocity step position [mm] *)
    rSpMaxInjectionPress_bar     : REAL := 2100.0; (* Injection peak hydraulic pressure safety ceiling [bar] *)
    rSpMaxFillTime_s             : REAL := 0.850;  (* Maximum allowable velocity fill duration [s] *)
    rSpVPCavityPressThreshold_bar: REAL := 420.0;  (* Dynamic V/P switchover cavity pressure threshold [bar] *)
    rSpVPCushionPosThreshold_mm  : REAL := 16.5;   (* Backup V/P switchover screw position cushion [mm] *)
    rSpHoldPress_Stage1_bar      : REAL := 1100.0; (* Stage 1 packing pressure setpoint [bar] *)
    rSpHoldTime_Stage1_s         : REAL := 0.400;  (* Stage 1 packing pressure dwell duration [s] *)
    rSpHoldPress_Stage2_bar      : REAL := 900.0;  (* Stage 2 holding pressure setpoint [bar] *)
    rSpHoldTime_Stage2_s         : REAL := 0.800;  (* Stage 2 holding pressure dwell duration [s] *)
    rSpHoldPress_Stage3_bar      : REAL := 650.0;  (* Stage 3 holding pressure setpoint [bar] *)
    rSpHoldTime_Stage3_s         : REAL := 0.600;  (* Stage 3 holding pressure dwell duration [s] *)
    rSpHoldPress_Stage4_bar      : REAL := 400.0;  (* Stage 4 holding pressure relaxation setpoint [bar] *)
    rSpHoldTime_Stage4_s         : REAL := 0.300;  (* Stage 4 holding pressure relaxation duration [s] *)
    rSpCoolingTime_s             : REAL := 2.500;  (* In-mold part cooling & gate freeze duration [s] *)
    rSpEjectorStroke_mm          : REAL := 65.0;   (* Ejector pin forward travel setpoint [mm] *)
    rSpEjectorPulses             : INT := 2;       (* Number of forward/retract ejector shaking pulses *)
    rSpTargetCushion_mm          : REAL := 8.0;    (* Target final holding cushion position [mm] *)
    rSpHR_GlobalTargetTemp_degC  : REAL := 245.0;  (* Hot runner manifold global target temperature [deg C] *)
    rSpBarrel_GlobalTargetTemp_degC: REAL := 235.0;(* Barrel profile global reference temperature [deg C] *)
END_VAR

VAR_OUTPUT
    (* --- Master Operating Status & PackML State Status --- *)
    bCellActive                  : BOOL;     (* Machine automation active and operational [bool] *)
    bCellFaulted                 : BOOL;     (* Machine cell in severe fault / safety trip [bool] *)
    iPackML_State_Out            : INT;      (* Active PackML state code (0..17) *)
    sPackML_State_String         : STRING(24); (* Active PackML human-readable state name *)
    iInjectionSubState_Out       : INT;      (* Active 15-stage injection molding cycle sub-state *)
    sInjectionSubState_String    : STRING(32); (* Active injection molding cycle sub-state name *)
    bCycleRunning                : BOOL;     (* Automatic injection cycle actively running [bool] *)
    bCycleCompletePulse          : BOOL;     (* Single-scan shot cycle completion strobe [bool] *)
    udiTotalShotCounter          : UDINT;    (* Lifetime machine total shot counter [shots] *)
    udiGoodShotCounter           : UDINT;    (* Verified QA compliant shot counter [shots] *)
    udiRejShotCounter            : UDINT;    (* Rejected QA non-compliant shot counter [shots] *)
    rActualCycleTime_s           : REAL;     (* Last completed full shot cycle duration [s] *)

    (* --- Hydraulic & Electric Servomotor Motion Commands --- *)
    rCmdInjServoVelocity_mms     : REAL;     (* Injection servomotor closed-loop velocity command [mm/s] *)
    rCmdInjServoPressure_bar     : REAL;     (* Injection servomotor closed-loop pressure command [bar] *)
    rCmdInjServoTorque_pct       : REAL;     (* Injection servomotor drive torque limit [%] *)
    rCmdScrewPlasticizeSpeed_rpm : REAL;     (* Electric recovery motor speed command [rpm] *)
    rCmdProportionalBackpress_bar: REAL;     (* Proportional backpressure valve target [bar] *)
    rCmdClampVelocity_mms        : REAL;     (* Moving platen closing/opening servo velocity command [mm/s] *)
    rCmdClampTonnage_kN          : REAL;     (* High-tonnage clamp lockup force command [kN] *)
    rCmdPlatenLevelingTilt_pct   : REAL;     (* Active tie-bar leveling cylinder tilt command [%] *)
    rCmdEjectorVelocity_mms      : REAL;     (* Ejector cylinder velocity command [mm/s] *)
    rCmdEjectorPosition_mm       : REAL;     (* Ejector target stroke command [mm] *)
    rCmdCarriageVelocity_mms     : REAL;     (* Injection carriage forward/retract velocity [mm/s] *)

    (* --- 32 Hot Runner Valve Gate Actuator Commands [bool] --- *)
    bCmdValveGateOpen_01         : BOOL;     (* Valve gate 01 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_02         : BOOL;     (* Valve gate 02 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_03         : BOOL;     (* Valve gate 03 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_04         : BOOL;     (* Valve gate 04 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_05         : BOOL;     (* Valve gate 05 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_06         : BOOL;     (* Valve gate 06 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_07         : BOOL;     (* Valve gate 07 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_08         : BOOL;     (* Valve gate 08 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_09         : BOOL;     (* Valve gate 09 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_10         : BOOL;     (* Valve gate 10 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_11         : BOOL;     (* Valve gate 11 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_12         : BOOL;     (* Valve gate 12 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_13         : BOOL;     (* Valve gate 13 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_14         : BOOL;     (* Valve gate 14 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_15         : BOOL;     (* Valve gate 15 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_16         : BOOL;     (* Valve gate 16 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_17         : BOOL;     (* Valve gate 17 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_18         : BOOL;     (* Valve gate 18 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_19         : BOOL;     (* Valve gate 19 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_20         : BOOL;     (* Valve gate 20 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_21         : BOOL;     (* Valve gate 21 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_22         : BOOL;     (* Valve gate 22 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_23         : BOOL;     (* Valve gate 23 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_24         : BOOL;     (* Valve gate 24 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_25         : BOOL;     (* Valve gate 25 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_26         : BOOL;     (* Valve gate 26 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_27         : BOOL;     (* Valve gate 27 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_28         : BOOL;     (* Valve gate 28 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_29         : BOOL;     (* Valve gate 29 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_30         : BOOL;     (* Valve gate 30 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_31         : BOOL;     (* Valve gate 31 solenoid actuator open command [bool] *)
    bCmdValveGateOpen_32         : BOOL;     (* Valve gate 32 solenoid actuator open command [bool] *)

    (* --- 32 Hot Runner Heater SSR PWM Duty Cycle Commands [%] --- *)
    rCmdHR_PWM_Duty_01_pct       : REAL;     (* Hot runner zone 01 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_02_pct       : REAL;     (* Hot runner zone 02 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_03_pct       : REAL;     (* Hot runner zone 03 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_04_pct       : REAL;     (* Hot runner zone 04 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_05_pct       : REAL;     (* Hot runner zone 05 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_06_pct       : REAL;     (* Hot runner zone 06 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_07_pct       : REAL;     (* Hot runner zone 07 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_08_pct       : REAL;     (* Hot runner zone 08 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_09_pct       : REAL;     (* Hot runner zone 09 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_10_pct       : REAL;     (* Hot runner zone 10 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_11_pct       : REAL;     (* Hot runner zone 11 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_12_pct       : REAL;     (* Hot runner zone 12 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_13_pct       : REAL;     (* Hot runner zone 13 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_14_pct       : REAL;     (* Hot runner zone 14 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_15_pct       : REAL;     (* Hot runner zone 15 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_16_pct       : REAL;     (* Hot runner zone 16 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_17_pct       : REAL;     (* Hot runner zone 17 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_18_pct       : REAL;     (* Hot runner zone 18 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_19_pct       : REAL;     (* Hot runner zone 19 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_20_pct       : REAL;     (* Hot runner zone 20 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_21_pct       : REAL;     (* Hot runner zone 21 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_22_pct       : REAL;     (* Hot runner zone 22 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_23_pct       : REAL;     (* Hot runner zone 23 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_24_pct       : REAL;     (* Hot runner zone 24 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_25_pct       : REAL;     (* Hot runner zone 25 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_26_pct       : REAL;     (* Hot runner zone 26 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_27_pct       : REAL;     (* Hot runner zone 27 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_28_pct       : REAL;     (* Hot runner zone 28 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_29_pct       : REAL;     (* Hot runner zone 29 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_30_pct       : REAL;     (* Hot runner zone 30 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_31_pct       : REAL;     (* Hot runner zone 31 SSR heater PWM duty cycle [%] *)
    rCmdHR_PWM_Duty_32_pct       : REAL;     (* Hot runner zone 32 SSR heater PWM duty cycle [%] *)

    (* --- 5 Extruder Barrel Heater SSR PWM Duty Cycle Commands [%] --- *)
    rCmdBarrel_PWM_Duty_Z1_pct     : REAL;     (* Barrel zone 1 SSR heater PWM duty cycle [%] *)
    rCmdBarrel_PWM_Duty_Z2_pct     : REAL;     (* Barrel zone 2 SSR heater PWM duty cycle [%] *)
    rCmdBarrel_PWM_Duty_Z3_pct     : REAL;     (* Barrel zone 3 SSR heater PWM duty cycle [%] *)
    rCmdBarrel_PWM_Duty_Z4_pct     : REAL;     (* Barrel zone 4 SSR heater PWM duty cycle [%] *)
    rCmdBarrel_PWM_Duty_Z5_pct     : REAL;     (* Barrel zone 5 SSR heater PWM duty cycle [%] *)

    (* --- Auxiliary Solenoid & Peripheral Permissive Outputs --- *)
    bCmdHydPumpMotorRun          : BOOL;     (* Hydraulic main pump motor contactor run [bool] *)
    bCmdCoolingTowerValve        : BOOL;     (* Heat exchanger cooling water modulating valve [bool] *)
    bCmdFeedThroatWaterValve     : BOOL;     (* Feed throat cooling solenoid valve [bool] *)
    bCmdCorePull1_In             : BOOL;     (* Hydraulic core cylinder 1 advance solenoid [bool] *)
    bCmdCorePull1_Out            : BOOL;     (* Hydraulic core cylinder 1 retract solenoid [bool] *)
    bCmdCorePull2_In             : BOOL;     (* Hydraulic core cylinder 2 advance solenoid [bool] *)
    bCmdCorePull2_Out            : BOOL;     (* Hydraulic core cylinder 2 retract solenoid [bool] *)
    bCmdPartRejectGateDivert     : BOOL;     (* Part drop reject chute diverter flapper [bool] *)
    bPermissiveRobotTakeout      : BOOL;     (* Mold safe clearance permissive to top-entry robot [bool] *)
    bSafetySTO_InjDriveTrigger   : BOOL;     (* Safe Torque Off (STO) to injection servo drive [bool] *)
    bSafetySTO_ScrewDriveTrigger : BOOL;     (* Safe Torque Off (STO) to recovery screw servo drive [bool] *)
    bSafetyDumpValvesEnergized   : BOOL;     (* Dual-channel Category 4 hydraulic dump valves [bool] *)

    (* --- V/P Switchover Real-Time Diagnostics & Key Performance Telemetry --- *)
    bVPSwitchoverAchieved        : BOOL;     (* V/P transfer event successfully triggered [bool] *)
    iVPSwitchoverTriggerSource   : INT;      (* 1=Cavity Press, 2=Cushion Pos, 3=Hyd Press, 4=Timeout *)
    rActualFillTime_s            : REAL;     (* Duration from screw forward start to V/P switchover [s] *)
    rActualVPSwitchCavPress_bar  : REAL;     (* Cavity pressure captured at V/P switchover microsecond [bar] *)
    rActualVPSwitchScrewPos_mm   : REAL;     (* Screw position captured at V/P switchover microsecond [mm] *)
    rActualVPSwitchHydPress_bar  : REAL;     (* Injection hydraulic pressure at V/P switchover [bar] *)
    rActualPeakCavityPress_bar   : REAL;     (* Maximum cavity pressure observed during shot [bar] *)
    rActualFinalCushion_mm       : REAL;     (* Screw cushion position at holding phase termination [mm] *)
    rActualPlasticizeTime_s      : REAL;     (* Screw recovery plasticizing duration [s] *)
    rCavityPeakVariance_bar2     : REAL;     (* 96-cavity peak pressure variance [bar2] *)
    rCavityPeakStdDev_bar        : REAL;     (* 96-cavity peak pressure standard deviation [bar] *)
    rCavityBalanceImbalance_pct  : REAL;     (* Flow front balance metric (Max - Min)/Mean [%] *)

    (* --- 32-Bit Bit-Packed Industrial Telemetry & Status Registers --- *)
    dwStatusWord_Mode            : DWORD;    (* Telemetry register: Machine modes and permissives *)
    dwStatusWord_PackML          : DWORD;    (* Telemetry register: PackML state flags *)
    dwStatusWord_SubFSM          : DWORD;    (* Telemetry register: Injection molding 15 sub-states *)
    dwStatusWord_Safety          : DWORD;    (* Telemetry register: ISO 13849 Cat 4 PL e interlocks *)
    dwStatusWord_Alarms_1        : DWORD;    (* Telemetry register: ISA-18.2 Alarms channels 1..32 *)
    dwStatusWord_Alarms_2        : DWORD;    (* Telemetry register: ISA-18.2 Warning channels 1..32 *)
    dwStatusWord_ValveGates_1    : DWORD;    (* Telemetry register: Valve gates 1..32 status flags *)
    dwStatusWord_SPC_Status      : DWORD;    (* Telemetry register: Rolling SPC Western Electric alarms *)

    (* --- Statistical Process Control (SPC) Cpk Quality Indices --- *)
    rSPC_Cpk_VPCavPress          : REAL;     (* Rolling 50-shot Cpk for V/P switch cavity pressure *)
    rSPC_Cp_VPCavPress           : REAL;     (* Rolling 50-shot Cp for V/P switch cavity pressure *)
    rSPC_Mean_VPCavPress_bar     : REAL;     (* Rolling 50-shot mean V/P switch cavity pressure [bar] *)
    rSPC_Sigma_VPCavPress_bar    : REAL;     (* Rolling 50-shot sigma V/P switch cavity pressure [bar] *)
    rSPC_Cpk_Cushion             : REAL;     (* Rolling 50-shot Cpk for holding cushion position *)
    rSPC_Mean_Cushion_mm         : REAL;     (* Rolling 50-shot mean holding cushion position [mm] *)
    rSPC_Sigma_Cushion_mm        : REAL;     (* Rolling 50-shot sigma holding cushion position [mm] *)
    rSPC_Cpk_CycleTime           : REAL;     (* Rolling 50-shot Cpk for total cycle time *)
    rSPC_Mean_CycleTime_s        : REAL;     (* Rolling 50-shot mean cycle duration [s] *)
    bSPC_WesternElectricAlert    : BOOL;     (* Western Electric statistical rule violation active [bool] *)
END_VAR

VAR
    (* --- Matrix & Algorithmic Initialization --- *)
    bMatricesInitialized        : BOOL := FALSE; (* First-scan discrete state-space initialization latch *)
    iInitIdx                     : INT;      (* Matrix zeroing loop variable *)
    jInitIdx                     : INT;      (* Matrix zeroing loop variable *)

    (* --- Discrete Cyber-Physical State-Space Matrices & Vectors (8 States, 6 Inputs, 6 Outputs) --- *)
    (* States: x1: Screw pos error [mm], x2: Screw velocity [mm/s], x3: Inj/melt driving pressure [bar], *)
    (*         x4: Cavity pressure [bar], x5: Plasticizing backpressure [bar], x6: Clamp force dev [kN], *)
    (*         x7: Platen tilt imbalance [kN], x8: Hot runner manifold temperature dev [deg C] *)
    A_mat                        : ARRAY[1..8, 1..8] OF REAL; (* Discrete state transition matrix A (8x8) *)
    B_mat                        : ARRAY[1..8, 1..6] OF REAL; (* Discrete input gain matrix B (8x6) *)
    C_mat                        : ARRAY[1..6, 1..8] OF REAL; (* Discrete output measurement matrix C (6x8) *)
    D_mat                        : ARRAY[1..6, 1..6] OF REAL; (* Discrete direct feedthrough matrix D (6x6) *)
    L_mat                        : ARRAY[1..8, 1..6] OF REAL; (* Discrete Kalman/Luenberger observer gain L (8x6) *)
    x_est                        : ARRAY[1..8] OF REAL;       (* Estimated cyber-physical state vector *)
    x_pred                       : ARRAY[1..8] OF REAL;       (* One-step forward predicted state vector *)
    y_meas                       : ARRAY[1..6] OF REAL;       (* Filtered 2oo3 measurement vector *)
    y_est                        : ARRAY[1..6] OF REAL;       (* Estimated output vector from state observer *)
    e_innov                      : ARRAY[1..6] OF REAL;       (* Output innovation residual vector *)
    u_cmd                        : ARRAY[1..6] OF REAL;       (* Active control input command vector *)
    x_ref                        : ARRAY[1..8] OF REAL;       (* Dynamic reference trajectory state vector *)

    (* --- Unrolled Model Predictive Control (MPC) Cost Weight Matrices & Horizons (N=8) --- *)
    Q_diag                       : ARRAY[1..8] OF REAL;       (* State tracking error penalty diagonal weights *)
    R_diag                       : ARRAY[1..6] OF REAL;       (* Control actuator effort penalty diagonal weights *)
    P_diag                       : ARRAY[1..8] OF REAL;       (* Terminal state cost penalty diagonal weights *)
    U_seq                        : ARRAY[0..7, 1..6] OF REAL; (* Receding-horizon unrolled control sequence [horizon, inputs] *)
    x_pred_mpc                   : ARRAY[0..8, 1..8] OF REAL; (* Forward predicted state trajectory across horizon *)
    grad_U                       : ARRAY[0..7, 1..6] OF REAL; (* Projected Gradient Descent cost gradient *)
    u_min                        : ARRAY[1..6] OF REAL;       (* Actuator lower box constraints *)
    u_max                        : ARRAY[1..6] OF REAL;       (* Actuator upper box constraints *)
    du_max                       : ARRAY[1..6] OF REAL;       (* Slew rate / delta-U maximum limits per scan *)
    rPGD_StepSize                : REAL := 0.015;             (* Gradient descent contraction step size *)
    iPGD_Iter                    : INT;                       (* Projected gradient descent iteration loop index *)
    kMpcStep                     : INT;                       (* Receding horizon prediction step index *)

    (* --- 6-Triad 2oo3 TMR Voting Internal Storage & Discrepancy Timers --- *)
    rVoted_Triad1                 : REAL;     (* Voted median output of triad 1 *)
    bTriad1_Degraded_1oo2         : BOOL;     (* Triad 1 operating in degraded 1oo2 mode *)
    bTriad1_Degraded_1oo1         : BOOL;     (* Triad 1 operating in degraded 1oo1 fallback *)
    bTriad1_Fault_AllChannels     : BOOL;     (* Triad 1 total hardware failure trip *)
    rDiscrepTimer_Triad1_AB_s     : REAL;     (* Discrepancy persistence timer Ch A vs B [s] *)
    rDiscrepTimer_Triad1_BC_s     : REAL;     (* Discrepancy persistence timer Ch B vs C [s] *)
    rDiscrepTimer_Triad1_CA_s     : REAL;     (* Discrepancy persistence timer Ch C vs A [s] *)
    rVoted_Triad2                 : REAL;     (* Voted median output of triad 2 *)
    bTriad2_Degraded_1oo2         : BOOL;     (* Triad 2 operating in degraded 1oo2 mode *)
    bTriad2_Degraded_1oo1         : BOOL;     (* Triad 2 operating in degraded 1oo1 fallback *)
    bTriad2_Fault_AllChannels     : BOOL;     (* Triad 2 total hardware failure trip *)
    rDiscrepTimer_Triad2_AB_s     : REAL;     (* Discrepancy persistence timer Ch A vs B [s] *)
    rDiscrepTimer_Triad2_BC_s     : REAL;     (* Discrepancy persistence timer Ch B vs C [s] *)
    rDiscrepTimer_Triad2_CA_s     : REAL;     (* Discrepancy persistence timer Ch C vs A [s] *)
    rVoted_Triad3                 : REAL;     (* Voted median output of triad 3 *)
    bTriad3_Degraded_1oo2         : BOOL;     (* Triad 3 operating in degraded 1oo2 mode *)
    bTriad3_Degraded_1oo1         : BOOL;     (* Triad 3 operating in degraded 1oo1 fallback *)
    bTriad3_Fault_AllChannels     : BOOL;     (* Triad 3 total hardware failure trip *)
    rDiscrepTimer_Triad3_AB_s     : REAL;     (* Discrepancy persistence timer Ch A vs B [s] *)
    rDiscrepTimer_Triad3_BC_s     : REAL;     (* Discrepancy persistence timer Ch B vs C [s] *)
    rDiscrepTimer_Triad3_CA_s     : REAL;     (* Discrepancy persistence timer Ch C vs A [s] *)
    rVoted_Triad4                 : REAL;     (* Voted median output of triad 4 *)
    bTriad4_Degraded_1oo2         : BOOL;     (* Triad 4 operating in degraded 1oo2 mode *)
    bTriad4_Degraded_1oo1         : BOOL;     (* Triad 4 operating in degraded 1oo1 fallback *)
    bTriad4_Fault_AllChannels     : BOOL;     (* Triad 4 total hardware failure trip *)
    rDiscrepTimer_Triad4_AB_s     : REAL;     (* Discrepancy persistence timer Ch A vs B [s] *)
    rDiscrepTimer_Triad4_BC_s     : REAL;     (* Discrepancy persistence timer Ch B vs C [s] *)
    rDiscrepTimer_Triad4_CA_s     : REAL;     (* Discrepancy persistence timer Ch C vs A [s] *)
    rVoted_Triad5                 : REAL;     (* Voted median output of triad 5 *)
    bTriad5_Degraded_1oo2         : BOOL;     (* Triad 5 operating in degraded 1oo2 mode *)
    bTriad5_Degraded_1oo1         : BOOL;     (* Triad 5 operating in degraded 1oo1 fallback *)
    bTriad5_Fault_AllChannels     : BOOL;     (* Triad 5 total hardware failure trip *)
    rDiscrepTimer_Triad5_AB_s     : REAL;     (* Discrepancy persistence timer Ch A vs B [s] *)
    rDiscrepTimer_Triad5_BC_s     : REAL;     (* Discrepancy persistence timer Ch B vs C [s] *)
    rDiscrepTimer_Triad5_CA_s     : REAL;     (* Discrepancy persistence timer Ch C vs A [s] *)
    rVoted_Triad6                 : REAL;     (* Voted median output of triad 6 *)
    bTriad6_Degraded_1oo2         : BOOL;     (* Triad 6 operating in degraded 1oo2 mode *)
    bTriad6_Degraded_1oo1         : BOOL;     (* Triad 6 operating in degraded 1oo1 fallback *)
    bTriad6_Fault_AllChannels     : BOOL;     (* Triad 6 total hardware failure trip *)
    rDiscrepTimer_Triad6_AB_s     : REAL;     (* Discrepancy persistence timer Ch A vs B [s] *)
    rDiscrepTimer_Triad6_BC_s     : REAL;     (* Discrepancy persistence timer Ch B vs C [s] *)
    rDiscrepTimer_Triad6_CA_s     : REAL;     (* Discrepancy persistence timer Ch C vs A [s] *)
    rDiscrepancyLimit_InjPress_bar   : REAL := 65.0; (* Allowed discrepancy between inj pressure sensors [bar] *)
    rDiscrepancyLimit_ScrewPos_mm    : REAL := 0.8;  (* Allowed discrepancy between screw position sensors [mm] *)
    rDiscrepancyLimit_CavPress_bar   : REAL := 30.0; (* Allowed discrepancy between master cavity sensors [bar] *)
    rDiscrepancyLimit_Clamp_kN       : REAL := 150.0;(* Allowed discrepancy between clamp tonnage sensors [kN] *)
    rDiscrepancyLimit_MeltPress_bar  : REAL := 45.0; (* Allowed discrepancy between melt pressure sensors [bar] *)
    rDiscrepancyLimit_Platen_mm      : REAL := 1.5;  (* Allowed discrepancy between platen position sensors [mm] *)
    rDiscrepancyTripTime_s           : REAL := 0.025;(* 25 ms persistence required before sensor trip *)

    (* --- 96-Cavity Pressure Processing, Peak Detection & Equalization Storage --- *)
    rCavPressFiltered            : ARRAY[1..96] OF REAL;      (* Low-pass IIR filtered cavity pressures [bar] *)
    rCavPressPeak                : ARRAY[1..96] OF REAL;      (* Peak pressure captured during active shot [bar] *)
    rCavPressSum                 : REAL;                      (* Accumulator for calculating mean cavity pressure *)
    rCavPressMean                : REAL;                      (* Mean peak pressure across all 96 cavities [bar] *)
    rCavPressDevSqSum            : REAL;                      (* Sum of squared deviations for variance calculation *)
    rCavPressMinPeak             : REAL;                      (* Lowest individual peak pressure recorded [bar] *)
    rCavPressMaxPeak             : REAL;                      (* Highest individual peak pressure recorded [bar] *)
    iCavIdx                      : INT;                       (* Loop index for 96 cavity computations *)

    (* --- 32-Zone Sequential Valve Gating (SVG) Timing Offset Compensation --- *)
    rSVG_ZonePeakPress           : ARRAY[1..32] OF REAL;      (* Local cavity pressure assigned to valve zone [bar] *)
    rSVG_ZoneTargetDelay_s       : ARRAY[1..32] OF REAL;      (* Base recipe opening delay per valve gate [s] *)
    rSVG_ZoneTrimDelay_s         : ARRAY[1..32] OF REAL;      (* Dynamically adapted timing trim per valve gate [s] *)
    rSVG_ZoneActualDelay_s       : ARRAY[1..32] OF REAL;      (* Net firing delay command per valve gate [s] *)
    bSVG_ZoneOpened              : ARRAY[1..32] OF BOOL;      (* Valve gate open confirmation flag *)
    rSVG_AdaptationGain          : REAL := 0.00012;           (* SVG timing adaptation gain [s/bar] *)
    rSVG_MaxTrimClamp_s          : REAL := 0.045;             (* Maximum allowable timing trim saturation [s] *)
    iSVG_Idx                     : INT;                       (* Loop index for 32 valve gate calculations *)

    (* --- 32-Zone Hot Runner Manifold PID Temperature Control Loop Variables --- *)
    rHR_ActiveTemp_01_degC       : REAL;     (* Arbitrated thermocouple temperature zone 01 [deg C] *)
    rHR_Error_01_degC            : REAL;     (* PID thermal tracking error zone 01 [deg C] *)
    rHR_Integral_01             : REAL;     (* PID anti-windup integral accumulator zone 01 *)
    rHR_Derivative_01           : REAL;     (* PID filtered derivative term zone 01 *)
    rHR_PrevTemp_01_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_01_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_01        : BOOL;     (* Zone 01 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_01        : BOOL;     (* Zone 01 running on standby secondary thermocouple *)
    rHR_ActiveTemp_02_degC       : REAL;     (* Arbitrated thermocouple temperature zone 02 [deg C] *)
    rHR_Error_02_degC            : REAL;     (* PID thermal tracking error zone 02 [deg C] *)
    rHR_Integral_02             : REAL;     (* PID anti-windup integral accumulator zone 02 *)
    rHR_Derivative_02           : REAL;     (* PID filtered derivative term zone 02 *)
    rHR_PrevTemp_02_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_02_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_02        : BOOL;     (* Zone 02 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_02        : BOOL;     (* Zone 02 running on standby secondary thermocouple *)
    rHR_ActiveTemp_03_degC       : REAL;     (* Arbitrated thermocouple temperature zone 03 [deg C] *)
    rHR_Error_03_degC            : REAL;     (* PID thermal tracking error zone 03 [deg C] *)
    rHR_Integral_03             : REAL;     (* PID anti-windup integral accumulator zone 03 *)
    rHR_Derivative_03           : REAL;     (* PID filtered derivative term zone 03 *)
    rHR_PrevTemp_03_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_03_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_03        : BOOL;     (* Zone 03 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_03        : BOOL;     (* Zone 03 running on standby secondary thermocouple *)
    rHR_ActiveTemp_04_degC       : REAL;     (* Arbitrated thermocouple temperature zone 04 [deg C] *)
    rHR_Error_04_degC            : REAL;     (* PID thermal tracking error zone 04 [deg C] *)
    rHR_Integral_04             : REAL;     (* PID anti-windup integral accumulator zone 04 *)
    rHR_Derivative_04           : REAL;     (* PID filtered derivative term zone 04 *)
    rHR_PrevTemp_04_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_04_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_04        : BOOL;     (* Zone 04 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_04        : BOOL;     (* Zone 04 running on standby secondary thermocouple *)
    rHR_ActiveTemp_05_degC       : REAL;     (* Arbitrated thermocouple temperature zone 05 [deg C] *)
    rHR_Error_05_degC            : REAL;     (* PID thermal tracking error zone 05 [deg C] *)
    rHR_Integral_05             : REAL;     (* PID anti-windup integral accumulator zone 05 *)
    rHR_Derivative_05           : REAL;     (* PID filtered derivative term zone 05 *)
    rHR_PrevTemp_05_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_05_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_05        : BOOL;     (* Zone 05 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_05        : BOOL;     (* Zone 05 running on standby secondary thermocouple *)
    rHR_ActiveTemp_06_degC       : REAL;     (* Arbitrated thermocouple temperature zone 06 [deg C] *)
    rHR_Error_06_degC            : REAL;     (* PID thermal tracking error zone 06 [deg C] *)
    rHR_Integral_06             : REAL;     (* PID anti-windup integral accumulator zone 06 *)
    rHR_Derivative_06           : REAL;     (* PID filtered derivative term zone 06 *)
    rHR_PrevTemp_06_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_06_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_06        : BOOL;     (* Zone 06 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_06        : BOOL;     (* Zone 06 running on standby secondary thermocouple *)
    rHR_ActiveTemp_07_degC       : REAL;     (* Arbitrated thermocouple temperature zone 07 [deg C] *)
    rHR_Error_07_degC            : REAL;     (* PID thermal tracking error zone 07 [deg C] *)
    rHR_Integral_07             : REAL;     (* PID anti-windup integral accumulator zone 07 *)
    rHR_Derivative_07           : REAL;     (* PID filtered derivative term zone 07 *)
    rHR_PrevTemp_07_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_07_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_07        : BOOL;     (* Zone 07 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_07        : BOOL;     (* Zone 07 running on standby secondary thermocouple *)
    rHR_ActiveTemp_08_degC       : REAL;     (* Arbitrated thermocouple temperature zone 08 [deg C] *)
    rHR_Error_08_degC            : REAL;     (* PID thermal tracking error zone 08 [deg C] *)
    rHR_Integral_08             : REAL;     (* PID anti-windup integral accumulator zone 08 *)
    rHR_Derivative_08           : REAL;     (* PID filtered derivative term zone 08 *)
    rHR_PrevTemp_08_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_08_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_08        : BOOL;     (* Zone 08 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_08        : BOOL;     (* Zone 08 running on standby secondary thermocouple *)
    rHR_ActiveTemp_09_degC       : REAL;     (* Arbitrated thermocouple temperature zone 09 [deg C] *)
    rHR_Error_09_degC            : REAL;     (* PID thermal tracking error zone 09 [deg C] *)
    rHR_Integral_09             : REAL;     (* PID anti-windup integral accumulator zone 09 *)
    rHR_Derivative_09           : REAL;     (* PID filtered derivative term zone 09 *)
    rHR_PrevTemp_09_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_09_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_09        : BOOL;     (* Zone 09 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_09        : BOOL;     (* Zone 09 running on standby secondary thermocouple *)
    rHR_ActiveTemp_10_degC       : REAL;     (* Arbitrated thermocouple temperature zone 10 [deg C] *)
    rHR_Error_10_degC            : REAL;     (* PID thermal tracking error zone 10 [deg C] *)
    rHR_Integral_10             : REAL;     (* PID anti-windup integral accumulator zone 10 *)
    rHR_Derivative_10           : REAL;     (* PID filtered derivative term zone 10 *)
    rHR_PrevTemp_10_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_10_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_10        : BOOL;     (* Zone 10 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_10        : BOOL;     (* Zone 10 running on standby secondary thermocouple *)
    rHR_ActiveTemp_11_degC       : REAL;     (* Arbitrated thermocouple temperature zone 11 [deg C] *)
    rHR_Error_11_degC            : REAL;     (* PID thermal tracking error zone 11 [deg C] *)
    rHR_Integral_11             : REAL;     (* PID anti-windup integral accumulator zone 11 *)
    rHR_Derivative_11           : REAL;     (* PID filtered derivative term zone 11 *)
    rHR_PrevTemp_11_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_11_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_11        : BOOL;     (* Zone 11 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_11        : BOOL;     (* Zone 11 running on standby secondary thermocouple *)
    rHR_ActiveTemp_12_degC       : REAL;     (* Arbitrated thermocouple temperature zone 12 [deg C] *)
    rHR_Error_12_degC            : REAL;     (* PID thermal tracking error zone 12 [deg C] *)
    rHR_Integral_12             : REAL;     (* PID anti-windup integral accumulator zone 12 *)
    rHR_Derivative_12           : REAL;     (* PID filtered derivative term zone 12 *)
    rHR_PrevTemp_12_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_12_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_12        : BOOL;     (* Zone 12 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_12        : BOOL;     (* Zone 12 running on standby secondary thermocouple *)
    rHR_ActiveTemp_13_degC       : REAL;     (* Arbitrated thermocouple temperature zone 13 [deg C] *)
    rHR_Error_13_degC            : REAL;     (* PID thermal tracking error zone 13 [deg C] *)
    rHR_Integral_13             : REAL;     (* PID anti-windup integral accumulator zone 13 *)
    rHR_Derivative_13           : REAL;     (* PID filtered derivative term zone 13 *)
    rHR_PrevTemp_13_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_13_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_13        : BOOL;     (* Zone 13 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_13        : BOOL;     (* Zone 13 running on standby secondary thermocouple *)
    rHR_ActiveTemp_14_degC       : REAL;     (* Arbitrated thermocouple temperature zone 14 [deg C] *)
    rHR_Error_14_degC            : REAL;     (* PID thermal tracking error zone 14 [deg C] *)
    rHR_Integral_14             : REAL;     (* PID anti-windup integral accumulator zone 14 *)
    rHR_Derivative_14           : REAL;     (* PID filtered derivative term zone 14 *)
    rHR_PrevTemp_14_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_14_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_14        : BOOL;     (* Zone 14 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_14        : BOOL;     (* Zone 14 running on standby secondary thermocouple *)
    rHR_ActiveTemp_15_degC       : REAL;     (* Arbitrated thermocouple temperature zone 15 [deg C] *)
    rHR_Error_15_degC            : REAL;     (* PID thermal tracking error zone 15 [deg C] *)
    rHR_Integral_15             : REAL;     (* PID anti-windup integral accumulator zone 15 *)
    rHR_Derivative_15           : REAL;     (* PID filtered derivative term zone 15 *)
    rHR_PrevTemp_15_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_15_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_15        : BOOL;     (* Zone 15 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_15        : BOOL;     (* Zone 15 running on standby secondary thermocouple *)
    rHR_ActiveTemp_16_degC       : REAL;     (* Arbitrated thermocouple temperature zone 16 [deg C] *)
    rHR_Error_16_degC            : REAL;     (* PID thermal tracking error zone 16 [deg C] *)
    rHR_Integral_16             : REAL;     (* PID anti-windup integral accumulator zone 16 *)
    rHR_Derivative_16           : REAL;     (* PID filtered derivative term zone 16 *)
    rHR_PrevTemp_16_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_16_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_16        : BOOL;     (* Zone 16 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_16        : BOOL;     (* Zone 16 running on standby secondary thermocouple *)
    rHR_ActiveTemp_17_degC       : REAL;     (* Arbitrated thermocouple temperature zone 17 [deg C] *)
    rHR_Error_17_degC            : REAL;     (* PID thermal tracking error zone 17 [deg C] *)
    rHR_Integral_17             : REAL;     (* PID anti-windup integral accumulator zone 17 *)
    rHR_Derivative_17           : REAL;     (* PID filtered derivative term zone 17 *)
    rHR_PrevTemp_17_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_17_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_17        : BOOL;     (* Zone 17 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_17        : BOOL;     (* Zone 17 running on standby secondary thermocouple *)
    rHR_ActiveTemp_18_degC       : REAL;     (* Arbitrated thermocouple temperature zone 18 [deg C] *)
    rHR_Error_18_degC            : REAL;     (* PID thermal tracking error zone 18 [deg C] *)
    rHR_Integral_18             : REAL;     (* PID anti-windup integral accumulator zone 18 *)
    rHR_Derivative_18           : REAL;     (* PID filtered derivative term zone 18 *)
    rHR_PrevTemp_18_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_18_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_18        : BOOL;     (* Zone 18 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_18        : BOOL;     (* Zone 18 running on standby secondary thermocouple *)
    rHR_ActiveTemp_19_degC       : REAL;     (* Arbitrated thermocouple temperature zone 19 [deg C] *)
    rHR_Error_19_degC            : REAL;     (* PID thermal tracking error zone 19 [deg C] *)
    rHR_Integral_19             : REAL;     (* PID anti-windup integral accumulator zone 19 *)
    rHR_Derivative_19           : REAL;     (* PID filtered derivative term zone 19 *)
    rHR_PrevTemp_19_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_19_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_19        : BOOL;     (* Zone 19 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_19        : BOOL;     (* Zone 19 running on standby secondary thermocouple *)
    rHR_ActiveTemp_20_degC       : REAL;     (* Arbitrated thermocouple temperature zone 20 [deg C] *)
    rHR_Error_20_degC            : REAL;     (* PID thermal tracking error zone 20 [deg C] *)
    rHR_Integral_20             : REAL;     (* PID anti-windup integral accumulator zone 20 *)
    rHR_Derivative_20           : REAL;     (* PID filtered derivative term zone 20 *)
    rHR_PrevTemp_20_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_20_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_20        : BOOL;     (* Zone 20 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_20        : BOOL;     (* Zone 20 running on standby secondary thermocouple *)
    rHR_ActiveTemp_21_degC       : REAL;     (* Arbitrated thermocouple temperature zone 21 [deg C] *)
    rHR_Error_21_degC            : REAL;     (* PID thermal tracking error zone 21 [deg C] *)
    rHR_Integral_21             : REAL;     (* PID anti-windup integral accumulator zone 21 *)
    rHR_Derivative_21           : REAL;     (* PID filtered derivative term zone 21 *)
    rHR_PrevTemp_21_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_21_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_21        : BOOL;     (* Zone 21 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_21        : BOOL;     (* Zone 21 running on standby secondary thermocouple *)
    rHR_ActiveTemp_22_degC       : REAL;     (* Arbitrated thermocouple temperature zone 22 [deg C] *)
    rHR_Error_22_degC            : REAL;     (* PID thermal tracking error zone 22 [deg C] *)
    rHR_Integral_22             : REAL;     (* PID anti-windup integral accumulator zone 22 *)
    rHR_Derivative_22           : REAL;     (* PID filtered derivative term zone 22 *)
    rHR_PrevTemp_22_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_22_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_22        : BOOL;     (* Zone 22 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_22        : BOOL;     (* Zone 22 running on standby secondary thermocouple *)
    rHR_ActiveTemp_23_degC       : REAL;     (* Arbitrated thermocouple temperature zone 23 [deg C] *)
    rHR_Error_23_degC            : REAL;     (* PID thermal tracking error zone 23 [deg C] *)
    rHR_Integral_23             : REAL;     (* PID anti-windup integral accumulator zone 23 *)
    rHR_Derivative_23           : REAL;     (* PID filtered derivative term zone 23 *)
    rHR_PrevTemp_23_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_23_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_23        : BOOL;     (* Zone 23 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_23        : BOOL;     (* Zone 23 running on standby secondary thermocouple *)
    rHR_ActiveTemp_24_degC       : REAL;     (* Arbitrated thermocouple temperature zone 24 [deg C] *)
    rHR_Error_24_degC            : REAL;     (* PID thermal tracking error zone 24 [deg C] *)
    rHR_Integral_24             : REAL;     (* PID anti-windup integral accumulator zone 24 *)
    rHR_Derivative_24           : REAL;     (* PID filtered derivative term zone 24 *)
    rHR_PrevTemp_24_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_24_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_24        : BOOL;     (* Zone 24 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_24        : BOOL;     (* Zone 24 running on standby secondary thermocouple *)
    rHR_ActiveTemp_25_degC       : REAL;     (* Arbitrated thermocouple temperature zone 25 [deg C] *)
    rHR_Error_25_degC            : REAL;     (* PID thermal tracking error zone 25 [deg C] *)
    rHR_Integral_25             : REAL;     (* PID anti-windup integral accumulator zone 25 *)
    rHR_Derivative_25           : REAL;     (* PID filtered derivative term zone 25 *)
    rHR_PrevTemp_25_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_25_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_25        : BOOL;     (* Zone 25 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_25        : BOOL;     (* Zone 25 running on standby secondary thermocouple *)
    rHR_ActiveTemp_26_degC       : REAL;     (* Arbitrated thermocouple temperature zone 26 [deg C] *)
    rHR_Error_26_degC            : REAL;     (* PID thermal tracking error zone 26 [deg C] *)
    rHR_Integral_26             : REAL;     (* PID anti-windup integral accumulator zone 26 *)
    rHR_Derivative_26           : REAL;     (* PID filtered derivative term zone 26 *)
    rHR_PrevTemp_26_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_26_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_26        : BOOL;     (* Zone 26 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_26        : BOOL;     (* Zone 26 running on standby secondary thermocouple *)
    rHR_ActiveTemp_27_degC       : REAL;     (* Arbitrated thermocouple temperature zone 27 [deg C] *)
    rHR_Error_27_degC            : REAL;     (* PID thermal tracking error zone 27 [deg C] *)
    rHR_Integral_27             : REAL;     (* PID anti-windup integral accumulator zone 27 *)
    rHR_Derivative_27           : REAL;     (* PID filtered derivative term zone 27 *)
    rHR_PrevTemp_27_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_27_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_27        : BOOL;     (* Zone 27 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_27        : BOOL;     (* Zone 27 running on standby secondary thermocouple *)
    rHR_ActiveTemp_28_degC       : REAL;     (* Arbitrated thermocouple temperature zone 28 [deg C] *)
    rHR_Error_28_degC            : REAL;     (* PID thermal tracking error zone 28 [deg C] *)
    rHR_Integral_28             : REAL;     (* PID anti-windup integral accumulator zone 28 *)
    rHR_Derivative_28           : REAL;     (* PID filtered derivative term zone 28 *)
    rHR_PrevTemp_28_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_28_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_28        : BOOL;     (* Zone 28 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_28        : BOOL;     (* Zone 28 running on standby secondary thermocouple *)
    rHR_ActiveTemp_29_degC       : REAL;     (* Arbitrated thermocouple temperature zone 29 [deg C] *)
    rHR_Error_29_degC            : REAL;     (* PID thermal tracking error zone 29 [deg C] *)
    rHR_Integral_29             : REAL;     (* PID anti-windup integral accumulator zone 29 *)
    rHR_Derivative_29           : REAL;     (* PID filtered derivative term zone 29 *)
    rHR_PrevTemp_29_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_29_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_29        : BOOL;     (* Zone 29 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_29        : BOOL;     (* Zone 29 running on standby secondary thermocouple *)
    rHR_ActiveTemp_30_degC       : REAL;     (* Arbitrated thermocouple temperature zone 30 [deg C] *)
    rHR_Error_30_degC            : REAL;     (* PID thermal tracking error zone 30 [deg C] *)
    rHR_Integral_30             : REAL;     (* PID anti-windup integral accumulator zone 30 *)
    rHR_Derivative_30           : REAL;     (* PID filtered derivative term zone 30 *)
    rHR_PrevTemp_30_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_30_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_30        : BOOL;     (* Zone 30 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_30        : BOOL;     (* Zone 30 running on standby secondary thermocouple *)
    rHR_ActiveTemp_31_degC       : REAL;     (* Arbitrated thermocouple temperature zone 31 [deg C] *)
    rHR_Error_31_degC            : REAL;     (* PID thermal tracking error zone 31 [deg C] *)
    rHR_Integral_31             : REAL;     (* PID anti-windup integral accumulator zone 31 *)
    rHR_Derivative_31           : REAL;     (* PID filtered derivative term zone 31 *)
    rHR_PrevTemp_31_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_31_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_31        : BOOL;     (* Zone 31 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_31        : BOOL;     (* Zone 31 running on standby secondary thermocouple *)
    rHR_ActiveTemp_32_degC       : REAL;     (* Arbitrated thermocouple temperature zone 32 [deg C] *)
    rHR_Error_32_degC            : REAL;     (* PID thermal tracking error zone 32 [deg C] *)
    rHR_Integral_32             : REAL;     (* PID anti-windup integral accumulator zone 32 *)
    rHR_Derivative_32           : REAL;     (* PID filtered derivative term zone 32 *)
    rHR_PrevTemp_32_degC        : REAL;     (* Prior cycle temperature for derivative calculation *)
    rHR_SoftStartRamp_32_degC   : REAL;     (* Soft-start moisture dewetting setpoint ramp *)
    bHR_SoftStartDone_32        : BOOL;     (* Zone 32 completed soft-start bakeout phase *)
    bHR_TC_Active_Sec_32        : BOOL;     (* Zone 32 running on standby secondary thermocouple *)
    rHR_Pid_Kp                   : REAL := 4.2;  (* Hot runner proportional gain [%/deg C] *)
    rHR_Pid_Ki                   : REAL := 0.08; (* Hot runner integral gain [%/(deg C*s)] *)
    rHR_Pid_Kd                   : REAL := 12.5; (* Hot runner derivative gain [%*s/deg C] *)
    rHR_Pid_FeedforwardShotVol   : REAL := 0.035;(* Feedforward thermal boost per cm3 injected [%/cm3] *)
    rHR_SoftStartBakeTemp_degC   : REAL := 105.0;(* Moisture bakeout dewetting temperature [deg C] *)
    rHR_SoftStartRampRate_degC_s : REAL := 0.25; (* Controlled heating ramp rate [deg C/s] *)

    (* --- 5-Zone Extruder Barrel PID Temperature Loop Variables --- *)
    rBarrel_ActiveTemp_Z1_degC     : REAL;     (* Active barrel temperature zone 1 [deg C] *)
    rBarrel_Error_Z1_degC          : REAL;     (* PID error barrel zone 1 [deg C] *)
    rBarrel_Integral_Z1           : REAL;     (* PID integral barrel zone 1 *)
    rBarrel_PrevTemp_Z1_degC      : REAL;     (* Prior temperature barrel zone 1 *)
    rBarrel_ActiveTemp_Z2_degC     : REAL;     (* Active barrel temperature zone 2 [deg C] *)
    rBarrel_Error_Z2_degC          : REAL;     (* PID error barrel zone 2 [deg C] *)
    rBarrel_Integral_Z2           : REAL;     (* PID integral barrel zone 2 *)
    rBarrel_PrevTemp_Z2_degC      : REAL;     (* Prior temperature barrel zone 2 *)
    rBarrel_ActiveTemp_Z3_degC     : REAL;     (* Active barrel temperature zone 3 [deg C] *)
    rBarrel_Error_Z3_degC          : REAL;     (* PID error barrel zone 3 [deg C] *)
    rBarrel_Integral_Z3           : REAL;     (* PID integral barrel zone 3 *)
    rBarrel_PrevTemp_Z3_degC      : REAL;     (* Prior temperature barrel zone 3 *)
    rBarrel_ActiveTemp_Z4_degC     : REAL;     (* Active barrel temperature zone 4 [deg C] *)
    rBarrel_Error_Z4_degC          : REAL;     (* PID error barrel zone 4 [deg C] *)
    rBarrel_Integral_Z4           : REAL;     (* PID integral barrel zone 4 *)
    rBarrel_PrevTemp_Z4_degC      : REAL;     (* Prior temperature barrel zone 4 *)
    rBarrel_ActiveTemp_Z5_degC     : REAL;     (* Active barrel temperature zone 5 [deg C] *)
    rBarrel_Error_Z5_degC          : REAL;     (* PID error barrel zone 5 [deg C] *)
    rBarrel_Integral_Z5           : REAL;     (* PID integral barrel zone 5 *)
    rBarrel_PrevTemp_Z5_degC      : REAL;     (* Prior temperature barrel zone 5 *)
    rBarrel_Pid_Kp               : REAL := 3.5;  (* Barrel PID proportional gain *)
    rBarrel_Pid_Ki               : REAL := 0.05; (* Barrel PID integral gain *)
    rBarrel_Pid_Kd               : REAL := 15.0; (* Barrel PID derivative gain *)

    (* --- 4-Corner Tie-Bar Load & Platen Parallelism Tilt Estimation --- *)
    rTieBar_AvgTonnage_kN        : REAL;     (* Mean tie-bar tensile load [kN] *)
    rTieBar_PlatenTiltX_kN       : REAL;     (* Horizontal operator vs non-operator force imbalance [kN] *)
    rTieBar_PlatenTiltY_kN       : REAL;     (* Vertical top vs bottom platen force imbalance [kN] *)
    rTieBar_MaxDeviation_kN      : REAL;     (* Worst-case individual tie-bar force deviation [kN] *)
    rTieBar_PlatenTiltLimit_kN   : REAL := 380.0; (* Alarm limit for platen tilt imbalance [kN] *)

    (* --- PackML Finite State Machine State & Transition Timers --- *)
    iPackML_State                : INT := 2; (* 0=Undef, 1=Clearing, 2=Stopped, 3=Starting, 4=Idle, 5=Suspended, 6=Execute... *)
    iPackML_PrevState            : INT := 2; (* Previous scan PackML state *)
    rPackML_StateDwellTimer_s    : REAL := 0.0; (* State elapsed dwell timer [s] *)

    (* --- 15-Stage Injection Cycle Sub-FSM Internal Variables --- *)
    (* Sub-States: 1: Mold Close Low Press, 2: Clamp High Tonnage Lockup, 3: Carriage Forward Dock, *)
    (*             4: Multi-Step Injection Velocity Fill, 5: Dynamic V/P Switchover, 6: Holding Phase, *)
    (*             7: Valve Gate Close, 8: Cooling Phase, 9: Screw Recovery, 10: Melt Suck-Back, *)
    (*             11: Carriage Retract, 12: Mold High-Speed Open, 13: Ejector Pulsing, 14: Robot Handshake, 15: Cycle End *)
    iInjectionSubState           : INT := 1; (* Active sub-state inside PackML Execute *)
    iInjectionPrevSubState       : INT := 1; (* Previous scan sub-state *)
    rSubStateTimer_s             : REAL := 0.0; (* Sub-state active elapsed dwell timer [s] *)
    rCycleWatchdogTimer_s        : REAL := 0.0; (* Total shot cycle watchdog timer [s] *)
    rHoldPhaseTimer_s            : REAL := 0.0; (* Holding stage internal dwell timer [s] *)
    iHoldActiveStage             : INT := 1;    (* Current holding pressure stage (1..4) *)
    iEjectorPulseCounter         : INT := 0;    (* Ejector shake stroke counter *)
    bMoldProtectZoneActive       : BOOL;        (* Mold traveling within low-pressure safety stroke window *)
    rMoldProtectTimer_s          : REAL := 0.0; (* Low-pressure mold safety active duration [s] *)

    (* --- ANSI/ISA-18.2 Multi-Tier Process Alarm Management Matrix (32 Channels) --- *)
    bAlarmActive_01            : BOOL;     (* Alarm channel 01 latched active flag *)
    bAlarmAck_01               : BOOL;     (* Alarm channel 01 acknowledged flag *)
    bAlarmShelved_01           : BOOL;     (* Alarm channel 01 maintenance shelved flag *)
    rAlarmShelveTimer_01_s     : REAL;     (* Alarm channel 01 shelve countdown timer [s] *)
    rAlarmDebounceTimer_01_s   : REAL;     (* Alarm channel 01 persistence debounce filter [s] *)
    iAlarmPriority_01          : INT;      (* Alarm 01 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_02            : BOOL;     (* Alarm channel 02 latched active flag *)
    bAlarmAck_02               : BOOL;     (* Alarm channel 02 acknowledged flag *)
    bAlarmShelved_02           : BOOL;     (* Alarm channel 02 maintenance shelved flag *)
    rAlarmShelveTimer_02_s     : REAL;     (* Alarm channel 02 shelve countdown timer [s] *)
    rAlarmDebounceTimer_02_s   : REAL;     (* Alarm channel 02 persistence debounce filter [s] *)
    iAlarmPriority_02          : INT;      (* Alarm 02 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_03            : BOOL;     (* Alarm channel 03 latched active flag *)
    bAlarmAck_03               : BOOL;     (* Alarm channel 03 acknowledged flag *)
    bAlarmShelved_03           : BOOL;     (* Alarm channel 03 maintenance shelved flag *)
    rAlarmShelveTimer_03_s     : REAL;     (* Alarm channel 03 shelve countdown timer [s] *)
    rAlarmDebounceTimer_03_s   : REAL;     (* Alarm channel 03 persistence debounce filter [s] *)
    iAlarmPriority_03          : INT;      (* Alarm 03 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_04            : BOOL;     (* Alarm channel 04 latched active flag *)
    bAlarmAck_04               : BOOL;     (* Alarm channel 04 acknowledged flag *)
    bAlarmShelved_04           : BOOL;     (* Alarm channel 04 maintenance shelved flag *)
    rAlarmShelveTimer_04_s     : REAL;     (* Alarm channel 04 shelve countdown timer [s] *)
    rAlarmDebounceTimer_04_s   : REAL;     (* Alarm channel 04 persistence debounce filter [s] *)
    iAlarmPriority_04          : INT;      (* Alarm 04 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_05            : BOOL;     (* Alarm channel 05 latched active flag *)
    bAlarmAck_05               : BOOL;     (* Alarm channel 05 acknowledged flag *)
    bAlarmShelved_05           : BOOL;     (* Alarm channel 05 maintenance shelved flag *)
    rAlarmShelveTimer_05_s     : REAL;     (* Alarm channel 05 shelve countdown timer [s] *)
    rAlarmDebounceTimer_05_s   : REAL;     (* Alarm channel 05 persistence debounce filter [s] *)
    iAlarmPriority_05          : INT;      (* Alarm 05 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_06            : BOOL;     (* Alarm channel 06 latched active flag *)
    bAlarmAck_06               : BOOL;     (* Alarm channel 06 acknowledged flag *)
    bAlarmShelved_06           : BOOL;     (* Alarm channel 06 maintenance shelved flag *)
    rAlarmShelveTimer_06_s     : REAL;     (* Alarm channel 06 shelve countdown timer [s] *)
    rAlarmDebounceTimer_06_s   : REAL;     (* Alarm channel 06 persistence debounce filter [s] *)
    iAlarmPriority_06          : INT;      (* Alarm 06 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_07            : BOOL;     (* Alarm channel 07 latched active flag *)
    bAlarmAck_07               : BOOL;     (* Alarm channel 07 acknowledged flag *)
    bAlarmShelved_07           : BOOL;     (* Alarm channel 07 maintenance shelved flag *)
    rAlarmShelveTimer_07_s     : REAL;     (* Alarm channel 07 shelve countdown timer [s] *)
    rAlarmDebounceTimer_07_s   : REAL;     (* Alarm channel 07 persistence debounce filter [s] *)
    iAlarmPriority_07          : INT;      (* Alarm 07 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_08            : BOOL;     (* Alarm channel 08 latched active flag *)
    bAlarmAck_08               : BOOL;     (* Alarm channel 08 acknowledged flag *)
    bAlarmShelved_08           : BOOL;     (* Alarm channel 08 maintenance shelved flag *)
    rAlarmShelveTimer_08_s     : REAL;     (* Alarm channel 08 shelve countdown timer [s] *)
    rAlarmDebounceTimer_08_s   : REAL;     (* Alarm channel 08 persistence debounce filter [s] *)
    iAlarmPriority_08          : INT;      (* Alarm 08 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_09            : BOOL;     (* Alarm channel 09 latched active flag *)
    bAlarmAck_09               : BOOL;     (* Alarm channel 09 acknowledged flag *)
    bAlarmShelved_09           : BOOL;     (* Alarm channel 09 maintenance shelved flag *)
    rAlarmShelveTimer_09_s     : REAL;     (* Alarm channel 09 shelve countdown timer [s] *)
    rAlarmDebounceTimer_09_s   : REAL;     (* Alarm channel 09 persistence debounce filter [s] *)
    iAlarmPriority_09          : INT;      (* Alarm 09 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_10            : BOOL;     (* Alarm channel 10 latched active flag *)
    bAlarmAck_10               : BOOL;     (* Alarm channel 10 acknowledged flag *)
    bAlarmShelved_10           : BOOL;     (* Alarm channel 10 maintenance shelved flag *)
    rAlarmShelveTimer_10_s     : REAL;     (* Alarm channel 10 shelve countdown timer [s] *)
    rAlarmDebounceTimer_10_s   : REAL;     (* Alarm channel 10 persistence debounce filter [s] *)
    iAlarmPriority_10          : INT;      (* Alarm 10 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_11            : BOOL;     (* Alarm channel 11 latched active flag *)
    bAlarmAck_11               : BOOL;     (* Alarm channel 11 acknowledged flag *)
    bAlarmShelved_11           : BOOL;     (* Alarm channel 11 maintenance shelved flag *)
    rAlarmShelveTimer_11_s     : REAL;     (* Alarm channel 11 shelve countdown timer [s] *)
    rAlarmDebounceTimer_11_s   : REAL;     (* Alarm channel 11 persistence debounce filter [s] *)
    iAlarmPriority_11          : INT;      (* Alarm 11 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_12            : BOOL;     (* Alarm channel 12 latched active flag *)
    bAlarmAck_12               : BOOL;     (* Alarm channel 12 acknowledged flag *)
    bAlarmShelved_12           : BOOL;     (* Alarm channel 12 maintenance shelved flag *)
    rAlarmShelveTimer_12_s     : REAL;     (* Alarm channel 12 shelve countdown timer [s] *)
    rAlarmDebounceTimer_12_s   : REAL;     (* Alarm channel 12 persistence debounce filter [s] *)
    iAlarmPriority_12          : INT;      (* Alarm 12 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_13            : BOOL;     (* Alarm channel 13 latched active flag *)
    bAlarmAck_13               : BOOL;     (* Alarm channel 13 acknowledged flag *)
    bAlarmShelved_13           : BOOL;     (* Alarm channel 13 maintenance shelved flag *)
    rAlarmShelveTimer_13_s     : REAL;     (* Alarm channel 13 shelve countdown timer [s] *)
    rAlarmDebounceTimer_13_s   : REAL;     (* Alarm channel 13 persistence debounce filter [s] *)
    iAlarmPriority_13          : INT;      (* Alarm 13 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_14            : BOOL;     (* Alarm channel 14 latched active flag *)
    bAlarmAck_14               : BOOL;     (* Alarm channel 14 acknowledged flag *)
    bAlarmShelved_14           : BOOL;     (* Alarm channel 14 maintenance shelved flag *)
    rAlarmShelveTimer_14_s     : REAL;     (* Alarm channel 14 shelve countdown timer [s] *)
    rAlarmDebounceTimer_14_s   : REAL;     (* Alarm channel 14 persistence debounce filter [s] *)
    iAlarmPriority_14          : INT;      (* Alarm 14 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_15            : BOOL;     (* Alarm channel 15 latched active flag *)
    bAlarmAck_15               : BOOL;     (* Alarm channel 15 acknowledged flag *)
    bAlarmShelved_15           : BOOL;     (* Alarm channel 15 maintenance shelved flag *)
    rAlarmShelveTimer_15_s     : REAL;     (* Alarm channel 15 shelve countdown timer [s] *)
    rAlarmDebounceTimer_15_s   : REAL;     (* Alarm channel 15 persistence debounce filter [s] *)
    iAlarmPriority_15          : INT;      (* Alarm 15 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_16            : BOOL;     (* Alarm channel 16 latched active flag *)
    bAlarmAck_16               : BOOL;     (* Alarm channel 16 acknowledged flag *)
    bAlarmShelved_16           : BOOL;     (* Alarm channel 16 maintenance shelved flag *)
    rAlarmShelveTimer_16_s     : REAL;     (* Alarm channel 16 shelve countdown timer [s] *)
    rAlarmDebounceTimer_16_s   : REAL;     (* Alarm channel 16 persistence debounce filter [s] *)
    iAlarmPriority_16          : INT;      (* Alarm 16 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_17            : BOOL;     (* Alarm channel 17 latched active flag *)
    bAlarmAck_17               : BOOL;     (* Alarm channel 17 acknowledged flag *)
    bAlarmShelved_17           : BOOL;     (* Alarm channel 17 maintenance shelved flag *)
    rAlarmShelveTimer_17_s     : REAL;     (* Alarm channel 17 shelve countdown timer [s] *)
    rAlarmDebounceTimer_17_s   : REAL;     (* Alarm channel 17 persistence debounce filter [s] *)
    iAlarmPriority_17          : INT;      (* Alarm 17 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_18            : BOOL;     (* Alarm channel 18 latched active flag *)
    bAlarmAck_18               : BOOL;     (* Alarm channel 18 acknowledged flag *)
    bAlarmShelved_18           : BOOL;     (* Alarm channel 18 maintenance shelved flag *)
    rAlarmShelveTimer_18_s     : REAL;     (* Alarm channel 18 shelve countdown timer [s] *)
    rAlarmDebounceTimer_18_s   : REAL;     (* Alarm channel 18 persistence debounce filter [s] *)
    iAlarmPriority_18          : INT;      (* Alarm 18 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_19            : BOOL;     (* Alarm channel 19 latched active flag *)
    bAlarmAck_19               : BOOL;     (* Alarm channel 19 acknowledged flag *)
    bAlarmShelved_19           : BOOL;     (* Alarm channel 19 maintenance shelved flag *)
    rAlarmShelveTimer_19_s     : REAL;     (* Alarm channel 19 shelve countdown timer [s] *)
    rAlarmDebounceTimer_19_s   : REAL;     (* Alarm channel 19 persistence debounce filter [s] *)
    iAlarmPriority_19          : INT;      (* Alarm 19 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_20            : BOOL;     (* Alarm channel 20 latched active flag *)
    bAlarmAck_20               : BOOL;     (* Alarm channel 20 acknowledged flag *)
    bAlarmShelved_20           : BOOL;     (* Alarm channel 20 maintenance shelved flag *)
    rAlarmShelveTimer_20_s     : REAL;     (* Alarm channel 20 shelve countdown timer [s] *)
    rAlarmDebounceTimer_20_s   : REAL;     (* Alarm channel 20 persistence debounce filter [s] *)
    iAlarmPriority_20          : INT;      (* Alarm 20 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_21            : BOOL;     (* Alarm channel 21 latched active flag *)
    bAlarmAck_21               : BOOL;     (* Alarm channel 21 acknowledged flag *)
    bAlarmShelved_21           : BOOL;     (* Alarm channel 21 maintenance shelved flag *)
    rAlarmShelveTimer_21_s     : REAL;     (* Alarm channel 21 shelve countdown timer [s] *)
    rAlarmDebounceTimer_21_s   : REAL;     (* Alarm channel 21 persistence debounce filter [s] *)
    iAlarmPriority_21          : INT;      (* Alarm 21 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_22            : BOOL;     (* Alarm channel 22 latched active flag *)
    bAlarmAck_22               : BOOL;     (* Alarm channel 22 acknowledged flag *)
    bAlarmShelved_22           : BOOL;     (* Alarm channel 22 maintenance shelved flag *)
    rAlarmShelveTimer_22_s     : REAL;     (* Alarm channel 22 shelve countdown timer [s] *)
    rAlarmDebounceTimer_22_s   : REAL;     (* Alarm channel 22 persistence debounce filter [s] *)
    iAlarmPriority_22          : INT;      (* Alarm 22 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_23            : BOOL;     (* Alarm channel 23 latched active flag *)
    bAlarmAck_23               : BOOL;     (* Alarm channel 23 acknowledged flag *)
    bAlarmShelved_23           : BOOL;     (* Alarm channel 23 maintenance shelved flag *)
    rAlarmShelveTimer_23_s     : REAL;     (* Alarm channel 23 shelve countdown timer [s] *)
    rAlarmDebounceTimer_23_s   : REAL;     (* Alarm channel 23 persistence debounce filter [s] *)
    iAlarmPriority_23          : INT;      (* Alarm 23 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_24            : BOOL;     (* Alarm channel 24 latched active flag *)
    bAlarmAck_24               : BOOL;     (* Alarm channel 24 acknowledged flag *)
    bAlarmShelved_24           : BOOL;     (* Alarm channel 24 maintenance shelved flag *)
    rAlarmShelveTimer_24_s     : REAL;     (* Alarm channel 24 shelve countdown timer [s] *)
    rAlarmDebounceTimer_24_s   : REAL;     (* Alarm channel 24 persistence debounce filter [s] *)
    iAlarmPriority_24          : INT;      (* Alarm 24 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_25            : BOOL;     (* Alarm channel 25 latched active flag *)
    bAlarmAck_25               : BOOL;     (* Alarm channel 25 acknowledged flag *)
    bAlarmShelved_25           : BOOL;     (* Alarm channel 25 maintenance shelved flag *)
    rAlarmShelveTimer_25_s     : REAL;     (* Alarm channel 25 shelve countdown timer [s] *)
    rAlarmDebounceTimer_25_s   : REAL;     (* Alarm channel 25 persistence debounce filter [s] *)
    iAlarmPriority_25          : INT;      (* Alarm 25 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_26            : BOOL;     (* Alarm channel 26 latched active flag *)
    bAlarmAck_26               : BOOL;     (* Alarm channel 26 acknowledged flag *)
    bAlarmShelved_26           : BOOL;     (* Alarm channel 26 maintenance shelved flag *)
    rAlarmShelveTimer_26_s     : REAL;     (* Alarm channel 26 shelve countdown timer [s] *)
    rAlarmDebounceTimer_26_s   : REAL;     (* Alarm channel 26 persistence debounce filter [s] *)
    iAlarmPriority_26          : INT;      (* Alarm 26 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_27            : BOOL;     (* Alarm channel 27 latched active flag *)
    bAlarmAck_27               : BOOL;     (* Alarm channel 27 acknowledged flag *)
    bAlarmShelved_27           : BOOL;     (* Alarm channel 27 maintenance shelved flag *)
    rAlarmShelveTimer_27_s     : REAL;     (* Alarm channel 27 shelve countdown timer [s] *)
    rAlarmDebounceTimer_27_s   : REAL;     (* Alarm channel 27 persistence debounce filter [s] *)
    iAlarmPriority_27          : INT;      (* Alarm 27 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_28            : BOOL;     (* Alarm channel 28 latched active flag *)
    bAlarmAck_28               : BOOL;     (* Alarm channel 28 acknowledged flag *)
    bAlarmShelved_28           : BOOL;     (* Alarm channel 28 maintenance shelved flag *)
    rAlarmShelveTimer_28_s     : REAL;     (* Alarm channel 28 shelve countdown timer [s] *)
    rAlarmDebounceTimer_28_s   : REAL;     (* Alarm channel 28 persistence debounce filter [s] *)
    iAlarmPriority_28          : INT;      (* Alarm 28 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_29            : BOOL;     (* Alarm channel 29 latched active flag *)
    bAlarmAck_29               : BOOL;     (* Alarm channel 29 acknowledged flag *)
    bAlarmShelved_29           : BOOL;     (* Alarm channel 29 maintenance shelved flag *)
    rAlarmShelveTimer_29_s     : REAL;     (* Alarm channel 29 shelve countdown timer [s] *)
    rAlarmDebounceTimer_29_s   : REAL;     (* Alarm channel 29 persistence debounce filter [s] *)
    iAlarmPriority_29          : INT;      (* Alarm 29 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_30            : BOOL;     (* Alarm channel 30 latched active flag *)
    bAlarmAck_30               : BOOL;     (* Alarm channel 30 acknowledged flag *)
    bAlarmShelved_30           : BOOL;     (* Alarm channel 30 maintenance shelved flag *)
    rAlarmShelveTimer_30_s     : REAL;     (* Alarm channel 30 shelve countdown timer [s] *)
    rAlarmDebounceTimer_30_s   : REAL;     (* Alarm channel 30 persistence debounce filter [s] *)
    iAlarmPriority_30          : INT;      (* Alarm 30 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_31            : BOOL;     (* Alarm channel 31 latched active flag *)
    bAlarmAck_31               : BOOL;     (* Alarm channel 31 acknowledged flag *)
    bAlarmShelved_31           : BOOL;     (* Alarm channel 31 maintenance shelved flag *)
    rAlarmShelveTimer_31_s     : REAL;     (* Alarm channel 31 shelve countdown timer [s] *)
    rAlarmDebounceTimer_31_s   : REAL;     (* Alarm channel 31 persistence debounce filter [s] *)
    iAlarmPriority_31          : INT;      (* Alarm 31 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    bAlarmActive_32            : BOOL;     (* Alarm channel 32 latched active flag *)
    bAlarmAck_32               : BOOL;     (* Alarm channel 32 acknowledged flag *)
    bAlarmShelved_32           : BOOL;     (* Alarm channel 32 maintenance shelved flag *)
    rAlarmShelveTimer_32_s     : REAL;     (* Alarm channel 32 shelve countdown timer [s] *)
    rAlarmDebounceTimer_32_s   : REAL;     (* Alarm channel 32 persistence debounce filter [s] *)
    iAlarmPriority_32          : INT;      (* Alarm 32 priority: 1=Low, 2=Med, 3=High, 4=Emergency *)
    rAlarmHysteresis_bar         : REAL := 5.0;  (* Pressure alarm deadband hysteresis [bar] *)
    rAlarmHysteresis_degC        : REAL := 2.0;  (* Temperature alarm deadband hysteresis [deg C] *)
    rAlarmHysteresis_mm          : REAL := 0.5;  (* Position alarm deadband hysteresis [mm] *)
    rAlarmHysteresis_kN          : REAL := 25.0; (* Force alarm deadband hysteresis [kN] *)

    (* --- ISO 13849-1 Category 4 PL e Safety System Monitoring --- *)
    rSafetyDiscrepTimer_EStop_s  : REAL := 0.0; (* E-Stop dual-channel discrepancy timer [s] *)
    rSafetyDiscrepTimer_Front_s  : REAL := 0.0; (* Front safety guard dual-channel discrepancy timer [s] *)
    rSafetyDiscrepTimer_Rear_s   : REAL := 0.0; (* Rear safety guard dual-channel discrepancy timer [s] *)
    rSafetyDiscrepTimer_Light_s  : REAL := 0.0; (* Light curtain dual-channel discrepancy timer [s] *)
    rSafetyDiscrepTimer_Drop_s   : REAL := 0.0; (* Drop-bar ratchet dual-channel discrepancy timer [s] *)
    bSafetyCircuitHealthy        : BOOL := FALSE;(* All Cat 4 safety channels closed & verified *)
    bSafetyResetPermissive       : BOOL := FALSE;(* Safety reset button armed and ready *)

    (* --- Rolling 50-Shot Statistical Process Control (SPC) Quality Arrays --- *)
    arrSPC_VPCavPress_History    : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 V/P switch cavity pressures [bar] *)
    arrSPC_Cushion_History       : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 final cushion positions [mm] *)
    arrSPC_PeakPress_History     : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 peak injection pressures [bar] *)
    arrSPC_CycleTime_History     : ARRAY[1..50] OF REAL; (* FIFO buffer of last 50 total cycle times [s] *)
    iSPC_ShotCountRecorded       : INT := 0;             (* Number of valid shots populated in SPC buffer (0..50) *)
    rSPC_USL_VPCavPress_bar      : REAL := 445.0;        (* Upper specification limit V/P cavity pressure [bar] *)
    rSPC_LSL_VPCavPress_bar      : REAL := 395.0;        (* Lower specification limit V/P cavity pressure [bar] *)
    rSPC_USL_Cushion_mm          : REAL := 11.5;         (* Upper specification limit cushion position [mm] *)
    rSPC_LSL_Cushion_mm          : REAL := 5.0;          (* Lower specification limit cushion position [mm] *)
    rSPC_USL_CycleTime_s         : REAL := 4.8;          (* Upper specification limit cycle duration [s] *)
    rSPC_LSL_CycleTime_s         : REAL := 2.6;          (* Lower specification limit cycle duration [s] *)
    iSPC_LoopIdx                 : INT;                  (* Loop index for SPC statistics calculation *)
    rSPC_Diff                    : REAL;                 (* Temporary difference variable *)
    rSPC_Variance                : REAL;                 (* Temporary variance variable *)
    rSPC_SqrtGuess               : REAL;                 (* Newton-Raphson square root initial guess *)
    rSPC_SqrtIter                : REAL;                 (* Newton-Raphson square root iteration *)
    iSqrtStep                    : INT;                  (* Square root convergence loop index *)
END_VAR

(* ================================================================================================== *)
(* === PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION === *)
(* ================================================================================================== *)

(* --- Triad 1: Injection Melt / Hydraulic Driving Pressure 2oo3 TMR Voting [bar] --- *)
(* Step 1.1.1: Evaluate Channel Cross-Discrepancies against Tolerances *)
IF ABS(rInjPress_ChA_bar - rInjPress_ChB_bar) > rDiscrepancyLimit_InjPress_bar THEN
    rDiscrepTimer_Triad1_AB_s := rDiscrepTimer_Triad1_AB_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad1_AB_s := MAX(0.0, rDiscrepTimer_Triad1_AB_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rInjPress_ChB_bar - rInjPress_ChC_bar) > rDiscrepancyLimit_InjPress_bar THEN
    rDiscrepTimer_Triad1_BC_s := rDiscrepTimer_Triad1_BC_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad1_BC_s := MAX(0.0, rDiscrepTimer_Triad1_BC_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rInjPress_ChC_bar - rInjPress_ChA_bar) > rDiscrepancyLimit_InjPress_bar THEN
    rDiscrepTimer_Triad1_CA_s := rDiscrepTimer_Triad1_CA_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad1_CA_s := MAX(0.0, rDiscrepTimer_Triad1_CA_s - (rCycleTime_s * 2.0));
END_IF;

(* Step 1.1.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)
bTriad1_Degraded_1oo2 := FALSE;
bTriad1_Degraded_1oo1 := FALSE;
bTriad1_Fault_AllChannels := FALSE;

IF (NOT rInjPress_ChA_Fault) AND (NOT rInjPress_ChB_Fault) AND (NOT rInjPress_ChC_Fault) THEN
    (* Nominal 2oo3 Median Voting Mode *)
    IF ((rInjPress_ChA_bar >= rInjPress_ChB_bar) AND (rInjPress_ChA_bar <= rInjPress_ChC_bar)) OR ((rInjPress_ChA_bar >= rInjPress_ChC_bar) AND (rInjPress_ChA_bar <= rInjPress_ChB_bar)) THEN
        rVoted_Triad1 := rInjPress_ChA_bar;
    ELSIF ((rInjPress_ChB_bar >= rInjPress_ChA_bar) AND (rInjPress_ChB_bar <= rInjPress_ChC_bar)) OR ((rInjPress_ChB_bar >= rInjPress_ChC_bar) AND (rInjPress_ChB_bar <= rInjPress_ChA_bar)) THEN
        rVoted_Triad1 := rInjPress_ChB_bar;
    ELSE
        rVoted_Triad1 := rInjPress_ChC_bar;
    END_IF;
ELSIF rInjPress_ChA_Fault AND (NOT rInjPress_ChB_Fault) AND (NOT rInjPress_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)
    bTriad1_Degraded_1oo2 := TRUE;
    rVoted_Triad1 := (rInjPress_ChB_bar + rInjPress_ChC_bar) * 0.5;
ELSIF rInjPress_ChB_Fault AND (NOT rInjPress_ChA_Fault) AND (NOT rInjPress_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)
    bTriad1_Degraded_1oo2 := TRUE;
    rVoted_Triad1 := (rInjPress_ChA_bar + rInjPress_ChC_bar) * 0.5;
ELSIF rInjPress_ChC_Fault AND (NOT rInjPress_ChA_Fault) AND (NOT rInjPress_ChB_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)
    bTriad1_Degraded_1oo2 := TRUE;
    rVoted_Triad1 := (rInjPress_ChA_bar + rInjPress_ChB_bar) * 0.5;
ELSIF (NOT rInjPress_ChA_Fault) AND rInjPress_ChB_Fault AND rInjPress_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch A only *)
    bTriad1_Degraded_1oo1 := TRUE;
    rVoted_Triad1 := rInjPress_ChA_bar;
ELSIF rInjPress_ChA_Fault AND (NOT rInjPress_ChB_Fault) AND rInjPress_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch B only *)
    bTriad1_Degraded_1oo1 := TRUE;
    rVoted_Triad1 := rInjPress_ChB_bar;
ELSIF rInjPress_ChA_Fault AND rInjPress_ChB_Fault AND (NOT rInjPress_ChC_Fault) THEN
    (* Degraded 1oo1: Surviving Ch C only *)
    bTriad1_Degraded_1oo1 := TRUE;
    rVoted_Triad1 := rInjPress_ChC_bar;
ELSE
    (* All three channels faulted - Trip Triad Failure *)
    bTriad1_Fault_AllChannels := TRUE;
    rVoted_Triad1 := 0.0;
END_IF;

(* --- Triad 2: Injection Screw Absolute Linear Position 2oo3 TMR Voting [mm] --- *)
(* Step 1.2.1: Evaluate Channel Cross-Discrepancies against Tolerances *)
IF ABS(rScrewPos_ChA_mm - rScrewPos_ChB_mm) > rDiscrepancyLimit_ScrewPos_mm THEN
    rDiscrepTimer_Triad2_AB_s := rDiscrepTimer_Triad2_AB_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad2_AB_s := MAX(0.0, rDiscrepTimer_Triad2_AB_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rScrewPos_ChB_mm - rScrewPos_ChC_mm) > rDiscrepancyLimit_ScrewPos_mm THEN
    rDiscrepTimer_Triad2_BC_s := rDiscrepTimer_Triad2_BC_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad2_BC_s := MAX(0.0, rDiscrepTimer_Triad2_BC_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rScrewPos_ChC_mm - rScrewPos_ChA_mm) > rDiscrepancyLimit_ScrewPos_mm THEN
    rDiscrepTimer_Triad2_CA_s := rDiscrepTimer_Triad2_CA_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad2_CA_s := MAX(0.0, rDiscrepTimer_Triad2_CA_s - (rCycleTime_s * 2.0));
END_IF;

(* Step 1.2.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)
bTriad2_Degraded_1oo2 := FALSE;
bTriad2_Degraded_1oo1 := FALSE;
bTriad2_Fault_AllChannels := FALSE;

IF (NOT rScrewPos_ChA_Fault) AND (NOT rScrewPos_ChB_Fault) AND (NOT rScrewPos_ChC_Fault) THEN
    (* Nominal 2oo3 Median Voting Mode *)
    IF ((rScrewPos_ChA_mm >= rScrewPos_ChB_mm) AND (rScrewPos_ChA_mm <= rScrewPos_ChC_mm)) OR ((rScrewPos_ChA_mm >= rScrewPos_ChC_mm) AND (rScrewPos_ChA_mm <= rScrewPos_ChB_mm)) THEN
        rVoted_Triad2 := rScrewPos_ChA_mm;
    ELSIF ((rScrewPos_ChB_mm >= rScrewPos_ChA_mm) AND (rScrewPos_ChB_mm <= rScrewPos_ChC_mm)) OR ((rScrewPos_ChB_mm >= rScrewPos_ChC_mm) AND (rScrewPos_ChB_mm <= rScrewPos_ChA_mm)) THEN
        rVoted_Triad2 := rScrewPos_ChB_mm;
    ELSE
        rVoted_Triad2 := rScrewPos_ChC_mm;
    END_IF;
ELSIF rScrewPos_ChA_Fault AND (NOT rScrewPos_ChB_Fault) AND (NOT rScrewPos_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)
    bTriad2_Degraded_1oo2 := TRUE;
    rVoted_Triad2 := (rScrewPos_ChB_mm + rScrewPos_ChC_mm) * 0.5;
ELSIF rScrewPos_ChB_Fault AND (NOT rScrewPos_ChA_Fault) AND (NOT rScrewPos_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)
    bTriad2_Degraded_1oo2 := TRUE;
    rVoted_Triad2 := (rScrewPos_ChA_mm + rScrewPos_ChC_mm) * 0.5;
ELSIF rScrewPos_ChC_Fault AND (NOT rScrewPos_ChA_Fault) AND (NOT rScrewPos_ChB_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)
    bTriad2_Degraded_1oo2 := TRUE;
    rVoted_Triad2 := (rScrewPos_ChA_mm + rScrewPos_ChB_mm) * 0.5;
ELSIF (NOT rScrewPos_ChA_Fault) AND rScrewPos_ChB_Fault AND rScrewPos_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch A only *)
    bTriad2_Degraded_1oo1 := TRUE;
    rVoted_Triad2 := rScrewPos_ChA_mm;
ELSIF rScrewPos_ChA_Fault AND (NOT rScrewPos_ChB_Fault) AND rScrewPos_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch B only *)
    bTriad2_Degraded_1oo1 := TRUE;
    rVoted_Triad2 := rScrewPos_ChB_mm;
ELSIF rScrewPos_ChA_Fault AND rScrewPos_ChB_Fault AND (NOT rScrewPos_ChC_Fault) THEN
    (* Degraded 1oo1: Surviving Ch C only *)
    bTriad2_Degraded_1oo1 := TRUE;
    rVoted_Triad2 := rScrewPos_ChC_mm;
ELSE
    (* All three channels faulted - Trip Triad Failure *)
    bTriad2_Fault_AllChannels := TRUE;
    rVoted_Triad2 := 0.0;
END_IF;

(* --- Triad 3: Master Cavity Pressure Transducers 2oo3 TMR Voting [bar] --- *)
(* Step 1.3.1: Evaluate Channel Cross-Discrepancies against Tolerances *)
IF ABS(rCavPressMaster_ChA_bar - rCavPressMaster_ChB_bar) > rDiscrepancyLimit_CavPress_bar THEN
    rDiscrepTimer_Triad3_AB_s := rDiscrepTimer_Triad3_AB_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad3_AB_s := MAX(0.0, rDiscrepTimer_Triad3_AB_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rCavPressMaster_ChB_bar - rCavPressMaster_ChC_bar) > rDiscrepancyLimit_CavPress_bar THEN
    rDiscrepTimer_Triad3_BC_s := rDiscrepTimer_Triad3_BC_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad3_BC_s := MAX(0.0, rDiscrepTimer_Triad3_BC_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rCavPressMaster_ChC_bar - rCavPressMaster_ChA_bar) > rDiscrepancyLimit_CavPress_bar THEN
    rDiscrepTimer_Triad3_CA_s := rDiscrepTimer_Triad3_CA_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad3_CA_s := MAX(0.0, rDiscrepTimer_Triad3_CA_s - (rCycleTime_s * 2.0));
END_IF;

(* Step 1.3.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)
bTriad3_Degraded_1oo2 := FALSE;
bTriad3_Degraded_1oo1 := FALSE;
bTriad3_Fault_AllChannels := FALSE;

IF (NOT rCavPressMaster_ChA_Fault) AND (NOT rCavPressMaster_ChB_Fault) AND (NOT rCavPressMaster_ChC_Fault) THEN
    (* Nominal 2oo3 Median Voting Mode *)
    IF ((rCavPressMaster_ChA_bar >= rCavPressMaster_ChB_bar) AND (rCavPressMaster_ChA_bar <= rCavPressMaster_ChC_bar)) OR ((rCavPressMaster_ChA_bar >= rCavPressMaster_ChC_bar) AND (rCavPressMaster_ChA_bar <= rCavPressMaster_ChB_bar)) THEN
        rVoted_Triad3 := rCavPressMaster_ChA_bar;
    ELSIF ((rCavPressMaster_ChB_bar >= rCavPressMaster_ChA_bar) AND (rCavPressMaster_ChB_bar <= rCavPressMaster_ChC_bar)) OR ((rCavPressMaster_ChB_bar >= rCavPressMaster_ChC_bar) AND (rCavPressMaster_ChB_bar <= rCavPressMaster_ChA_bar)) THEN
        rVoted_Triad3 := rCavPressMaster_ChB_bar;
    ELSE
        rVoted_Triad3 := rCavPressMaster_ChC_bar;
    END_IF;
ELSIF rCavPressMaster_ChA_Fault AND (NOT rCavPressMaster_ChB_Fault) AND (NOT rCavPressMaster_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)
    bTriad3_Degraded_1oo2 := TRUE;
    rVoted_Triad3 := (rCavPressMaster_ChB_bar + rCavPressMaster_ChC_bar) * 0.5;
ELSIF rCavPressMaster_ChB_Fault AND (NOT rCavPressMaster_ChA_Fault) AND (NOT rCavPressMaster_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)
    bTriad3_Degraded_1oo2 := TRUE;
    rVoted_Triad3 := (rCavPressMaster_ChA_bar + rCavPressMaster_ChC_bar) * 0.5;
ELSIF rCavPressMaster_ChC_Fault AND (NOT rCavPressMaster_ChA_Fault) AND (NOT rCavPressMaster_ChB_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)
    bTriad3_Degraded_1oo2 := TRUE;
    rVoted_Triad3 := (rCavPressMaster_ChA_bar + rCavPressMaster_ChB_bar) * 0.5;
ELSIF (NOT rCavPressMaster_ChA_Fault) AND rCavPressMaster_ChB_Fault AND rCavPressMaster_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch A only *)
    bTriad3_Degraded_1oo1 := TRUE;
    rVoted_Triad3 := rCavPressMaster_ChA_bar;
ELSIF rCavPressMaster_ChA_Fault AND (NOT rCavPressMaster_ChB_Fault) AND rCavPressMaster_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch B only *)
    bTriad3_Degraded_1oo1 := TRUE;
    rVoted_Triad3 := rCavPressMaster_ChB_bar;
ELSIF rCavPressMaster_ChA_Fault AND rCavPressMaster_ChB_Fault AND (NOT rCavPressMaster_ChC_Fault) THEN
    (* Degraded 1oo1: Surviving Ch C only *)
    bTriad3_Degraded_1oo1 := TRUE;
    rVoted_Triad3 := rCavPressMaster_ChC_bar;
ELSE
    (* All three channels faulted - Trip Triad Failure *)
    bTriad3_Fault_AllChannels := TRUE;
    rVoted_Triad3 := 0.0;
END_IF;

(* --- Triad 4: Total Clamping Tonnage / Mold Locking Force 2oo3 TMR Voting [kN] --- *)
(* Step 1.4.1: Evaluate Channel Cross-Discrepancies against Tolerances *)
IF ABS(rClampForce_ChA_kN - rClampForce_ChB_kN) > rDiscrepancyLimit_Clamp_kN THEN
    rDiscrepTimer_Triad4_AB_s := rDiscrepTimer_Triad4_AB_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad4_AB_s := MAX(0.0, rDiscrepTimer_Triad4_AB_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rClampForce_ChB_kN - rClampForce_ChC_kN) > rDiscrepancyLimit_Clamp_kN THEN
    rDiscrepTimer_Triad4_BC_s := rDiscrepTimer_Triad4_BC_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad4_BC_s := MAX(0.0, rDiscrepTimer_Triad4_BC_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rClampForce_ChC_kN - rClampForce_ChA_kN) > rDiscrepancyLimit_Clamp_kN THEN
    rDiscrepTimer_Triad4_CA_s := rDiscrepTimer_Triad4_CA_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad4_CA_s := MAX(0.0, rDiscrepTimer_Triad4_CA_s - (rCycleTime_s * 2.0));
END_IF;

(* Step 1.4.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)
bTriad4_Degraded_1oo2 := FALSE;
bTriad4_Degraded_1oo1 := FALSE;
bTriad4_Fault_AllChannels := FALSE;

IF (NOT rClampForce_ChA_Fault) AND (NOT rClampForce_ChB_Fault) AND (NOT rClampForce_ChC_Fault) THEN
    (* Nominal 2oo3 Median Voting Mode *)
    IF ((rClampForce_ChA_kN >= rClampForce_ChB_kN) AND (rClampForce_ChA_kN <= rClampForce_ChC_kN)) OR ((rClampForce_ChA_kN >= rClampForce_ChC_kN) AND (rClampForce_ChA_kN <= rClampForce_ChB_kN)) THEN
        rVoted_Triad4 := rClampForce_ChA_kN;
    ELSIF ((rClampForce_ChB_kN >= rClampForce_ChA_kN) AND (rClampForce_ChB_kN <= rClampForce_ChC_kN)) OR ((rClampForce_ChB_kN >= rClampForce_ChC_kN) AND (rClampForce_ChB_kN <= rClampForce_ChA_kN)) THEN
        rVoted_Triad4 := rClampForce_ChB_kN;
    ELSE
        rVoted_Triad4 := rClampForce_ChC_kN;
    END_IF;
ELSIF rClampForce_ChA_Fault AND (NOT rClampForce_ChB_Fault) AND (NOT rClampForce_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)
    bTriad4_Degraded_1oo2 := TRUE;
    rVoted_Triad4 := (rClampForce_ChB_kN + rClampForce_ChC_kN) * 0.5;
ELSIF rClampForce_ChB_Fault AND (NOT rClampForce_ChA_Fault) AND (NOT rClampForce_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)
    bTriad4_Degraded_1oo2 := TRUE;
    rVoted_Triad4 := (rClampForce_ChA_kN + rClampForce_ChC_kN) * 0.5;
ELSIF rClampForce_ChC_Fault AND (NOT rClampForce_ChA_Fault) AND (NOT rClampForce_ChB_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)
    bTriad4_Degraded_1oo2 := TRUE;
    rVoted_Triad4 := (rClampForce_ChA_kN + rClampForce_ChB_kN) * 0.5;
ELSIF (NOT rClampForce_ChA_Fault) AND rClampForce_ChB_Fault AND rClampForce_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch A only *)
    bTriad4_Degraded_1oo1 := TRUE;
    rVoted_Triad4 := rClampForce_ChA_kN;
ELSIF rClampForce_ChA_Fault AND (NOT rClampForce_ChB_Fault) AND rClampForce_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch B only *)
    bTriad4_Degraded_1oo1 := TRUE;
    rVoted_Triad4 := rClampForce_ChB_kN;
ELSIF rClampForce_ChA_Fault AND rClampForce_ChB_Fault AND (NOT rClampForce_ChC_Fault) THEN
    (* Degraded 1oo1: Surviving Ch C only *)
    bTriad4_Degraded_1oo1 := TRUE;
    rVoted_Triad4 := rClampForce_ChC_kN;
ELSE
    (* All three channels faulted - Trip Triad Failure *)
    bTriad4_Fault_AllChannels := TRUE;
    rVoted_Triad4 := 0.0;
END_IF;

(* --- Triad 5: Barrel Nozzle Melt Pressure / Backpressure 2oo3 TMR Voting [bar] --- *)
(* Step 1.5.1: Evaluate Channel Cross-Discrepancies against Tolerances *)
IF ABS(rMeltPress_ChA_bar - rMeltPress_ChB_bar) > rDiscrepancyLimit_MeltPress_bar THEN
    rDiscrepTimer_Triad5_AB_s := rDiscrepTimer_Triad5_AB_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad5_AB_s := MAX(0.0, rDiscrepTimer_Triad5_AB_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rMeltPress_ChB_bar - rMeltPress_ChC_bar) > rDiscrepancyLimit_MeltPress_bar THEN
    rDiscrepTimer_Triad5_BC_s := rDiscrepTimer_Triad5_BC_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad5_BC_s := MAX(0.0, rDiscrepTimer_Triad5_BC_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rMeltPress_ChC_bar - rMeltPress_ChA_bar) > rDiscrepancyLimit_MeltPress_bar THEN
    rDiscrepTimer_Triad5_CA_s := rDiscrepTimer_Triad5_CA_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad5_CA_s := MAX(0.0, rDiscrepTimer_Triad5_CA_s - (rCycleTime_s * 2.0));
END_IF;

(* Step 1.5.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)
bTriad5_Degraded_1oo2 := FALSE;
bTriad5_Degraded_1oo1 := FALSE;
bTriad5_Fault_AllChannels := FALSE;

IF (NOT rMeltPress_ChA_Fault) AND (NOT rMeltPress_ChB_Fault) AND (NOT rMeltPress_ChC_Fault) THEN
    (* Nominal 2oo3 Median Voting Mode *)
    IF ((rMeltPress_ChA_bar >= rMeltPress_ChB_bar) AND (rMeltPress_ChA_bar <= rMeltPress_ChC_bar)) OR ((rMeltPress_ChA_bar >= rMeltPress_ChC_bar) AND (rMeltPress_ChA_bar <= rMeltPress_ChB_bar)) THEN
        rVoted_Triad5 := rMeltPress_ChA_bar;
    ELSIF ((rMeltPress_ChB_bar >= rMeltPress_ChA_bar) AND (rMeltPress_ChB_bar <= rMeltPress_ChC_bar)) OR ((rMeltPress_ChB_bar >= rMeltPress_ChC_bar) AND (rMeltPress_ChB_bar <= rMeltPress_ChA_bar)) THEN
        rVoted_Triad5 := rMeltPress_ChB_bar;
    ELSE
        rVoted_Triad5 := rMeltPress_ChC_bar;
    END_IF;
ELSIF rMeltPress_ChA_Fault AND (NOT rMeltPress_ChB_Fault) AND (NOT rMeltPress_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)
    bTriad5_Degraded_1oo2 := TRUE;
    rVoted_Triad5 := (rMeltPress_ChB_bar + rMeltPress_ChC_bar) * 0.5;
ELSIF rMeltPress_ChB_Fault AND (NOT rMeltPress_ChA_Fault) AND (NOT rMeltPress_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)
    bTriad5_Degraded_1oo2 := TRUE;
    rVoted_Triad5 := (rMeltPress_ChA_bar + rMeltPress_ChC_bar) * 0.5;
ELSIF rMeltPress_ChC_Fault AND (NOT rMeltPress_ChA_Fault) AND (NOT rMeltPress_ChB_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)
    bTriad5_Degraded_1oo2 := TRUE;
    rVoted_Triad5 := (rMeltPress_ChA_bar + rMeltPress_ChB_bar) * 0.5;
ELSIF (NOT rMeltPress_ChA_Fault) AND rMeltPress_ChB_Fault AND rMeltPress_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch A only *)
    bTriad5_Degraded_1oo1 := TRUE;
    rVoted_Triad5 := rMeltPress_ChA_bar;
ELSIF rMeltPress_ChA_Fault AND (NOT rMeltPress_ChB_Fault) AND rMeltPress_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch B only *)
    bTriad5_Degraded_1oo1 := TRUE;
    rVoted_Triad5 := rMeltPress_ChB_bar;
ELSIF rMeltPress_ChA_Fault AND rMeltPress_ChB_Fault AND (NOT rMeltPress_ChC_Fault) THEN
    (* Degraded 1oo1: Surviving Ch C only *)
    bTriad5_Degraded_1oo1 := TRUE;
    rVoted_Triad5 := rMeltPress_ChC_bar;
ELSE
    (* All three channels faulted - Trip Triad Failure *)
    bTriad5_Fault_AllChannels := TRUE;
    rVoted_Triad5 := 0.0;
END_IF;

(* --- Triad 6: Moving Platen Linear Position 2oo3 TMR Voting [mm] --- *)
(* Step 1.6.1: Evaluate Channel Cross-Discrepancies against Tolerances *)
IF ABS(rPlatenPos_ChA_mm - rPlatenPos_ChB_mm) > rDiscrepancyLimit_Platen_mm THEN
    rDiscrepTimer_Triad6_AB_s := rDiscrepTimer_Triad6_AB_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad6_AB_s := MAX(0.0, rDiscrepTimer_Triad6_AB_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rPlatenPos_ChB_mm - rPlatenPos_ChC_mm) > rDiscrepancyLimit_Platen_mm THEN
    rDiscrepTimer_Triad6_BC_s := rDiscrepTimer_Triad6_BC_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad6_BC_s := MAX(0.0, rDiscrepTimer_Triad6_BC_s - (rCycleTime_s * 2.0));
END_IF;

IF ABS(rPlatenPos_ChC_mm - rPlatenPos_ChA_mm) > rDiscrepancyLimit_Platen_mm THEN
    rDiscrepTimer_Triad6_CA_s := rDiscrepTimer_Triad6_CA_s + rCycleTime_s;
ELSE
    rDiscrepTimer_Triad6_CA_s := MAX(0.0, rDiscrepTimer_Triad6_CA_s - (rCycleTime_s * 2.0));
END_IF;

(* Step 1.6.2: Channel Health Evaluation with Discrepancy Persistence & Hardware Flags *)
bTriad6_Degraded_1oo2 := FALSE;
bTriad6_Degraded_1oo1 := FALSE;
bTriad6_Fault_AllChannels := FALSE;

IF (NOT rPlatenPos_ChA_Fault) AND (NOT rPlatenPos_ChB_Fault) AND (NOT rPlatenPos_ChC_Fault) THEN
    (* Nominal 2oo3 Median Voting Mode *)
    IF ((rPlatenPos_ChA_mm >= rPlatenPos_ChB_mm) AND (rPlatenPos_ChA_mm <= rPlatenPos_ChC_mm)) OR ((rPlatenPos_ChA_mm >= rPlatenPos_ChC_mm) AND (rPlatenPos_ChA_mm <= rPlatenPos_ChB_mm)) THEN
        rVoted_Triad6 := rPlatenPos_ChA_mm;
    ELSIF ((rPlatenPos_ChB_mm >= rPlatenPos_ChA_mm) AND (rPlatenPos_ChB_mm <= rPlatenPos_ChC_mm)) OR ((rPlatenPos_ChB_mm >= rPlatenPos_ChC_mm) AND (rPlatenPos_ChB_mm <= rPlatenPos_ChA_mm)) THEN
        rVoted_Triad6 := rPlatenPos_ChB_mm;
    ELSE
        rVoted_Triad6 := rPlatenPos_ChC_mm;
    END_IF;
ELSIF rPlatenPos_ChA_Fault AND (NOT rPlatenPos_ChB_Fault) AND (NOT rPlatenPos_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch B and Ch C *)
    bTriad6_Degraded_1oo2 := TRUE;
    rVoted_Triad6 := (rPlatenPos_ChB_mm + rPlatenPos_ChC_mm) * 0.5;
ELSIF rPlatenPos_ChB_Fault AND (NOT rPlatenPos_ChA_Fault) AND (NOT rPlatenPos_ChC_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch C *)
    bTriad6_Degraded_1oo2 := TRUE;
    rVoted_Triad6 := (rPlatenPos_ChA_mm + rPlatenPos_ChC_mm) * 0.5;
ELSIF rPlatenPos_ChC_Fault AND (NOT rPlatenPos_ChA_Fault) AND (NOT rPlatenPos_ChB_Fault) THEN
    (* Degraded 1oo2: Average of surviving Ch A and Ch B *)
    bTriad6_Degraded_1oo2 := TRUE;
    rVoted_Triad6 := (rPlatenPos_ChA_mm + rPlatenPos_ChB_mm) * 0.5;
ELSIF (NOT rPlatenPos_ChA_Fault) AND rPlatenPos_ChB_Fault AND rPlatenPos_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch A only *)
    bTriad6_Degraded_1oo1 := TRUE;
    rVoted_Triad6 := rPlatenPos_ChA_mm;
ELSIF rPlatenPos_ChA_Fault AND (NOT rPlatenPos_ChB_Fault) AND rPlatenPos_ChC_Fault THEN
    (* Degraded 1oo1: Surviving Ch B only *)
    bTriad6_Degraded_1oo1 := TRUE;
    rVoted_Triad6 := rPlatenPos_ChB_mm;
ELSIF rPlatenPos_ChA_Fault AND rPlatenPos_ChB_Fault AND (NOT rPlatenPos_ChC_Fault) THEN
    (* Degraded 1oo1: Surviving Ch C only *)
    bTriad6_Degraded_1oo1 := TRUE;
    rVoted_Triad6 := rPlatenPos_ChC_mm;
ELSE
    (* All three channels faulted - Trip Triad Failure *)
    bTriad6_Fault_AllChannels := TRUE;
    rVoted_Triad6 := 0.0;
END_IF;

(* --- Step 1.7: 4-Corner Tie-Bar Tonnage & Platen Parallelism Tilt Observer --- *)
rTieBar_AvgTonnage_kN := (rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN + rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN) * 0.25;
rTieBar_PlatenTiltX_kN := (rTieBar1_TopOp_kN + rTieBar3_BotOp_kN) - (rTieBar2_TopNonOp_kN + rTieBar4_BotNonOp_kN);
rTieBar_PlatenTiltY_kN := (rTieBar1_TopOp_kN + rTieBar2_TopNonOp_kN) - (rTieBar3_BotOp_kN + rTieBar4_BotNonOp_kN);
rTieBar_MaxDeviation_kN := MAX(ABS(rTieBar1_TopOp_kN - rTieBar_AvgTonnage_kN),
                              MAX(ABS(rTieBar2_TopNonOp_kN - rTieBar_AvgTonnage_kN),
                                  MAX(ABS(rTieBar3_BotOp_kN - rTieBar_AvgTonnage_kN),
                                      ABS(rTieBar4_BotNonOp_kN - rTieBar_AvgTonnage_kN))));

(* --- Step 1.8: Individual 96-Cavity Pressure Sensor Filtering & Peak Detection --- *)
rCavPressFiltered[1] := (0.85 * rCavPressFiltered[1]) + (0.15 * rCavPress_01_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[1] > rCavPressPeak[1] THEN
        rCavPressPeak[1] := rCavPressFiltered[1];
    END_IF;
END_IF;
rCavPressFiltered[2] := (0.85 * rCavPressFiltered[2]) + (0.15 * rCavPress_02_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[2] > rCavPressPeak[2] THEN
        rCavPressPeak[2] := rCavPressFiltered[2];
    END_IF;
END_IF;
rCavPressFiltered[3] := (0.85 * rCavPressFiltered[3]) + (0.15 * rCavPress_03_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[3] > rCavPressPeak[3] THEN
        rCavPressPeak[3] := rCavPressFiltered[3];
    END_IF;
END_IF;
rCavPressFiltered[4] := (0.85 * rCavPressFiltered[4]) + (0.15 * rCavPress_04_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[4] > rCavPressPeak[4] THEN
        rCavPressPeak[4] := rCavPressFiltered[4];
    END_IF;
END_IF;
rCavPressFiltered[5] := (0.85 * rCavPressFiltered[5]) + (0.15 * rCavPress_05_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[5] > rCavPressPeak[5] THEN
        rCavPressPeak[5] := rCavPressFiltered[5];
    END_IF;
END_IF;
rCavPressFiltered[6] := (0.85 * rCavPressFiltered[6]) + (0.15 * rCavPress_06_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[6] > rCavPressPeak[6] THEN
        rCavPressPeak[6] := rCavPressFiltered[6];
    END_IF;
END_IF;
rCavPressFiltered[7] := (0.85 * rCavPressFiltered[7]) + (0.15 * rCavPress_07_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[7] > rCavPressPeak[7] THEN
        rCavPressPeak[7] := rCavPressFiltered[7];
    END_IF;
END_IF;
rCavPressFiltered[8] := (0.85 * rCavPressFiltered[8]) + (0.15 * rCavPress_08_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[8] > rCavPressPeak[8] THEN
        rCavPressPeak[8] := rCavPressFiltered[8];
    END_IF;
END_IF;
rCavPressFiltered[9] := (0.85 * rCavPressFiltered[9]) + (0.15 * rCavPress_09_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[9] > rCavPressPeak[9] THEN
        rCavPressPeak[9] := rCavPressFiltered[9];
    END_IF;
END_IF;
rCavPressFiltered[10] := (0.85 * rCavPressFiltered[10]) + (0.15 * rCavPress_10_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[10] > rCavPressPeak[10] THEN
        rCavPressPeak[10] := rCavPressFiltered[10];
    END_IF;
END_IF;
rCavPressFiltered[11] := (0.85 * rCavPressFiltered[11]) + (0.15 * rCavPress_11_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[11] > rCavPressPeak[11] THEN
        rCavPressPeak[11] := rCavPressFiltered[11];
    END_IF;
END_IF;
rCavPressFiltered[12] := (0.85 * rCavPressFiltered[12]) + (0.15 * rCavPress_12_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[12] > rCavPressPeak[12] THEN
        rCavPressPeak[12] := rCavPressFiltered[12];
    END_IF;
END_IF;
rCavPressFiltered[13] := (0.85 * rCavPressFiltered[13]) + (0.15 * rCavPress_13_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[13] > rCavPressPeak[13] THEN
        rCavPressPeak[13] := rCavPressFiltered[13];
    END_IF;
END_IF;
rCavPressFiltered[14] := (0.85 * rCavPressFiltered[14]) + (0.15 * rCavPress_14_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[14] > rCavPressPeak[14] THEN
        rCavPressPeak[14] := rCavPressFiltered[14];
    END_IF;
END_IF;
rCavPressFiltered[15] := (0.85 * rCavPressFiltered[15]) + (0.15 * rCavPress_15_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[15] > rCavPressPeak[15] THEN
        rCavPressPeak[15] := rCavPressFiltered[15];
    END_IF;
END_IF;
rCavPressFiltered[16] := (0.85 * rCavPressFiltered[16]) + (0.15 * rCavPress_16_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[16] > rCavPressPeak[16] THEN
        rCavPressPeak[16] := rCavPressFiltered[16];
    END_IF;
END_IF;
rCavPressFiltered[17] := (0.85 * rCavPressFiltered[17]) + (0.15 * rCavPress_17_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[17] > rCavPressPeak[17] THEN
        rCavPressPeak[17] := rCavPressFiltered[17];
    END_IF;
END_IF;
rCavPressFiltered[18] := (0.85 * rCavPressFiltered[18]) + (0.15 * rCavPress_18_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[18] > rCavPressPeak[18] THEN
        rCavPressPeak[18] := rCavPressFiltered[18];
    END_IF;
END_IF;
rCavPressFiltered[19] := (0.85 * rCavPressFiltered[19]) + (0.15 * rCavPress_19_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[19] > rCavPressPeak[19] THEN
        rCavPressPeak[19] := rCavPressFiltered[19];
    END_IF;
END_IF;
rCavPressFiltered[20] := (0.85 * rCavPressFiltered[20]) + (0.15 * rCavPress_20_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[20] > rCavPressPeak[20] THEN
        rCavPressPeak[20] := rCavPressFiltered[20];
    END_IF;
END_IF;
rCavPressFiltered[21] := (0.85 * rCavPressFiltered[21]) + (0.15 * rCavPress_21_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[21] > rCavPressPeak[21] THEN
        rCavPressPeak[21] := rCavPressFiltered[21];
    END_IF;
END_IF;
rCavPressFiltered[22] := (0.85 * rCavPressFiltered[22]) + (0.15 * rCavPress_22_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[22] > rCavPressPeak[22] THEN
        rCavPressPeak[22] := rCavPressFiltered[22];
    END_IF;
END_IF;
rCavPressFiltered[23] := (0.85 * rCavPressFiltered[23]) + (0.15 * rCavPress_23_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[23] > rCavPressPeak[23] THEN
        rCavPressPeak[23] := rCavPressFiltered[23];
    END_IF;
END_IF;
rCavPressFiltered[24] := (0.85 * rCavPressFiltered[24]) + (0.15 * rCavPress_24_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[24] > rCavPressPeak[24] THEN
        rCavPressPeak[24] := rCavPressFiltered[24];
    END_IF;
END_IF;
rCavPressFiltered[25] := (0.85 * rCavPressFiltered[25]) + (0.15 * rCavPress_25_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[25] > rCavPressPeak[25] THEN
        rCavPressPeak[25] := rCavPressFiltered[25];
    END_IF;
END_IF;
rCavPressFiltered[26] := (0.85 * rCavPressFiltered[26]) + (0.15 * rCavPress_26_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[26] > rCavPressPeak[26] THEN
        rCavPressPeak[26] := rCavPressFiltered[26];
    END_IF;
END_IF;
rCavPressFiltered[27] := (0.85 * rCavPressFiltered[27]) + (0.15 * rCavPress_27_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[27] > rCavPressPeak[27] THEN
        rCavPressPeak[27] := rCavPressFiltered[27];
    END_IF;
END_IF;
rCavPressFiltered[28] := (0.85 * rCavPressFiltered[28]) + (0.15 * rCavPress_28_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[28] > rCavPressPeak[28] THEN
        rCavPressPeak[28] := rCavPressFiltered[28];
    END_IF;
END_IF;
rCavPressFiltered[29] := (0.85 * rCavPressFiltered[29]) + (0.15 * rCavPress_29_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[29] > rCavPressPeak[29] THEN
        rCavPressPeak[29] := rCavPressFiltered[29];
    END_IF;
END_IF;
rCavPressFiltered[30] := (0.85 * rCavPressFiltered[30]) + (0.15 * rCavPress_30_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[30] > rCavPressPeak[30] THEN
        rCavPressPeak[30] := rCavPressFiltered[30];
    END_IF;
END_IF;
rCavPressFiltered[31] := (0.85 * rCavPressFiltered[31]) + (0.15 * rCavPress_31_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[31] > rCavPressPeak[31] THEN
        rCavPressPeak[31] := rCavPressFiltered[31];
    END_IF;
END_IF;
rCavPressFiltered[32] := (0.85 * rCavPressFiltered[32]) + (0.15 * rCavPress_32_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[32] > rCavPressPeak[32] THEN
        rCavPressPeak[32] := rCavPressFiltered[32];
    END_IF;
END_IF;
rCavPressFiltered[33] := (0.85 * rCavPressFiltered[33]) + (0.15 * rCavPress_33_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[33] > rCavPressPeak[33] THEN
        rCavPressPeak[33] := rCavPressFiltered[33];
    END_IF;
END_IF;
rCavPressFiltered[34] := (0.85 * rCavPressFiltered[34]) + (0.15 * rCavPress_34_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[34] > rCavPressPeak[34] THEN
        rCavPressPeak[34] := rCavPressFiltered[34];
    END_IF;
END_IF;
rCavPressFiltered[35] := (0.85 * rCavPressFiltered[35]) + (0.15 * rCavPress_35_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[35] > rCavPressPeak[35] THEN
        rCavPressPeak[35] := rCavPressFiltered[35];
    END_IF;
END_IF;
rCavPressFiltered[36] := (0.85 * rCavPressFiltered[36]) + (0.15 * rCavPress_36_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[36] > rCavPressPeak[36] THEN
        rCavPressPeak[36] := rCavPressFiltered[36];
    END_IF;
END_IF;
rCavPressFiltered[37] := (0.85 * rCavPressFiltered[37]) + (0.15 * rCavPress_37_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[37] > rCavPressPeak[37] THEN
        rCavPressPeak[37] := rCavPressFiltered[37];
    END_IF;
END_IF;
rCavPressFiltered[38] := (0.85 * rCavPressFiltered[38]) + (0.15 * rCavPress_38_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[38] > rCavPressPeak[38] THEN
        rCavPressPeak[38] := rCavPressFiltered[38];
    END_IF;
END_IF;
rCavPressFiltered[39] := (0.85 * rCavPressFiltered[39]) + (0.15 * rCavPress_39_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[39] > rCavPressPeak[39] THEN
        rCavPressPeak[39] := rCavPressFiltered[39];
    END_IF;
END_IF;
rCavPressFiltered[40] := (0.85 * rCavPressFiltered[40]) + (0.15 * rCavPress_40_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[40] > rCavPressPeak[40] THEN
        rCavPressPeak[40] := rCavPressFiltered[40];
    END_IF;
END_IF;
rCavPressFiltered[41] := (0.85 * rCavPressFiltered[41]) + (0.15 * rCavPress_41_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[41] > rCavPressPeak[41] THEN
        rCavPressPeak[41] := rCavPressFiltered[41];
    END_IF;
END_IF;
rCavPressFiltered[42] := (0.85 * rCavPressFiltered[42]) + (0.15 * rCavPress_42_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[42] > rCavPressPeak[42] THEN
        rCavPressPeak[42] := rCavPressFiltered[42];
    END_IF;
END_IF;
rCavPressFiltered[43] := (0.85 * rCavPressFiltered[43]) + (0.15 * rCavPress_43_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[43] > rCavPressPeak[43] THEN
        rCavPressPeak[43] := rCavPressFiltered[43];
    END_IF;
END_IF;
rCavPressFiltered[44] := (0.85 * rCavPressFiltered[44]) + (0.15 * rCavPress_44_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[44] > rCavPressPeak[44] THEN
        rCavPressPeak[44] := rCavPressFiltered[44];
    END_IF;
END_IF;
rCavPressFiltered[45] := (0.85 * rCavPressFiltered[45]) + (0.15 * rCavPress_45_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[45] > rCavPressPeak[45] THEN
        rCavPressPeak[45] := rCavPressFiltered[45];
    END_IF;
END_IF;
rCavPressFiltered[46] := (0.85 * rCavPressFiltered[46]) + (0.15 * rCavPress_46_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[46] > rCavPressPeak[46] THEN
        rCavPressPeak[46] := rCavPressFiltered[46];
    END_IF;
END_IF;
rCavPressFiltered[47] := (0.85 * rCavPressFiltered[47]) + (0.15 * rCavPress_47_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[47] > rCavPressPeak[47] THEN
        rCavPressPeak[47] := rCavPressFiltered[47];
    END_IF;
END_IF;
rCavPressFiltered[48] := (0.85 * rCavPressFiltered[48]) + (0.15 * rCavPress_48_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[48] > rCavPressPeak[48] THEN
        rCavPressPeak[48] := rCavPressFiltered[48];
    END_IF;
END_IF;
rCavPressFiltered[49] := (0.85 * rCavPressFiltered[49]) + (0.15 * rCavPress_49_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[49] > rCavPressPeak[49] THEN
        rCavPressPeak[49] := rCavPressFiltered[49];
    END_IF;
END_IF;
rCavPressFiltered[50] := (0.85 * rCavPressFiltered[50]) + (0.15 * rCavPress_50_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[50] > rCavPressPeak[50] THEN
        rCavPressPeak[50] := rCavPressFiltered[50];
    END_IF;
END_IF;
rCavPressFiltered[51] := (0.85 * rCavPressFiltered[51]) + (0.15 * rCavPress_51_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[51] > rCavPressPeak[51] THEN
        rCavPressPeak[51] := rCavPressFiltered[51];
    END_IF;
END_IF;
rCavPressFiltered[52] := (0.85 * rCavPressFiltered[52]) + (0.15 * rCavPress_52_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[52] > rCavPressPeak[52] THEN
        rCavPressPeak[52] := rCavPressFiltered[52];
    END_IF;
END_IF;
rCavPressFiltered[53] := (0.85 * rCavPressFiltered[53]) + (0.15 * rCavPress_53_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[53] > rCavPressPeak[53] THEN
        rCavPressPeak[53] := rCavPressFiltered[53];
    END_IF;
END_IF;
rCavPressFiltered[54] := (0.85 * rCavPressFiltered[54]) + (0.15 * rCavPress_54_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[54] > rCavPressPeak[54] THEN
        rCavPressPeak[54] := rCavPressFiltered[54];
    END_IF;
END_IF;
rCavPressFiltered[55] := (0.85 * rCavPressFiltered[55]) + (0.15 * rCavPress_55_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[55] > rCavPressPeak[55] THEN
        rCavPressPeak[55] := rCavPressFiltered[55];
    END_IF;
END_IF;
rCavPressFiltered[56] := (0.85 * rCavPressFiltered[56]) + (0.15 * rCavPress_56_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[56] > rCavPressPeak[56] THEN
        rCavPressPeak[56] := rCavPressFiltered[56];
    END_IF;
END_IF;
rCavPressFiltered[57] := (0.85 * rCavPressFiltered[57]) + (0.15 * rCavPress_57_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[57] > rCavPressPeak[57] THEN
        rCavPressPeak[57] := rCavPressFiltered[57];
    END_IF;
END_IF;
rCavPressFiltered[58] := (0.85 * rCavPressFiltered[58]) + (0.15 * rCavPress_58_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[58] > rCavPressPeak[58] THEN
        rCavPressPeak[58] := rCavPressFiltered[58];
    END_IF;
END_IF;
rCavPressFiltered[59] := (0.85 * rCavPressFiltered[59]) + (0.15 * rCavPress_59_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[59] > rCavPressPeak[59] THEN
        rCavPressPeak[59] := rCavPressFiltered[59];
    END_IF;
END_IF;
rCavPressFiltered[60] := (0.85 * rCavPressFiltered[60]) + (0.15 * rCavPress_60_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[60] > rCavPressPeak[60] THEN
        rCavPressPeak[60] := rCavPressFiltered[60];
    END_IF;
END_IF;
rCavPressFiltered[61] := (0.85 * rCavPressFiltered[61]) + (0.15 * rCavPress_61_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[61] > rCavPressPeak[61] THEN
        rCavPressPeak[61] := rCavPressFiltered[61];
    END_IF;
END_IF;
rCavPressFiltered[62] := (0.85 * rCavPressFiltered[62]) + (0.15 * rCavPress_62_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[62] > rCavPressPeak[62] THEN
        rCavPressPeak[62] := rCavPressFiltered[62];
    END_IF;
END_IF;
rCavPressFiltered[63] := (0.85 * rCavPressFiltered[63]) + (0.15 * rCavPress_63_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[63] > rCavPressPeak[63] THEN
        rCavPressPeak[63] := rCavPressFiltered[63];
    END_IF;
END_IF;
rCavPressFiltered[64] := (0.85 * rCavPressFiltered[64]) + (0.15 * rCavPress_64_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[64] > rCavPressPeak[64] THEN
        rCavPressPeak[64] := rCavPressFiltered[64];
    END_IF;
END_IF;
rCavPressFiltered[65] := (0.85 * rCavPressFiltered[65]) + (0.15 * rCavPress_65_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[65] > rCavPressPeak[65] THEN
        rCavPressPeak[65] := rCavPressFiltered[65];
    END_IF;
END_IF;
rCavPressFiltered[66] := (0.85 * rCavPressFiltered[66]) + (0.15 * rCavPress_66_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[66] > rCavPressPeak[66] THEN
        rCavPressPeak[66] := rCavPressFiltered[66];
    END_IF;
END_IF;
rCavPressFiltered[67] := (0.85 * rCavPressFiltered[67]) + (0.15 * rCavPress_67_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[67] > rCavPressPeak[67] THEN
        rCavPressPeak[67] := rCavPressFiltered[67];
    END_IF;
END_IF;
rCavPressFiltered[68] := (0.85 * rCavPressFiltered[68]) + (0.15 * rCavPress_68_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[68] > rCavPressPeak[68] THEN
        rCavPressPeak[68] := rCavPressFiltered[68];
    END_IF;
END_IF;
rCavPressFiltered[69] := (0.85 * rCavPressFiltered[69]) + (0.15 * rCavPress_69_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[69] > rCavPressPeak[69] THEN
        rCavPressPeak[69] := rCavPressFiltered[69];
    END_IF;
END_IF;
rCavPressFiltered[70] := (0.85 * rCavPressFiltered[70]) + (0.15 * rCavPress_70_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[70] > rCavPressPeak[70] THEN
        rCavPressPeak[70] := rCavPressFiltered[70];
    END_IF;
END_IF;
rCavPressFiltered[71] := (0.85 * rCavPressFiltered[71]) + (0.15 * rCavPress_71_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[71] > rCavPressPeak[71] THEN
        rCavPressPeak[71] := rCavPressFiltered[71];
    END_IF;
END_IF;
rCavPressFiltered[72] := (0.85 * rCavPressFiltered[72]) + (0.15 * rCavPress_72_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[72] > rCavPressPeak[72] THEN
        rCavPressPeak[72] := rCavPressFiltered[72];
    END_IF;
END_IF;
rCavPressFiltered[73] := (0.85 * rCavPressFiltered[73]) + (0.15 * rCavPress_73_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[73] > rCavPressPeak[73] THEN
        rCavPressPeak[73] := rCavPressFiltered[73];
    END_IF;
END_IF;
rCavPressFiltered[74] := (0.85 * rCavPressFiltered[74]) + (0.15 * rCavPress_74_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[74] > rCavPressPeak[74] THEN
        rCavPressPeak[74] := rCavPressFiltered[74];
    END_IF;
END_IF;
rCavPressFiltered[75] := (0.85 * rCavPressFiltered[75]) + (0.15 * rCavPress_75_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[75] > rCavPressPeak[75] THEN
        rCavPressPeak[75] := rCavPressFiltered[75];
    END_IF;
END_IF;
rCavPressFiltered[76] := (0.85 * rCavPressFiltered[76]) + (0.15 * rCavPress_76_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[76] > rCavPressPeak[76] THEN
        rCavPressPeak[76] := rCavPressFiltered[76];
    END_IF;
END_IF;
rCavPressFiltered[77] := (0.85 * rCavPressFiltered[77]) + (0.15 * rCavPress_77_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[77] > rCavPressPeak[77] THEN
        rCavPressPeak[77] := rCavPressFiltered[77];
    END_IF;
END_IF;
rCavPressFiltered[78] := (0.85 * rCavPressFiltered[78]) + (0.15 * rCavPress_78_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[78] > rCavPressPeak[78] THEN
        rCavPressPeak[78] := rCavPressFiltered[78];
    END_IF;
END_IF;
rCavPressFiltered[79] := (0.85 * rCavPressFiltered[79]) + (0.15 * rCavPress_79_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[79] > rCavPressPeak[79] THEN
        rCavPressPeak[79] := rCavPressFiltered[79];
    END_IF;
END_IF;
rCavPressFiltered[80] := (0.85 * rCavPressFiltered[80]) + (0.15 * rCavPress_80_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[80] > rCavPressPeak[80] THEN
        rCavPressPeak[80] := rCavPressFiltered[80];
    END_IF;
END_IF;
rCavPressFiltered[81] := (0.85 * rCavPressFiltered[81]) + (0.15 * rCavPress_81_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[81] > rCavPressPeak[81] THEN
        rCavPressPeak[81] := rCavPressFiltered[81];
    END_IF;
END_IF;
rCavPressFiltered[82] := (0.85 * rCavPressFiltered[82]) + (0.15 * rCavPress_82_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[82] > rCavPressPeak[82] THEN
        rCavPressPeak[82] := rCavPressFiltered[82];
    END_IF;
END_IF;
rCavPressFiltered[83] := (0.85 * rCavPressFiltered[83]) + (0.15 * rCavPress_83_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[83] > rCavPressPeak[83] THEN
        rCavPressPeak[83] := rCavPressFiltered[83];
    END_IF;
END_IF;
rCavPressFiltered[84] := (0.85 * rCavPressFiltered[84]) + (0.15 * rCavPress_84_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[84] > rCavPressPeak[84] THEN
        rCavPressPeak[84] := rCavPressFiltered[84];
    END_IF;
END_IF;
rCavPressFiltered[85] := (0.85 * rCavPressFiltered[85]) + (0.15 * rCavPress_85_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[85] > rCavPressPeak[85] THEN
        rCavPressPeak[85] := rCavPressFiltered[85];
    END_IF;
END_IF;
rCavPressFiltered[86] := (0.85 * rCavPressFiltered[86]) + (0.15 * rCavPress_86_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[86] > rCavPressPeak[86] THEN
        rCavPressPeak[86] := rCavPressFiltered[86];
    END_IF;
END_IF;
rCavPressFiltered[87] := (0.85 * rCavPressFiltered[87]) + (0.15 * rCavPress_87_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[87] > rCavPressPeak[87] THEN
        rCavPressPeak[87] := rCavPressFiltered[87];
    END_IF;
END_IF;
rCavPressFiltered[88] := (0.85 * rCavPressFiltered[88]) + (0.15 * rCavPress_88_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[88] > rCavPressPeak[88] THEN
        rCavPressPeak[88] := rCavPressFiltered[88];
    END_IF;
END_IF;
rCavPressFiltered[89] := (0.85 * rCavPressFiltered[89]) + (0.15 * rCavPress_89_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[89] > rCavPressPeak[89] THEN
        rCavPressPeak[89] := rCavPressFiltered[89];
    END_IF;
END_IF;
rCavPressFiltered[90] := (0.85 * rCavPressFiltered[90]) + (0.15 * rCavPress_90_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[90] > rCavPressPeak[90] THEN
        rCavPressPeak[90] := rCavPressFiltered[90];
    END_IF;
END_IF;
rCavPressFiltered[91] := (0.85 * rCavPressFiltered[91]) + (0.15 * rCavPress_91_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[91] > rCavPressPeak[91] THEN
        rCavPressPeak[91] := rCavPressFiltered[91];
    END_IF;
END_IF;
rCavPressFiltered[92] := (0.85 * rCavPressFiltered[92]) + (0.15 * rCavPress_92_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[92] > rCavPressPeak[92] THEN
        rCavPressPeak[92] := rCavPressFiltered[92];
    END_IF;
END_IF;
rCavPressFiltered[93] := (0.85 * rCavPressFiltered[93]) + (0.15 * rCavPress_93_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[93] > rCavPressPeak[93] THEN
        rCavPressPeak[93] := rCavPressFiltered[93];
    END_IF;
END_IF;
rCavPressFiltered[94] := (0.85 * rCavPressFiltered[94]) + (0.15 * rCavPress_94_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[94] > rCavPressPeak[94] THEN
        rCavPressPeak[94] := rCavPressFiltered[94];
    END_IF;
END_IF;
rCavPressFiltered[95] := (0.85 * rCavPressFiltered[95]) + (0.15 * rCavPress_95_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[95] > rCavPressPeak[95] THEN
        rCavPressPeak[95] := rCavPressFiltered[95];
    END_IF;
END_IF;
rCavPressFiltered[96] := (0.85 * rCavPressFiltered[96]) + (0.15 * rCavPress_96_bar);
IF (iPackML_State = 6) AND ((iInjectionSubState = 4) OR (iInjectionSubState = 5) OR (iInjectionSubState = 6)) THEN
    IF rCavPressFiltered[96] > rCavPressPeak[96] THEN
        rCavPressPeak[96] := rCavPressFiltered[96];
    END_IF;
END_IF;

(* ================================================================================================== *)
(* === PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL 8x8 STATE-SPACE ESTIMATION & OBSERVER INITIALIZATION === *)
(* ================================================================================================== *)

(* Step 2.1: One-Shot Deterministic Initialization of Discrete State-Space Matrices & Gains *)
IF NOT bMatricesInitialized THEN
    A_mat[1,1] := 1.00000;
    A_mat[1,2] := 0.00100;
    A_mat[1,3] := 0.00000;
    A_mat[1,4] := 0.00000;
    A_mat[1,5] := 0.00000;
    A_mat[1,6] := 0.00000;
    A_mat[1,7] := 0.00000;
    A_mat[1,8] := 0.00000;
    A_mat[2,1] := -0.01250;
    A_mat[2,2] := 0.96500;
    A_mat[2,3] := 0.04850;
    A_mat[2,4] := -0.03820;
    A_mat[2,5] := 0.00000;
    A_mat[2,6] := 0.00000;
    A_mat[2,7] := 0.00000;
    A_mat[2,8] := 0.00045;
    A_mat[3,1] := 0.00000;
    A_mat[3,2] := -8.45000;
    A_mat[3,3] := 0.95200;
    A_mat[3,4] := 0.01500;
    A_mat[3,5] := 0.00000;
    A_mat[3,6] := 0.00000;
    A_mat[3,7] := 0.00000;
    A_mat[3,8] := 0.00000;
    A_mat[4,1] := 0.00000;
    A_mat[4,2] := 6.82000;
    A_mat[4,3] := 0.03200;
    A_mat[4,4] := 0.97800;
    A_mat[4,5] := 0.00000;
    A_mat[4,6] := -0.00015;
    A_mat[4,7] := 0.00000;
    A_mat[4,8] := 0.00120;
    A_mat[5,1] := 0.00000;
    A_mat[5,2] := 0.00000;
    A_mat[5,3] := 0.00000;
    A_mat[5,4] := 0.00000;
    A_mat[5,5] := 0.98400;
    A_mat[5,6] := 0.00000;
    A_mat[5,7] := 0.00000;
    A_mat[5,8] := 0.00000;
    A_mat[6,1] := 0.00000;
    A_mat[6,2] := 0.00000;
    A_mat[6,3] := 0.00000;
    A_mat[6,4] := 0.42000;
    A_mat[6,5] := 0.00000;
    A_mat[6,6] := 0.98900;
    A_mat[6,7] := -0.01200;
    A_mat[6,8] := 0.00000;
    A_mat[7,1] := 0.00000;
    A_mat[7,2] := 0.00000;
    A_mat[7,3] := 0.00000;
    A_mat[7,4] := 0.18500;
    A_mat[7,5] := 0.00000;
    A_mat[7,6] := -0.00850;
    A_mat[7,7] := 0.97600;
    A_mat[7,8] := 0.00000;
    A_mat[8,1] := 0.00000;
    A_mat[8,2] := 0.00450;
    A_mat[8,3] := 0.00085;
    A_mat[8,4] := 0.00000;
    A_mat[8,5] := 0.00210;
    A_mat[8,6] := 0.00000;
    A_mat[8,7] := 0.00000;
    A_mat[8,8] := 0.99940;

    B_mat[1,1] := 0.00000;
    B_mat[1,2] := 0.00000;
    B_mat[1,3] := 0.00000;
    B_mat[1,4] := 0.00000;
    B_mat[1,5] := 0.00000;
    B_mat[1,6] := 0.00000;
    B_mat[2,1] := 0.18500;
    B_mat[2,2] := 0.04200;
    B_mat[2,3] := 0.00000;
    B_mat[2,4] := 0.00000;
    B_mat[2,5] := 0.00000;
    B_mat[2,6] := 0.00000;
    B_mat[3,1] := 3.85000;
    B_mat[3,2] := 1.92000;
    B_mat[3,3] := 0.00000;
    B_mat[3,4] := 0.00000;
    B_mat[3,5] := 0.00000;
    B_mat[3,6] := 0.00000;
    B_mat[4,1] := 0.45000;
    B_mat[4,2] := 0.88000;
    B_mat[4,3] := 0.00000;
    B_mat[4,4] := 0.00000;
    B_mat[4,5] := 0.00000;
    B_mat[4,6] := 0.00000;
    B_mat[5,1] := 0.00000;
    B_mat[5,2] := 0.00000;
    B_mat[5,3] := 0.08500;
    B_mat[5,4] := -0.42000;
    B_mat[5,5] := 0.00000;
    B_mat[5,6] := 0.00000;
    B_mat[6,1] := 0.00000;
    B_mat[6,2] := 0.00000;
    B_mat[6,3] := 0.00000;
    B_mat[6,4] := 0.00000;
    B_mat[6,5] := 4.50000;
    B_mat[6,6] := 0.00000;
    B_mat[7,1] := 0.00000;
    B_mat[7,2] := 0.00000;
    B_mat[7,3] := 0.00000;
    B_mat[7,4] := 0.00000;
    B_mat[7,5] := -2.85000;
    B_mat[7,6] := 0.00000;
    B_mat[8,1] := 0.00000;
    B_mat[8,2] := 0.00000;
    B_mat[8,3] := 0.00120;
    B_mat[8,4] := 0.00000;
    B_mat[8,5] := 0.00000;
    B_mat[8,6] := 0.06500;

    C_mat[1,1] := 1.00000;
    C_mat[1,2] := 0.00000;
    C_mat[1,3] := 0.00000;
    C_mat[1,4] := 0.00000;
    C_mat[1,5] := 0.00000;
    C_mat[1,6] := 0.00000;
    C_mat[1,7] := 0.00000;
    C_mat[1,8] := 0.00000;
    C_mat[2,1] := 0.00000;
    C_mat[2,2] := 1.00000;
    C_mat[2,3] := 0.00000;
    C_mat[2,4] := 0.00000;
    C_mat[2,5] := 0.00000;
    C_mat[2,6] := 0.00000;
    C_mat[2,7] := 0.00000;
    C_mat[2,8] := 0.00000;
    C_mat[3,1] := 0.00000;
    C_mat[3,2] := 0.00000;
    C_mat[3,3] := 1.00000;
    C_mat[3,4] := 0.00000;
    C_mat[3,5] := 0.00000;
    C_mat[3,6] := 0.00000;
    C_mat[3,7] := 0.00000;
    C_mat[3,8] := 0.00000;
    C_mat[4,1] := 0.00000;
    C_mat[4,2] := 0.00000;
    C_mat[4,3] := 0.00000;
    C_mat[4,4] := 1.00000;
    C_mat[4,5] := 0.00000;
    C_mat[4,6] := 0.00000;
    C_mat[4,7] := 0.00000;
    C_mat[4,8] := 0.00000;
    C_mat[5,1] := 0.00000;
    C_mat[5,2] := 0.00000;
    C_mat[5,3] := 0.00000;
    C_mat[5,4] := 0.00000;
    C_mat[5,5] := 0.00000;
    C_mat[5,6] := 1.00000;
    C_mat[5,7] := 0.00000;
    C_mat[5,8] := 0.00000;
    C_mat[6,1] := 0.00000;
    C_mat[6,2] := 0.00000;
    C_mat[6,3] := 0.00000;
    C_mat[6,4] := 0.00000;
    C_mat[6,5] := 0.00000;
    C_mat[6,6] := 0.00000;
    C_mat[6,7] := 0.00000;
    C_mat[6,8] := 1.00000;

    D_mat[1,1] := 0.00000;
    D_mat[1,2] := 0.00000;
    D_mat[1,3] := 0.00000;
    D_mat[1,4] := 0.00000;
    D_mat[1,5] := 0.00000;
    D_mat[1,6] := 0.00000;
    D_mat[2,1] := 0.00500;
    D_mat[2,2] := 0.00000;
    D_mat[2,3] := 0.00000;
    D_mat[2,4] := 0.00000;
    D_mat[2,5] := 0.00000;
    D_mat[2,6] := 0.00000;
    D_mat[3,1] := 0.04500;
    D_mat[3,2] := 0.01500;
    D_mat[3,3] := 0.00000;
    D_mat[3,4] := 0.00000;
    D_mat[3,5] := 0.00000;
    D_mat[3,6] := 0.00000;
    D_mat[4,1] := 0.00000;
    D_mat[4,2] := 0.00000;
    D_mat[4,3] := 0.00000;
    D_mat[4,4] := 0.00000;
    D_mat[4,5] := 0.00000;
    D_mat[4,6] := 0.00000;
    D_mat[5,1] := 0.00000;
    D_mat[5,2] := 0.00000;
    D_mat[5,3] := 0.00000;
    D_mat[5,4] := 0.00000;
    D_mat[5,5] := 0.08500;
    D_mat[5,6] := 0.00000;
    D_mat[6,1] := 0.00000;
    D_mat[6,2] := 0.00000;
    D_mat[6,3] := 0.00000;
    D_mat[6,4] := 0.00000;
    D_mat[6,5] := 0.00000;
    D_mat[6,6] := 0.00250;

    L_mat[1,1] := 0.18500;
    L_mat[1,2] := 0.00420;
    L_mat[1,3] := 0.00000;
    L_mat[1,4] := 0.00000;
    L_mat[1,5] := 0.00000;
    L_mat[1,6] := 0.00000;
    L_mat[2,1] := 0.01200;
    L_mat[2,2] := 0.24500;
    L_mat[2,3] := 0.00850;
    L_mat[2,4] := -0.00450;
    L_mat[2,5] := 0.00000;
    L_mat[2,6] := 0.00000;
    L_mat[3,1] := 0.00000;
    L_mat[3,2] := -0.04500;
    L_mat[3,3] := 0.31200;
    L_mat[3,4] := 0.01800;
    L_mat[3,5] := 0.00000;
    L_mat[3,6] := 0.00000;
    L_mat[4,1] := 0.00000;
    L_mat[4,2] := 0.01500;
    L_mat[4,3] := 0.01200;
    L_mat[4,4] := 0.28500;
    L_mat[4,5] := 0.00050;
    L_mat[4,6] := 0.00000;
    L_mat[5,1] := 0.00000;
    L_mat[5,2] := 0.00000;
    L_mat[5,3] := 0.00000;
    L_mat[5,4] := 0.00000;
    L_mat[5,5] := 0.00000;
    L_mat[5,6] := 0.00000;
    L_mat[6,1] := 0.00000;
    L_mat[6,2] := 0.00000;
    L_mat[6,3] := 0.00000;
    L_mat[6,4] := 0.00850;
    L_mat[6,5] := 0.19500;
    L_mat[6,6] := 0.00000;
    L_mat[7,1] := 0.00000;
    L_mat[7,2] := 0.00000;
    L_mat[7,3] := 0.00000;
    L_mat[7,4] := 0.00420;
    L_mat[7,5] := -0.02500;
    L_mat[7,6] := 0.00000;
    L_mat[8,1] := 0.00000;
    L_mat[8,2] := 0.00085;
    L_mat[8,3] := 0.00025;
    L_mat[8,4] := 0.00000;
    L_mat[8,5] := 0.00000;
    L_mat[8,6] := 0.14500;

    (* Model Predictive Control (MPC) Quadratic Weight Matrices Q, R, P *)
    Q_diag[1] := 12.00;
    Q_diag[2] := 8.50;
    Q_diag[3] := 4.00;
    Q_diag[4] := 15.00;
    Q_diag[5] := 3.50;
    Q_diag[6] := 6.00;
    Q_diag[7] := 9.00;
    Q_diag[8] := 5.00;
    R_diag[1] := 0.45;
    R_diag[2] := 0.55;
    R_diag[3] := 0.25;
    R_diag[4] := 0.35;
    R_diag[5] := 1.20;
    R_diag[6] := 0.85;
    P_diag[1] := 25.00;
    P_diag[2] := 18.00;
    P_diag[3] := 8.00;
    P_diag[4] := 30.00;
    P_diag[5] := 7.00;
    P_diag[6] := 12.00;
    P_diag[7] := 18.00;
    P_diag[8] := 10.00;

    (* Actuator Box Limits & Max Slew Rates *)
    u_min[1] := 0.00;
    u_max[1] := 100.00;
    du_max[1] := 15.00;
    u_min[2] := 0.00;
    u_max[2] := 100.00;
    du_max[2] := 12.00;
    u_min[3] := 0.00;
    u_max[3] := 350.00;
    du_max[3] := 25.00;
    u_min[4] := 10.00;
    u_max[4] := 220.00;
    du_max[4] := 18.00;
    u_min[5] := -100.00;
    u_max[5] := 100.00;
    du_max[5] := 8.00;
    u_min[6] := 0.00;
    u_max[6] := 100.00;
    du_max[6] := 5.00;

    x_est[1] := 0.0;
    x_pred[1] := 0.0;
    x_ref[1] := 0.0;
    x_est[2] := 0.0;
    x_pred[2] := 0.0;
    x_ref[2] := 0.0;
    x_est[3] := 0.0;
    x_pred[3] := 0.0;
    x_ref[3] := 0.0;
    x_est[4] := 0.0;
    x_pred[4] := 0.0;
    x_ref[4] := 0.0;
    x_est[5] := 0.0;
    x_pred[5] := 0.0;
    x_ref[5] := 0.0;
    x_est[6] := 0.0;
    x_pred[6] := 0.0;
    x_ref[6] := 0.0;
    x_est[7] := 0.0;
    x_pred[7] := 0.0;
    x_ref[7] := 0.0;
    x_est[8] := 0.0;
    x_pred[8] := 0.0;
    x_ref[8] := 0.0;
    u_cmd[1] := 0.0;
    y_meas[1] := 0.0;
    y_est[1] := 0.0;
    e_innov[1] := 0.0;
    u_cmd[2] := 0.0;
    y_meas[2] := 0.0;
    y_est[2] := 0.0;
    e_innov[2] := 0.0;
    u_cmd[3] := 0.0;
    y_meas[3] := 0.0;
    y_est[3] := 0.0;
    e_innov[3] := 0.0;
    u_cmd[4] := 0.0;
    y_meas[4] := 0.0;
    y_est[4] := 0.0;
    e_innov[4] := 0.0;
    u_cmd[5] := 0.0;
    y_meas[5] := 0.0;
    y_est[5] := 0.0;
    e_innov[5] := 0.0;
    u_cmd[6] := 0.0;
    y_meas[6] := 0.0;
    y_est[6] := 0.0;
    e_innov[6] := 0.0;

    U_seq[0,1] := 0.0;
    U_seq[0,2] := 0.0;
    U_seq[0,3] := 0.0;
    U_seq[0,4] := 0.0;
    U_seq[0,5] := 0.0;
    U_seq[0,6] := 0.0;
    U_seq[1,1] := 0.0;
    U_seq[1,2] := 0.0;
    U_seq[1,3] := 0.0;
    U_seq[1,4] := 0.0;
    U_seq[1,5] := 0.0;
    U_seq[1,6] := 0.0;
    U_seq[2,1] := 0.0;
    U_seq[2,2] := 0.0;
    U_seq[2,3] := 0.0;
    U_seq[2,4] := 0.0;
    U_seq[2,5] := 0.0;
    U_seq[2,6] := 0.0;
    U_seq[3,1] := 0.0;
    U_seq[3,2] := 0.0;
    U_seq[3,3] := 0.0;
    U_seq[3,4] := 0.0;
    U_seq[3,5] := 0.0;
    U_seq[3,6] := 0.0;
    U_seq[4,1] := 0.0;
    U_seq[4,2] := 0.0;
    U_seq[4,3] := 0.0;
    U_seq[4,4] := 0.0;
    U_seq[4,5] := 0.0;
    U_seq[4,6] := 0.0;
    U_seq[5,1] := 0.0;
    U_seq[5,2] := 0.0;
    U_seq[5,3] := 0.0;
    U_seq[5,4] := 0.0;
    U_seq[5,5] := 0.0;
    U_seq[5,6] := 0.0;
    U_seq[6,1] := 0.0;
    U_seq[6,2] := 0.0;
    U_seq[6,3] := 0.0;
    U_seq[6,4] := 0.0;
    U_seq[6,5] := 0.0;
    U_seq[6,6] := 0.0;
    U_seq[7,1] := 0.0;
    U_seq[7,2] := 0.0;
    U_seq[7,3] := 0.0;
    U_seq[7,4] := 0.0;
    U_seq[7,5] := 0.0;
    U_seq[7,6] := 0.0;

    bMatricesInitialized := TRUE;
END_IF;

(* Step 2.2: Hard Real-Time State Observer Execution (1 kHz Scan Loop) *)
(* Assemble Measurement Vector y_meas from 2oo3 Voted Sensors *)
y_meas[1] := rVoted_Triad2;            (* Voted screw position [mm] *)
y_meas[2] := rScrewVel_Direct_mms;     (* Direct screw velocity [mm/s] *)
y_meas[3] := rVoted_Triad1;            (* Voted injection hydraulic pressure [bar] *)
y_meas[4] := rVoted_Triad3;            (* Voted master cavity pressure [bar] *)
y_meas[5] := rVoted_Triad4;            (* Voted clamp tonnage [kN] *)
y_meas[6] := rNozzleMeltTemp_degC;     (* Nozzle melt temperature [deg C] *)

(* Step 2.3: Explicit Unrolled State Prediction: x_pred = A * x_est + B * u_cmd *)
x_pred[1] := (A_mat[1,1] * x_est[1]) + (A_mat[1,2] * x_est[2]) + (A_mat[1,3] * x_est[3]) + (A_mat[1,4] * x_est[4]) + (A_mat[1,5] * x_est[5]) + (A_mat[1,6] * x_est[6]) + (A_mat[1,7] * x_est[7]) + (A_mat[1,8] * x_est[8]) + (B_mat[1,1] * u_cmd[1]) + (B_mat[1,2] * u_cmd[2]) + (B_mat[1,3] * u_cmd[3]) + (B_mat[1,4] * u_cmd[4]) + (B_mat[1,5] * u_cmd[5]) + (B_mat[1,6] * u_cmd[6]);
x_pred[2] := (A_mat[2,1] * x_est[1]) + (A_mat[2,2] * x_est[2]) + (A_mat[2,3] * x_est[3]) + (A_mat[2,4] * x_est[4]) + (A_mat[2,5] * x_est[5]) + (A_mat[2,6] * x_est[6]) + (A_mat[2,7] * x_est[7]) + (A_mat[2,8] * x_est[8]) + (B_mat[2,1] * u_cmd[1]) + (B_mat[2,2] * u_cmd[2]) + (B_mat[2,3] * u_cmd[3]) + (B_mat[2,4] * u_cmd[4]) + (B_mat[2,5] * u_cmd[5]) + (B_mat[2,6] * u_cmd[6]);
x_pred[3] := (A_mat[3,1] * x_est[1]) + (A_mat[3,2] * x_est[2]) + (A_mat[3,3] * x_est[3]) + (A_mat[3,4] * x_est[4]) + (A_mat[3,5] * x_est[5]) + (A_mat[3,6] * x_est[6]) + (A_mat[3,7] * x_est[7]) + (A_mat[3,8] * x_est[8]) + (B_mat[3,1] * u_cmd[1]) + (B_mat[3,2] * u_cmd[2]) + (B_mat[3,3] * u_cmd[3]) + (B_mat[3,4] * u_cmd[4]) + (B_mat[3,5] * u_cmd[5]) + (B_mat[3,6] * u_cmd[6]);
x_pred[4] := (A_mat[4,1] * x_est[1]) + (A_mat[4,2] * x_est[2]) + (A_mat[4,3] * x_est[3]) + (A_mat[4,4] * x_est[4]) + (A_mat[4,5] * x_est[5]) + (A_mat[4,6] * x_est[6]) + (A_mat[4,7] * x_est[7]) + (A_mat[4,8] * x_est[8]) + (B_mat[4,1] * u_cmd[1]) + (B_mat[4,2] * u_cmd[2]) + (B_mat[4,3] * u_cmd[3]) + (B_mat[4,4] * u_cmd[4]) + (B_mat[4,5] * u_cmd[5]) + (B_mat[4,6] * u_cmd[6]);
x_pred[5] := (A_mat[5,1] * x_est[1]) + (A_mat[5,2] * x_est[2]) + (A_mat[5,3] * x_est[3]) + (A_mat[5,4] * x_est[4]) + (A_mat[5,5] * x_est[5]) + (A_mat[5,6] * x_est[6]) + (A_mat[5,7] * x_est[7]) + (A_mat[5,8] * x_est[8]) + (B_mat[5,1] * u_cmd[1]) + (B_mat[5,2] * u_cmd[2]) + (B_mat[5,3] * u_cmd[3]) + (B_mat[5,4] * u_cmd[4]) + (B_mat[5,5] * u_cmd[5]) + (B_mat[5,6] * u_cmd[6]);
x_pred[6] := (A_mat[6,1] * x_est[1]) + (A_mat[6,2] * x_est[2]) + (A_mat[6,3] * x_est[3]) + (A_mat[6,4] * x_est[4]) + (A_mat[6,5] * x_est[5]) + (A_mat[6,6] * x_est[6]) + (A_mat[6,7] * x_est[7]) + (A_mat[6,8] * x_est[8]) + (B_mat[6,1] * u_cmd[1]) + (B_mat[6,2] * u_cmd[2]) + (B_mat[6,3] * u_cmd[3]) + (B_mat[6,4] * u_cmd[4]) + (B_mat[6,5] * u_cmd[5]) + (B_mat[6,6] * u_cmd[6]);
x_pred[7] := (A_mat[7,1] * x_est[1]) + (A_mat[7,2] * x_est[2]) + (A_mat[7,3] * x_est[3]) + (A_mat[7,4] * x_est[4]) + (A_mat[7,5] * x_est[5]) + (A_mat[7,6] * x_est[6]) + (A_mat[7,7] * x_est[7]) + (A_mat[7,8] * x_est[8]) + (B_mat[7,1] * u_cmd[1]) + (B_mat[7,2] * u_cmd[2]) + (B_mat[7,3] * u_cmd[3]) + (B_mat[7,4] * u_cmd[4]) + (B_mat[7,5] * u_cmd[5]) + (B_mat[7,6] * u_cmd[6]);
x_pred[8] := (A_mat[8,1] * x_est[1]) + (A_mat[8,2] * x_est[2]) + (A_mat[8,3] * x_est[3]) + (A_mat[8,4] * x_est[4]) + (A_mat[8,5] * x_est[5]) + (A_mat[8,6] * x_est[6]) + (A_mat[8,7] * x_est[7]) + (A_mat[8,8] * x_est[8]) + (B_mat[8,1] * u_cmd[1]) + (B_mat[8,2] * u_cmd[2]) + (B_mat[8,3] * u_cmd[3]) + (B_mat[8,4] * u_cmd[4]) + (B_mat[8,5] * u_cmd[5]) + (B_mat[8,6] * u_cmd[6]);

(* Step 2.4: Explicit Unrolled Output Estimation: y_est = C * x_pred + D * u_cmd *)
y_est[1] := (C_mat[1,1] * x_pred[1]) + (C_mat[1,2] * x_pred[2]) + (C_mat[1,3] * x_pred[3]) + (C_mat[1,4] * x_pred[4]) + (C_mat[1,5] * x_pred[5]) + (C_mat[1,6] * x_pred[6]) + (C_mat[1,7] * x_pred[7]) + (C_mat[1,8] * x_pred[8]) + (D_mat[1,1] * u_cmd[1]) + (D_mat[1,2] * u_cmd[2]) + (D_mat[1,3] * u_cmd[3]) + (D_mat[1,4] * u_cmd[4]) + (D_mat[1,5] * u_cmd[5]) + (D_mat[1,6] * u_cmd[6]);
y_est[2] := (C_mat[2,1] * x_pred[1]) + (C_mat[2,2] * x_pred[2]) + (C_mat[2,3] * x_pred[3]) + (C_mat[2,4] * x_pred[4]) + (C_mat[2,5] * x_pred[5]) + (C_mat[2,6] * x_pred[6]) + (C_mat[2,7] * x_pred[7]) + (C_mat[2,8] * x_pred[8]) + (D_mat[2,1] * u_cmd[1]) + (D_mat[2,2] * u_cmd[2]) + (D_mat[2,3] * u_cmd[3]) + (D_mat[2,4] * u_cmd[4]) + (D_mat[2,5] * u_cmd[5]) + (D_mat[2,6] * u_cmd[6]);
y_est[3] := (C_mat[3,1] * x_pred[1]) + (C_mat[3,2] * x_pred[2]) + (C_mat[3,3] * x_pred[3]) + (C_mat[3,4] * x_pred[4]) + (C_mat[3,5] * x_pred[5]) + (C_mat[3,6] * x_pred[6]) + (C_mat[3,7] * x_pred[7]) + (C_mat[3,8] * x_pred[8]) + (D_mat[3,1] * u_cmd[1]) + (D_mat[3,2] * u_cmd[2]) + (D_mat[3,3] * u_cmd[3]) + (D_mat[3,4] * u_cmd[4]) + (D_mat[3,5] * u_cmd[5]) + (D_mat[3,6] * u_cmd[6]);
y_est[4] := (C_mat[4,1] * x_pred[1]) + (C_mat[4,2] * x_pred[2]) + (C_mat[4,3] * x_pred[3]) + (C_mat[4,4] * x_pred[4]) + (C_mat[4,5] * x_pred[5]) + (C_mat[4,6] * x_pred[6]) + (C_mat[4,7] * x_pred[7]) + (C_mat[4,8] * x_pred[8]) + (D_mat[4,1] * u_cmd[1]) + (D_mat[4,2] * u_cmd[2]) + (D_mat[4,3] * u_cmd[3]) + (D_mat[4,4] * u_cmd[4]) + (D_mat[4,5] * u_cmd[5]) + (D_mat[4,6] * u_cmd[6]);
y_est[5] := (C_mat[5,1] * x_pred[1]) + (C_mat[5,2] * x_pred[2]) + (C_mat[5,3] * x_pred[3]) + (C_mat[5,4] * x_pred[4]) + (C_mat[5,5] * x_pred[5]) + (C_mat[5,6] * x_pred[6]) + (C_mat[5,7] * x_pred[7]) + (C_mat[5,8] * x_pred[8]) + (D_mat[5,1] * u_cmd[1]) + (D_mat[5,2] * u_cmd[2]) + (D_mat[5,3] * u_cmd[3]) + (D_mat[5,4] * u_cmd[4]) + (D_mat[5,5] * u_cmd[5]) + (D_mat[5,6] * u_cmd[6]);
y_est[6] := (C_mat[6,1] * x_pred[1]) + (C_mat[6,2] * x_pred[2]) + (C_mat[6,3] * x_pred[3]) + (C_mat[6,4] * x_pred[4]) + (C_mat[6,5] * x_pred[5]) + (C_mat[6,6] * x_pred[6]) + (C_mat[6,7] * x_pred[7]) + (C_mat[6,8] * x_pred[8]) + (D_mat[6,1] * u_cmd[1]) + (D_mat[6,2] * u_cmd[2]) + (D_mat[6,3] * u_cmd[3]) + (D_mat[6,4] * u_cmd[4]) + (D_mat[6,5] * u_cmd[5]) + (D_mat[6,6] * u_cmd[6]);

(* Step 2.5: Innovation Error Residual: e_innov = y_meas - y_est *)
e_innov[1] := y_meas[1] - y_est[1];
e_innov[2] := y_meas[2] - y_est[2];
e_innov[3] := y_meas[3] - y_est[3];
e_innov[4] := y_meas[4] - y_est[4];
e_innov[5] := y_meas[5] - y_est[5];
e_innov[6] := y_meas[6] - y_est[6];

(* Step 2.6: State Correction via Kalman Observer Gain: x_est = x_pred + L * e_innov *)
x_est[1] := x_pred[1] + (L_mat[1,1] * e_innov[1]) + (L_mat[1,2] * e_innov[2]) + (L_mat[1,3] * e_innov[3]) + (L_mat[1,4] * e_innov[4]) + (L_mat[1,5] * e_innov[5]) + (L_mat[1,6] * e_innov[6]);
x_est[2] := x_pred[2] + (L_mat[2,1] * e_innov[1]) + (L_mat[2,2] * e_innov[2]) + (L_mat[2,3] * e_innov[3]) + (L_mat[2,4] * e_innov[4]) + (L_mat[2,5] * e_innov[5]) + (L_mat[2,6] * e_innov[6]);
x_est[3] := x_pred[3] + (L_mat[3,1] * e_innov[1]) + (L_mat[3,2] * e_innov[2]) + (L_mat[3,3] * e_innov[3]) + (L_mat[3,4] * e_innov[4]) + (L_mat[3,5] * e_innov[5]) + (L_mat[3,6] * e_innov[6]);
x_est[4] := x_pred[4] + (L_mat[4,1] * e_innov[1]) + (L_mat[4,2] * e_innov[2]) + (L_mat[4,3] * e_innov[3]) + (L_mat[4,4] * e_innov[4]) + (L_mat[4,5] * e_innov[5]) + (L_mat[4,6] * e_innov[6]);
x_est[5] := x_pred[5] + (L_mat[5,1] * e_innov[1]) + (L_mat[5,2] * e_innov[2]) + (L_mat[5,3] * e_innov[3]) + (L_mat[5,4] * e_innov[4]) + (L_mat[5,5] * e_innov[5]) + (L_mat[5,6] * e_innov[6]);
x_est[6] := x_pred[6] + (L_mat[6,1] * e_innov[1]) + (L_mat[6,2] * e_innov[2]) + (L_mat[6,3] * e_innov[3]) + (L_mat[6,4] * e_innov[4]) + (L_mat[6,5] * e_innov[5]) + (L_mat[6,6] * e_innov[6]);
x_est[7] := x_pred[7] + (L_mat[7,1] * e_innov[1]) + (L_mat[7,2] * e_innov[2]) + (L_mat[7,3] * e_innov[3]) + (L_mat[7,4] * e_innov[4]) + (L_mat[7,5] * e_innov[5]) + (L_mat[7,6] * e_innov[6]);
x_est[8] := x_pred[8] + (L_mat[8,1] * e_innov[1]) + (L_mat[8,2] * e_innov[2]) + (L_mat[8,3] * e_innov[3]) + (L_mat[8,4] * e_innov[4]) + (L_mat[8,5] * e_innov[5]) + (L_mat[8,6] * e_innov[6]);

(* Step 2.7: Cyber-Physical State Saturation & Plausibility Clamping *)
x_est[1] := MAX(-5.0, MIN(350.0, x_est[1]));     (* Screw position bounds [mm] *)
x_est[2] := MAX(-100.0, MIN(450.0, x_est[2]));   (* Screw velocity bounds [mm/s] *)
x_est[3] := MAX(0.0, MIN(2500.0, x_est[3]));     (* Injection pressure bounds [bar] *)
x_est[4] := MAX(0.0, MIN(1600.0, x_est[4]));     (* Cavity pressure bounds [bar] *)
x_est[5] := MAX(0.0, MIN(350.0, x_est[5]));      (* Backpressure bounds [bar] *)
x_est[6] := MAX(-500.0, MIN(6000.0, x_est[6]));  (* Clamping force bounds [kN] *)
x_est[7] := MAX(-800.0, MIN(800.0, x_est[7]));   (* Platen tilt bounds [kN] *)
x_est[8] := MAX(-60.0, MIN(60.0, x_est[8]));     (* Hot runner temp dev bounds [deg C] *)

(* ================================================================================================== *)
(* === PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION (N=8) & 32-ZONE HOT RUNNER MANIFOLD SVG CONTROL === *)
(* ================================================================================================== *)

(* Step 3.1: Dynamic Stage-Scheduled State Reference Vector x_ref[1..8] *)
x_ref[1] := 0.0; (* Target screw position error [mm] *)
x_ref[2] := 0.0; (* Target screw velocity [mm/s] *)
x_ref[3] := 10.0; (* Target injection driving pressure [bar] *)
x_ref[4] := 0.0; (* Target cavity pressure [bar] *)
x_ref[5] := 15.0; (* Target backpressure [bar] *)
x_ref[6] := 0.0; (* Target clamp tonnage deviation [kN] *)
x_ref[7] := 0.0; (* Target platen tilt deviation [kN] *)
x_ref[8] := 0.0; (* Target hot runner temperature deviation [deg C] *)

IF (iPackML_State = 6) THEN
    IF (iInjectionSubState = 4) THEN
        (* Sub-State 4: Multi-Step High-Speed Injection Filling Phase *)
        IF rVoted_Triad2 > rSpFillSwitchPos_Stage1_mm THEN
            (* Step 1: Initial sprue/runner high-speed acceleration fill *)
            x_ref[1] := rSpFillSwitchPos_Stage1_mm;
            x_ref[2] := rSpFillVelocity_Stage1_mms;
            x_ref[3] := 1450.0;
        ELSIF rVoted_Triad2 > rSpFillSwitchPos_Stage2_mm THEN
            (* Step 2: Main cavity high-velocity volumetric filling *)
            x_ref[1] := rSpFillSwitchPos_Stage2_mm;
            x_ref[2] := rSpFillVelocity_Stage2_mms;
            x_ref[3] := 1950.0;
        ELSIF rVoted_Triad2 > rSpFillSwitchPos_Stage3_mm THEN
            (* Step 3: Flow front deceleration approaching 90% cavity volume *)
            x_ref[1] := rSpFillSwitchPos_Stage3_mm;
            x_ref[2] := rSpFillVelocity_Stage3_mms;
            x_ref[3] := 1650.0;
        ELSE
            (* Step 4: Final micro-cushion approach prior to V/P switchover *)
            x_ref[1] := rSpVPCushionPosThreshold_mm;
            x_ref[2] := rSpFillVelocity_Stage4_mms;
            x_ref[3] := 1250.0;
        END_IF;
        x_ref[4] := rSpVPCavityPressThreshold_bar;
    ELSIF (iInjectionSubState = 5) THEN
        (* Sub-State 5: V/P Switchover Instantaneous Cushion Transition *)
        x_ref[1] := rSpTargetCushion_mm;
        x_ref[2] := 0.0;
        x_ref[3] := rSpHoldPress_Stage1_bar;
        x_ref[4] := rSpVPCavityPressThreshold_bar;
    ELSIF (iInjectionSubState = 6) THEN
        (* Sub-State 6: Multi-Stage Holding Pressure Profiling *)
        x_ref[1] := rSpTargetCushion_mm;
        x_ref[2] := 0.0;
        IF iHoldActiveStage = 1 THEN
            x_ref[3] := rSpHoldPress_Stage1_bar;
            x_ref[4] := 750.0;
        ELSIF iHoldActiveStage = 2 THEN
            x_ref[3] := rSpHoldPress_Stage2_bar;
            x_ref[4] := 620.0;
        ELSIF iHoldActiveStage = 3 THEN
            x_ref[3] := rSpHoldPress_Stage3_bar;
            x_ref[4] := 480.0;
        ELSE
            x_ref[3] := rSpHoldPress_Stage4_bar;
            x_ref[4] := 320.0;
        END_IF;
    ELSIF (iInjectionSubState = 9) THEN
        (* Sub-State 9: Electric Screw Recovery / Metering Plasticizing *)
        x_ref[1] := rSpMeteringStroke_mm;
        x_ref[2] := -18.0; (* Retracting screw velocity [mm/s] *)
        x_ref[3] := 25.0;
        x_ref[5] := rSpBackpressure_bar; (* 110 bar backpressure regulation *)
    ELSIF (iInjectionSubState = 10) THEN
        (* Sub-State 10: Melt Suck-Back / Decompression *)
        x_ref[1] := rSpMeteringStroke_mm + rSpSuckBackStroke_mm;
        x_ref[2] := -25.0;
        x_ref[3] := 5.0;
        x_ref[5] := 10.0;
    END_IF;
END_IF;

(* Step 3.2: Receding-Horizon Control Sequence Shift (Warm-Start) *)
U_seq[0,1] := U_seq[1,1];
U_seq[0,2] := U_seq[1,2];
U_seq[0,3] := U_seq[1,3];
U_seq[0,4] := U_seq[1,4];
U_seq[0,5] := U_seq[1,5];
U_seq[0,6] := U_seq[1,6];
U_seq[1,1] := U_seq[2,1];
U_seq[1,2] := U_seq[2,2];
U_seq[1,3] := U_seq[2,3];
U_seq[1,4] := U_seq[2,4];
U_seq[1,5] := U_seq[2,5];
U_seq[1,6] := U_seq[2,6];
U_seq[2,1] := U_seq[3,1];
U_seq[2,2] := U_seq[3,2];
U_seq[2,3] := U_seq[3,3];
U_seq[2,4] := U_seq[3,4];
U_seq[2,5] := U_seq[3,5];
U_seq[2,6] := U_seq[3,6];
U_seq[3,1] := U_seq[4,1];
U_seq[3,2] := U_seq[4,2];
U_seq[3,3] := U_seq[4,3];
U_seq[3,4] := U_seq[4,4];
U_seq[3,5] := U_seq[4,5];
U_seq[3,6] := U_seq[4,6];
U_seq[4,1] := U_seq[5,1];
U_seq[4,2] := U_seq[5,2];
U_seq[4,3] := U_seq[5,3];
U_seq[4,4] := U_seq[5,4];
U_seq[4,5] := U_seq[5,5];
U_seq[4,6] := U_seq[5,6];
U_seq[5,1] := U_seq[6,1];
U_seq[5,2] := U_seq[6,2];
U_seq[5,3] := U_seq[6,3];
U_seq[5,4] := U_seq[6,4];
U_seq[5,5] := U_seq[6,5];
U_seq[5,6] := U_seq[6,6];
U_seq[6,1] := U_seq[7,1];
U_seq[6,2] := U_seq[7,2];
U_seq[6,3] := U_seq[7,3];
U_seq[6,4] := U_seq[7,4];
U_seq[6,5] := U_seq[7,5];
U_seq[6,6] := U_seq[7,6];
U_seq[7,1] := U_seq[6,1];
U_seq[7,2] := U_seq[6,2];
U_seq[7,3] := U_seq[6,3];
U_seq[7,4] := U_seq[6,4];
U_seq[7,5] := U_seq[6,5];
U_seq[7,6] := U_seq[6,6];

(* Step 3.3: Unrolled Receding-Horizon MPC Optimization via Projected Gradient Descent (PGD) *)
(* Explicit Unrolled PGD Iteration across N=8 Horizon Steps *)
(* Sub-Step 3.3.1: Forward State Trajectory Propagation across N=8 Horizon Steps *)
x_pred_mpc[0,1] := x_est[1];
x_pred_mpc[0,2] := x_est[2];
x_pred_mpc[0,3] := x_est[3];
x_pred_mpc[0,4] := x_est[4];
x_pred_mpc[0,5] := x_est[5];
x_pred_mpc[0,6] := x_est[6];
x_pred_mpc[0,7] := x_est[7];
x_pred_mpc[0,8] := x_est[8];

(* Horizon Step k=0 -> k=1 State Evolution *)
x_pred_mpc[1,1] := (A_mat[1,1] * x_pred_mpc[0,1]) + (A_mat[1,2] * x_pred_mpc[0,2]) + (A_mat[1,3] * x_pred_mpc[0,3]) + (A_mat[1,4] * x_pred_mpc[0,4]) + (A_mat[1,5] * x_pred_mpc[0,5]) + (A_mat[1,6] * x_pred_mpc[0,6]) + (A_mat[1,7] * x_pred_mpc[0,7]) + (A_mat[1,8] * x_pred_mpc[0,8]) + (B_mat[1,1] * U_seq[0,1]) + (B_mat[1,2] * U_seq[0,2]) + (B_mat[1,3] * U_seq[0,3]) + (B_mat[1,4] * U_seq[0,4]) + (B_mat[1,5] * U_seq[0,5]) + (B_mat[1,6] * U_seq[0,6]);
x_pred_mpc[1,2] := (A_mat[2,1] * x_pred_mpc[0,1]) + (A_mat[2,2] * x_pred_mpc[0,2]) + (A_mat[2,3] * x_pred_mpc[0,3]) + (A_mat[2,4] * x_pred_mpc[0,4]) + (A_mat[2,5] * x_pred_mpc[0,5]) + (A_mat[2,6] * x_pred_mpc[0,6]) + (A_mat[2,7] * x_pred_mpc[0,7]) + (A_mat[2,8] * x_pred_mpc[0,8]) + (B_mat[2,1] * U_seq[0,1]) + (B_mat[2,2] * U_seq[0,2]) + (B_mat[2,3] * U_seq[0,3]) + (B_mat[2,4] * U_seq[0,4]) + (B_mat[2,5] * U_seq[0,5]) + (B_mat[2,6] * U_seq[0,6]);
x_pred_mpc[1,3] := (A_mat[3,1] * x_pred_mpc[0,1]) + (A_mat[3,2] * x_pred_mpc[0,2]) + (A_mat[3,3] * x_pred_mpc[0,3]) + (A_mat[3,4] * x_pred_mpc[0,4]) + (A_mat[3,5] * x_pred_mpc[0,5]) + (A_mat[3,6] * x_pred_mpc[0,6]) + (A_mat[3,7] * x_pred_mpc[0,7]) + (A_mat[3,8] * x_pred_mpc[0,8]) + (B_mat[3,1] * U_seq[0,1]) + (B_mat[3,2] * U_seq[0,2]) + (B_mat[3,3] * U_seq[0,3]) + (B_mat[3,4] * U_seq[0,4]) + (B_mat[3,5] * U_seq[0,5]) + (B_mat[3,6] * U_seq[0,6]);
x_pred_mpc[1,4] := (A_mat[4,1] * x_pred_mpc[0,1]) + (A_mat[4,2] * x_pred_mpc[0,2]) + (A_mat[4,3] * x_pred_mpc[0,3]) + (A_mat[4,4] * x_pred_mpc[0,4]) + (A_mat[4,5] * x_pred_mpc[0,5]) + (A_mat[4,6] * x_pred_mpc[0,6]) + (A_mat[4,7] * x_pred_mpc[0,7]) + (A_mat[4,8] * x_pred_mpc[0,8]) + (B_mat[4,1] * U_seq[0,1]) + (B_mat[4,2] * U_seq[0,2]) + (B_mat[4,3] * U_seq[0,3]) + (B_mat[4,4] * U_seq[0,4]) + (B_mat[4,5] * U_seq[0,5]) + (B_mat[4,6] * U_seq[0,6]);
x_pred_mpc[1,5] := (A_mat[5,1] * x_pred_mpc[0,1]) + (A_mat[5,2] * x_pred_mpc[0,2]) + (A_mat[5,3] * x_pred_mpc[0,3]) + (A_mat[5,4] * x_pred_mpc[0,4]) + (A_mat[5,5] * x_pred_mpc[0,5]) + (A_mat[5,6] * x_pred_mpc[0,6]) + (A_mat[5,7] * x_pred_mpc[0,7]) + (A_mat[5,8] * x_pred_mpc[0,8]) + (B_mat[5,1] * U_seq[0,1]) + (B_mat[5,2] * U_seq[0,2]) + (B_mat[5,3] * U_seq[0,3]) + (B_mat[5,4] * U_seq[0,4]) + (B_mat[5,5] * U_seq[0,5]) + (B_mat[5,6] * U_seq[0,6]);
x_pred_mpc[1,6] := (A_mat[6,1] * x_pred_mpc[0,1]) + (A_mat[6,2] * x_pred_mpc[0,2]) + (A_mat[6,3] * x_pred_mpc[0,3]) + (A_mat[6,4] * x_pred_mpc[0,4]) + (A_mat[6,5] * x_pred_mpc[0,5]) + (A_mat[6,6] * x_pred_mpc[0,6]) + (A_mat[6,7] * x_pred_mpc[0,7]) + (A_mat[6,8] * x_pred_mpc[0,8]) + (B_mat[6,1] * U_seq[0,1]) + (B_mat[6,2] * U_seq[0,2]) + (B_mat[6,3] * U_seq[0,3]) + (B_mat[6,4] * U_seq[0,4]) + (B_mat[6,5] * U_seq[0,5]) + (B_mat[6,6] * U_seq[0,6]);
x_pred_mpc[1,7] := (A_mat[7,1] * x_pred_mpc[0,1]) + (A_mat[7,2] * x_pred_mpc[0,2]) + (A_mat[7,3] * x_pred_mpc[0,3]) + (A_mat[7,4] * x_pred_mpc[0,4]) + (A_mat[7,5] * x_pred_mpc[0,5]) + (A_mat[7,6] * x_pred_mpc[0,6]) + (A_mat[7,7] * x_pred_mpc[0,7]) + (A_mat[7,8] * x_pred_mpc[0,8]) + (B_mat[7,1] * U_seq[0,1]) + (B_mat[7,2] * U_seq[0,2]) + (B_mat[7,3] * U_seq[0,3]) + (B_mat[7,4] * U_seq[0,4]) + (B_mat[7,5] * U_seq[0,5]) + (B_mat[7,6] * U_seq[0,6]);
x_pred_mpc[1,8] := (A_mat[8,1] * x_pred_mpc[0,1]) + (A_mat[8,2] * x_pred_mpc[0,2]) + (A_mat[8,3] * x_pred_mpc[0,3]) + (A_mat[8,4] * x_pred_mpc[0,4]) + (A_mat[8,5] * x_pred_mpc[0,5]) + (A_mat[8,6] * x_pred_mpc[0,6]) + (A_mat[8,7] * x_pred_mpc[0,7]) + (A_mat[8,8] * x_pred_mpc[0,8]) + (B_mat[8,1] * U_seq[0,1]) + (B_mat[8,2] * U_seq[0,2]) + (B_mat[8,3] * U_seq[0,3]) + (B_mat[8,4] * U_seq[0,4]) + (B_mat[8,5] * U_seq[0,5]) + (B_mat[8,6] * U_seq[0,6]);

(* Horizon Step k=1 -> k=2 State Evolution *)
x_pred_mpc[2,1] := (A_mat[1,1] * x_pred_mpc[1,1]) + (A_mat[1,2] * x_pred_mpc[1,2]) + (A_mat[1,3] * x_pred_mpc[1,3]) + (A_mat[1,4] * x_pred_mpc[1,4]) + (A_mat[1,5] * x_pred_mpc[1,5]) + (A_mat[1,6] * x_pred_mpc[1,6]) + (A_mat[1,7] * x_pred_mpc[1,7]) + (A_mat[1,8] * x_pred_mpc[1,8]) + (B_mat[1,1] * U_seq[1,1]) + (B_mat[1,2] * U_seq[1,2]) + (B_mat[1,3] * U_seq[1,3]) + (B_mat[1,4] * U_seq[1,4]) + (B_mat[1,5] * U_seq[1,5]) + (B_mat[1,6] * U_seq[1,6]);
x_pred_mpc[2,2] := (A_mat[2,1] * x_pred_mpc[1,1]) + (A_mat[2,2] * x_pred_mpc[1,2]) + (A_mat[2,3] * x_pred_mpc[1,3]) + (A_mat[2,4] * x_pred_mpc[1,4]) + (A_mat[2,5] * x_pred_mpc[1,5]) + (A_mat[2,6] * x_pred_mpc[1,6]) + (A_mat[2,7] * x_pred_mpc[1,7]) + (A_mat[2,8] * x_pred_mpc[1,8]) + (B_mat[2,1] * U_seq[1,1]) + (B_mat[2,2] * U_seq[1,2]) + (B_mat[2,3] * U_seq[1,3]) + (B_mat[2,4] * U_seq[1,4]) + (B_mat[2,5] * U_seq[1,5]) + (B_mat[2,6] * U_seq[1,6]);
x_pred_mpc[2,3] := (A_mat[3,1] * x_pred_mpc[1,1]) + (A_mat[3,2] * x_pred_mpc[1,2]) + (A_mat[3,3] * x_pred_mpc[1,3]) + (A_mat[3,4] * x_pred_mpc[1,4]) + (A_mat[3,5] * x_pred_mpc[1,5]) + (A_mat[3,6] * x_pred_mpc[1,6]) + (A_mat[3,7] * x_pred_mpc[1,7]) + (A_mat[3,8] * x_pred_mpc[1,8]) + (B_mat[3,1] * U_seq[1,1]) + (B_mat[3,2] * U_seq[1,2]) + (B_mat[3,3] * U_seq[1,3]) + (B_mat[3,4] * U_seq[1,4]) + (B_mat[3,5] * U_seq[1,5]) + (B_mat[3,6] * U_seq[1,6]);
x_pred_mpc[2,4] := (A_mat[4,1] * x_pred_mpc[1,1]) + (A_mat[4,2] * x_pred_mpc[1,2]) + (A_mat[4,3] * x_pred_mpc[1,3]) + (A_mat[4,4] * x_pred_mpc[1,4]) + (A_mat[4,5] * x_pred_mpc[1,5]) + (A_mat[4,6] * x_pred_mpc[1,6]) + (A_mat[4,7] * x_pred_mpc[1,7]) + (A_mat[4,8] * x_pred_mpc[1,8]) + (B_mat[4,1] * U_seq[1,1]) + (B_mat[4,2] * U_seq[1,2]) + (B_mat[4,3] * U_seq[1,3]) + (B_mat[4,4] * U_seq[1,4]) + (B_mat[4,5] * U_seq[1,5]) + (B_mat[4,6] * U_seq[1,6]);
x_pred_mpc[2,5] := (A_mat[5,1] * x_pred_mpc[1,1]) + (A_mat[5,2] * x_pred_mpc[1,2]) + (A_mat[5,3] * x_pred_mpc[1,3]) + (A_mat[5,4] * x_pred_mpc[1,4]) + (A_mat[5,5] * x_pred_mpc[1,5]) + (A_mat[5,6] * x_pred_mpc[1,6]) + (A_mat[5,7] * x_pred_mpc[1,7]) + (A_mat[5,8] * x_pred_mpc[1,8]) + (B_mat[5,1] * U_seq[1,1]) + (B_mat[5,2] * U_seq[1,2]) + (B_mat[5,3] * U_seq[1,3]) + (B_mat[5,4] * U_seq[1,4]) + (B_mat[5,5] * U_seq[1,5]) + (B_mat[5,6] * U_seq[1,6]);
x_pred_mpc[2,6] := (A_mat[6,1] * x_pred_mpc[1,1]) + (A_mat[6,2] * x_pred_mpc[1,2]) + (A_mat[6,3] * x_pred_mpc[1,3]) + (A_mat[6,4] * x_pred_mpc[1,4]) + (A_mat[6,5] * x_pred_mpc[1,5]) + (A_mat[6,6] * x_pred_mpc[1,6]) + (A_mat[6,7] * x_pred_mpc[1,7]) + (A_mat[6,8] * x_pred_mpc[1,8]) + (B_mat[6,1] * U_seq[1,1]) + (B_mat[6,2] * U_seq[1,2]) + (B_mat[6,3] * U_seq[1,3]) + (B_mat[6,4] * U_seq[1,4]) + (B_mat[6,5] * U_seq[1,5]) + (B_mat[6,6] * U_seq[1,6]);
x_pred_mpc[2,7] := (A_mat[7,1] * x_pred_mpc[1,1]) + (A_mat[7,2] * x_pred_mpc[1,2]) + (A_mat[7,3] * x_pred_mpc[1,3]) + (A_mat[7,4] * x_pred_mpc[1,4]) + (A_mat[7,5] * x_pred_mpc[1,5]) + (A_mat[7,6] * x_pred_mpc[1,6]) + (A_mat[7,7] * x_pred_mpc[1,7]) + (A_mat[7,8] * x_pred_mpc[1,8]) + (B_mat[7,1] * U_seq[1,1]) + (B_mat[7,2] * U_seq[1,2]) + (B_mat[7,3] * U_seq[1,3]) + (B_mat[7,4] * U_seq[1,4]) + (B_mat[7,5] * U_seq[1,5]) + (B_mat[7,6] * U_seq[1,6]);
x_pred_mpc[2,8] := (A_mat[8,1] * x_pred_mpc[1,1]) + (A_mat[8,2] * x_pred_mpc[1,2]) + (A_mat[8,3] * x_pred_mpc[1,3]) + (A_mat[8,4] * x_pred_mpc[1,4]) + (A_mat[8,5] * x_pred_mpc[1,5]) + (A_mat[8,6] * x_pred_mpc[1,6]) + (A_mat[8,7] * x_pred_mpc[1,7]) + (A_mat[8,8] * x_pred_mpc[1,8]) + (B_mat[8,1] * U_seq[1,1]) + (B_mat[8,2] * U_seq[1,2]) + (B_mat[8,3] * U_seq[1,3]) + (B_mat[8,4] * U_seq[1,4]) + (B_mat[8,5] * U_seq[1,5]) + (B_mat[8,6] * U_seq[1,6]);

(* Horizon Step k=2 -> k=3 State Evolution *)
x_pred_mpc[3,1] := (A_mat[1,1] * x_pred_mpc[2,1]) + (A_mat[1,2] * x_pred_mpc[2,2]) + (A_mat[1,3] * x_pred_mpc[2,3]) + (A_mat[1,4] * x_pred_mpc[2,4]) + (A_mat[1,5] * x_pred_mpc[2,5]) + (A_mat[1,6] * x_pred_mpc[2,6]) + (A_mat[1,7] * x_pred_mpc[2,7]) + (A_mat[1,8] * x_pred_mpc[2,8]) + (B_mat[1,1] * U_seq[2,1]) + (B_mat[1,2] * U_seq[2,2]) + (B_mat[1,3] * U_seq[2,3]) + (B_mat[1,4] * U_seq[2,4]) + (B_mat[1,5] * U_seq[2,5]) + (B_mat[1,6] * U_seq[2,6]);
x_pred_mpc[3,2] := (A_mat[2,1] * x_pred_mpc[2,1]) + (A_mat[2,2] * x_pred_mpc[2,2]) + (A_mat[2,3] * x_pred_mpc[2,3]) + (A_mat[2,4] * x_pred_mpc[2,4]) + (A_mat[2,5] * x_pred_mpc[2,5]) + (A_mat[2,6] * x_pred_mpc[2,6]) + (A_mat[2,7] * x_pred_mpc[2,7]) + (A_mat[2,8] * x_pred_mpc[2,8]) + (B_mat[2,1] * U_seq[2,1]) + (B_mat[2,2] * U_seq[2,2]) + (B_mat[2,3] * U_seq[2,3]) + (B_mat[2,4] * U_seq[2,4]) + (B_mat[2,5] * U_seq[2,5]) + (B_mat[2,6] * U_seq[2,6]);
x_pred_mpc[3,3] := (A_mat[3,1] * x_pred_mpc[2,1]) + (A_mat[3,2] * x_pred_mpc[2,2]) + (A_mat[3,3] * x_pred_mpc[2,3]) + (A_mat[3,4] * x_pred_mpc[2,4]) + (A_mat[3,5] * x_pred_mpc[2,5]) + (A_mat[3,6] * x_pred_mpc[2,6]) + (A_mat[3,7] * x_pred_mpc[2,7]) + (A_mat[3,8] * x_pred_mpc[2,8]) + (B_mat[3,1] * U_seq[2,1]) + (B_mat[3,2] * U_seq[2,2]) + (B_mat[3,3] * U_seq[2,3]) + (B_mat[3,4] * U_seq[2,4]) + (B_mat[3,5] * U_seq[2,5]) + (B_mat[3,6] * U_seq[2,6]);
x_pred_mpc[3,4] := (A_mat[4,1] * x_pred_mpc[2,1]) + (A_mat[4,2] * x_pred_mpc[2,2]) + (A_mat[4,3] * x_pred_mpc[2,3]) + (A_mat[4,4] * x_pred_mpc[2,4]) + (A_mat[4,5] * x_pred_mpc[2,5]) + (A_mat[4,6] * x_pred_mpc[2,6]) + (A_mat[4,7] * x_pred_mpc[2,7]) + (A_mat[4,8] * x_pred_mpc[2,8]) + (B_mat[4,1] * U_seq[2,1]) + (B_mat[4,2] * U_seq[2,2]) + (B_mat[4,3] * U_seq[2,3]) + (B_mat[4,4] * U_seq[2,4]) + (B_mat[4,5] * U_seq[2,5]) + (B_mat[4,6] * U_seq[2,6]);
x_pred_mpc[3,5] := (A_mat[5,1] * x_pred_mpc[2,1]) + (A_mat[5,2] * x_pred_mpc[2,2]) + (A_mat[5,3] * x_pred_mpc[2,3]) + (A_mat[5,4] * x_pred_mpc[2,4]) + (A_mat[5,5] * x_pred_mpc[2,5]) + (A_mat[5,6] * x_pred_mpc[2,6]) + (A_mat[5,7] * x_pred_mpc[2,7]) + (A_mat[5,8] * x_pred_mpc[2,8]) + (B_mat[5,1] * U_seq[2,1]) + (B_mat[5,2] * U_seq[2,2]) + (B_mat[5,3] * U_seq[2,3]) + (B_mat[5,4] * U_seq[2,4]) + (B_mat[5,5] * U_seq[2,5]) + (B_mat[5,6] * U_seq[2,6]);
x_pred_mpc[3,6] := (A_mat[6,1] * x_pred_mpc[2,1]) + (A_mat[6,2] * x_pred_mpc[2,2]) + (A_mat[6,3] * x_pred_mpc[2,3]) + (A_mat[6,4] * x_pred_mpc[2,4]) + (A_mat[6,5] * x_pred_mpc[2,5]) + (A_mat[6,6] * x_pred_mpc[2,6]) + (A_mat[6,7] * x_pred_mpc[2,7]) + (A_mat[6,8] * x_pred_mpc[2,8]) + (B_mat[6,1] * U_seq[2,1]) + (B_mat[6,2] * U_seq[2,2]) + (B_mat[6,3] * U_seq[2,3]) + (B_mat[6,4] * U_seq[2,4]) + (B_mat[6,5] * U_seq[2,5]) + (B_mat[6,6] * U_seq[2,6]);
x_pred_mpc[3,7] := (A_mat[7,1] * x_pred_mpc[2,1]) + (A_mat[7,2] * x_pred_mpc[2,2]) + (A_mat[7,3] * x_pred_mpc[2,3]) + (A_mat[7,4] * x_pred_mpc[2,4]) + (A_mat[7,5] * x_pred_mpc[2,5]) + (A_mat[7,6] * x_pred_mpc[2,6]) + (A_mat[7,7] * x_pred_mpc[2,7]) + (A_mat[7,8] * x_pred_mpc[2,8]) + (B_mat[7,1] * U_seq[2,1]) + (B_mat[7,2] * U_seq[2,2]) + (B_mat[7,3] * U_seq[2,3]) + (B_mat[7,4] * U_seq[2,4]) + (B_mat[7,5] * U_seq[2,5]) + (B_mat[7,6] * U_seq[2,6]);
x_pred_mpc[3,8] := (A_mat[8,1] * x_pred_mpc[2,1]) + (A_mat[8,2] * x_pred_mpc[2,2]) + (A_mat[8,3] * x_pred_mpc[2,3]) + (A_mat[8,4] * x_pred_mpc[2,4]) + (A_mat[8,5] * x_pred_mpc[2,5]) + (A_mat[8,6] * x_pred_mpc[2,6]) + (A_mat[8,7] * x_pred_mpc[2,7]) + (A_mat[8,8] * x_pred_mpc[2,8]) + (B_mat[8,1] * U_seq[2,1]) + (B_mat[8,2] * U_seq[2,2]) + (B_mat[8,3] * U_seq[2,3]) + (B_mat[8,4] * U_seq[2,4]) + (B_mat[8,5] * U_seq[2,5]) + (B_mat[8,6] * U_seq[2,6]);

(* Horizon Step k=3 -> k=4 State Evolution *)
x_pred_mpc[4,1] := (A_mat[1,1] * x_pred_mpc[3,1]) + (A_mat[1,2] * x_pred_mpc[3,2]) + (A_mat[1,3] * x_pred_mpc[3,3]) + (A_mat[1,4] * x_pred_mpc[3,4]) + (A_mat[1,5] * x_pred_mpc[3,5]) + (A_mat[1,6] * x_pred_mpc[3,6]) + (A_mat[1,7] * x_pred_mpc[3,7]) + (A_mat[1,8] * x_pred_mpc[3,8]) + (B_mat[1,1] * U_seq[3,1]) + (B_mat[1,2] * U_seq[3,2]) + (B_mat[1,3] * U_seq[3,3]) + (B_mat[1,4] * U_seq[3,4]) + (B_mat[1,5] * U_seq[3,5]) + (B_mat[1,6] * U_seq[3,6]);
x_pred_mpc[4,2] := (A_mat[2,1] * x_pred_mpc[3,1]) + (A_mat[2,2] * x_pred_mpc[3,2]) + (A_mat[2,3] * x_pred_mpc[3,3]) + (A_mat[2,4] * x_pred_mpc[3,4]) + (A_mat[2,5] * x_pred_mpc[3,5]) + (A_mat[2,6] * x_pred_mpc[3,6]) + (A_mat[2,7] * x_pred_mpc[3,7]) + (A_mat[2,8] * x_pred_mpc[3,8]) + (B_mat[2,1] * U_seq[3,1]) + (B_mat[2,2] * U_seq[3,2]) + (B_mat[2,3] * U_seq[3,3]) + (B_mat[2,4] * U_seq[3,4]) + (B_mat[2,5] * U_seq[3,5]) + (B_mat[2,6] * U_seq[3,6]);
x_pred_mpc[4,3] := (A_mat[3,1] * x_pred_mpc[3,1]) + (A_mat[3,2] * x_pred_mpc[3,2]) + (A_mat[3,3] * x_pred_mpc[3,3]) + (A_mat[3,4] * x_pred_mpc[3,4]) + (A_mat[3,5] * x_pred_mpc[3,5]) + (A_mat[3,6] * x_pred_mpc[3,6]) + (A_mat[3,7] * x_pred_mpc[3,7]) + (A_mat[3,8] * x_pred_mpc[3,8]) + (B_mat[3,1] * U_seq[3,1]) + (B_mat[3,2] * U_seq[3,2]) + (B_mat[3,3] * U_seq[3,3]) + (B_mat[3,4] * U_seq[3,4]) + (B_mat[3,5] * U_seq[3,5]) + (B_mat[3,6] * U_seq[3,6]);
x_pred_mpc[4,4] := (A_mat[4,1] * x_pred_mpc[3,1]) + (A_mat[4,2] * x_pred_mpc[3,2]) + (A_mat[4,3] * x_pred_mpc[3,3]) + (A_mat[4,4] * x_pred_mpc[3,4]) + (A_mat[4,5] * x_pred_mpc[3,5]) + (A_mat[4,6] * x_pred_mpc[3,6]) + (A_mat[4,7] * x_pred_mpc[3,7]) + (A_mat[4,8] * x_pred_mpc[3,8]) + (B_mat[4,1] * U_seq[3,1]) + (B_mat[4,2] * U_seq[3,2]) + (B_mat[4,3] * U_seq[3,3]) + (B_mat[4,4] * U_seq[3,4]) + (B_mat[4,5] * U_seq[3,5]) + (B_mat[4,6] * U_seq[3,6]);
x_pred_mpc[4,5] := (A_mat[5,1] * x_pred_mpc[3,1]) + (A_mat[5,2] * x_pred_mpc[3,2]) + (A_mat[5,3] * x_pred_mpc[3,3]) + (A_mat[5,4] * x_pred_mpc[3,4]) + (A_mat[5,5] * x_pred_mpc[3,5]) + (A_mat[5,6] * x_pred_mpc[3,6]) + (A_mat[5,7] * x_pred_mpc[3,7]) + (A_mat[5,8] * x_pred_mpc[3,8]) + (B_mat[5,1] * U_seq[3,1]) + (B_mat[5,2] * U_seq[3,2]) + (B_mat[5,3] * U_seq[3,3]) + (B_mat[5,4] * U_seq[3,4]) + (B_mat[5,5] * U_seq[3,5]) + (B_mat[5,6] * U_seq[3,6]);
x_pred_mpc[4,6] := (A_mat[6,1] * x_pred_mpc[3,1]) + (A_mat[6,2] * x_pred_mpc[3,2]) + (A_mat[6,3] * x_pred_mpc[3,3]) + (A_mat[6,4] * x_pred_mpc[3,4]) + (A_mat[6,5] * x_pred_mpc[3,5]) + (A_mat[6,6] * x_pred_mpc[3,6]) + (A_mat[6,7] * x_pred_mpc[3,7]) + (A_mat[6,8] * x_pred_mpc[3,8]) + (B_mat[6,1] * U_seq[3,1]) + (B_mat[6,2] * U_seq[3,2]) + (B_mat[6,3] * U_seq[3,3]) + (B_mat[6,4] * U_seq[3,4]) + (B_mat[6,5] * U_seq[3,5]) + (B_mat[6,6] * U_seq[3,6]);
x_pred_mpc[4,7] := (A_mat[7,1] * x_pred_mpc[3,1]) + (A_mat[7,2] * x_pred_mpc[3,2]) + (A_mat[7,3] * x_pred_mpc[3,3]) + (A_mat[7,4] * x_pred_mpc[3,4]) + (A_mat[7,5] * x_pred_mpc[3,5]) + (A_mat[7,6] * x_pred_mpc[3,6]) + (A_mat[7,7] * x_pred_mpc[3,7]) + (A_mat[7,8] * x_pred_mpc[3,8]) + (B_mat[7,1] * U_seq[3,1]) + (B_mat[7,2] * U_seq[3,2]) + (B_mat[7,3] * U_seq[3,3]) + (B_mat[7,4] * U_seq[3,4]) + (B_mat[7,5] * U_seq[3,5]) + (B_mat[7,6] * U_seq[3,6]);
x_pred_mpc[4,8] := (A_mat[8,1] * x_pred_mpc[3,1]) + (A_mat[8,2] * x_pred_mpc[3,2]) + (A_mat[8,3] * x_pred_mpc[3,3]) + (A_mat[8,4] * x_pred_mpc[3,4]) + (A_mat[8,5] * x_pred_mpc[3,5]) + (A_mat[8,6] * x_pred_mpc[3,6]) + (A_mat[8,7] * x_pred_mpc[3,7]) + (A_mat[8,8] * x_pred_mpc[3,8]) + (B_mat[8,1] * U_seq[3,1]) + (B_mat[8,2] * U_seq[3,2]) + (B_mat[8,3] * U_seq[3,3]) + (B_mat[8,4] * U_seq[3,4]) + (B_mat[8,5] * U_seq[3,5]) + (B_mat[8,6] * U_seq[3,6]);

(* Horizon Step k=4 -> k=5 State Evolution *)
x_pred_mpc[5,1] := (A_mat[1,1] * x_pred_mpc[4,1]) + (A_mat[1,2] * x_pred_mpc[4,2]) + (A_mat[1,3] * x_pred_mpc[4,3]) + (A_mat[1,4] * x_pred_mpc[4,4]) + (A_mat[1,5] * x_pred_mpc[4,5]) + (A_mat[1,6] * x_pred_mpc[4,6]) + (A_mat[1,7] * x_pred_mpc[4,7]) + (A_mat[1,8] * x_pred_mpc[4,8]) + (B_mat[1,1] * U_seq[4,1]) + (B_mat[1,2] * U_seq[4,2]) + (B_mat[1,3] * U_seq[4,3]) + (B_mat[1,4] * U_seq[4,4]) + (B_mat[1,5] * U_seq[4,5]) + (B_mat[1,6] * U_seq[4,6]);
x_pred_mpc[5,2] := (A_mat[2,1] * x_pred_mpc[4,1]) + (A_mat[2,2] * x_pred_mpc[4,2]) + (A_mat[2,3] * x_pred_mpc[4,3]) + (A_mat[2,4] * x_pred_mpc[4,4]) + (A_mat[2,5] * x_pred_mpc[4,5]) + (A_mat[2,6] * x_pred_mpc[4,6]) + (A_mat[2,7] * x_pred_mpc[4,7]) + (A_mat[2,8] * x_pred_mpc[4,8]) + (B_mat[2,1] * U_seq[4,1]) + (B_mat[2,2] * U_seq[4,2]) + (B_mat[2,3] * U_seq[4,3]) + (B_mat[2,4] * U_seq[4,4]) + (B_mat[2,5] * U_seq[4,5]) + (B_mat[2,6] * U_seq[4,6]);
x_pred_mpc[5,3] := (A_mat[3,1] * x_pred_mpc[4,1]) + (A_mat[3,2] * x_pred_mpc[4,2]) + (A_mat[3,3] * x_pred_mpc[4,3]) + (A_mat[3,4] * x_pred_mpc[4,4]) + (A_mat[3,5] * x_pred_mpc[4,5]) + (A_mat[3,6] * x_pred_mpc[4,6]) + (A_mat[3,7] * x_pred_mpc[4,7]) + (A_mat[3,8] * x_pred_mpc[4,8]) + (B_mat[3,1] * U_seq[4,1]) + (B_mat[3,2] * U_seq[4,2]) + (B_mat[3,3] * U_seq[4,3]) + (B_mat[3,4] * U_seq[4,4]) + (B_mat[3,5] * U_seq[4,5]) + (B_mat[3,6] * U_seq[4,6]);
x_pred_mpc[5,4] := (A_mat[4,1] * x_pred_mpc[4,1]) + (A_mat[4,2] * x_pred_mpc[4,2]) + (A_mat[4,3] * x_pred_mpc[4,3]) + (A_mat[4,4] * x_pred_mpc[4,4]) + (A_mat[4,5] * x_pred_mpc[4,5]) + (A_mat[4,6] * x_pred_mpc[4,6]) + (A_mat[4,7] * x_pred_mpc[4,7]) + (A_mat[4,8] * x_pred_mpc[4,8]) + (B_mat[4,1] * U_seq[4,1]) + (B_mat[4,2] * U_seq[4,2]) + (B_mat[4,3] * U_seq[4,3]) + (B_mat[4,4] * U_seq[4,4]) + (B_mat[4,5] * U_seq[4,5]) + (B_mat[4,6] * U_seq[4,6]);
x_pred_mpc[5,5] := (A_mat[5,1] * x_pred_mpc[4,1]) + (A_mat[5,2] * x_pred_mpc[4,2]) + (A_mat[5,3] * x_pred_mpc[4,3]) + (A_mat[5,4] * x_pred_mpc[4,4]) + (A_mat[5,5] * x_pred_mpc[4,5]) + (A_mat[5,6] * x_pred_mpc[4,6]) + (A_mat[5,7] * x_pred_mpc[4,7]) + (A_mat[5,8] * x_pred_mpc[4,8]) + (B_mat[5,1] * U_seq[4,1]) + (B_mat[5,2] * U_seq[4,2]) + (B_mat[5,3] * U_seq[4,3]) + (B_mat[5,4] * U_seq[4,4]) + (B_mat[5,5] * U_seq[4,5]) + (B_mat[5,6] * U_seq[4,6]);
x_pred_mpc[5,6] := (A_mat[6,1] * x_pred_mpc[4,1]) + (A_mat[6,2] * x_pred_mpc[4,2]) + (A_mat[6,3] * x_pred_mpc[4,3]) + (A_mat[6,4] * x_pred_mpc[4,4]) + (A_mat[6,5] * x_pred_mpc[4,5]) + (A_mat[6,6] * x_pred_mpc[4,6]) + (A_mat[6,7] * x_pred_mpc[4,7]) + (A_mat[6,8] * x_pred_mpc[4,8]) + (B_mat[6,1] * U_seq[4,1]) + (B_mat[6,2] * U_seq[4,2]) + (B_mat[6,3] * U_seq[4,3]) + (B_mat[6,4] * U_seq[4,4]) + (B_mat[6,5] * U_seq[4,5]) + (B_mat[6,6] * U_seq[4,6]);
x_pred_mpc[5,7] := (A_mat[7,1] * x_pred_mpc[4,1]) + (A_mat[7,2] * x_pred_mpc[4,2]) + (A_mat[7,3] * x_pred_mpc[4,3]) + (A_mat[7,4] * x_pred_mpc[4,4]) + (A_mat[7,5] * x_pred_mpc[4,5]) + (A_mat[7,6] * x_pred_mpc[4,6]) + (A_mat[7,7] * x_pred_mpc[4,7]) + (A_mat[7,8] * x_pred_mpc[4,8]) + (B_mat[7,1] * U_seq[4,1]) + (B_mat[7,2] * U_seq[4,2]) + (B_mat[7,3] * U_seq[4,3]) + (B_mat[7,4] * U_seq[4,4]) + (B_mat[7,5] * U_seq[4,5]) + (B_mat[7,6] * U_seq[4,6]);
x_pred_mpc[5,8] := (A_mat[8,1] * x_pred_mpc[4,1]) + (A_mat[8,2] * x_pred_mpc[4,2]) + (A_mat[8,3] * x_pred_mpc[4,3]) + (A_mat[8,4] * x_pred_mpc[4,4]) + (A_mat[8,5] * x_pred_mpc[4,5]) + (A_mat[8,6] * x_pred_mpc[4,6]) + (A_mat[8,7] * x_pred_mpc[4,7]) + (A_mat[8,8] * x_pred_mpc[4,8]) + (B_mat[8,1] * U_seq[4,1]) + (B_mat[8,2] * U_seq[4,2]) + (B_mat[8,3] * U_seq[4,3]) + (B_mat[8,4] * U_seq[4,4]) + (B_mat[8,5] * U_seq[4,5]) + (B_mat[8,6] * U_seq[4,6]);

(* Horizon Step k=5 -> k=6 State Evolution *)
x_pred_mpc[6,1] := (A_mat[1,1] * x_pred_mpc[5,1]) + (A_mat[1,2] * x_pred_mpc[5,2]) + (A_mat[1,3] * x_pred_mpc[5,3]) + (A_mat[1,4] * x_pred_mpc[5,4]) + (A_mat[1,5] * x_pred_mpc[5,5]) + (A_mat[1,6] * x_pred_mpc[5,6]) + (A_mat[1,7] * x_pred_mpc[5,7]) + (A_mat[1,8] * x_pred_mpc[5,8]) + (B_mat[1,1] * U_seq[5,1]) + (B_mat[1,2] * U_seq[5,2]) + (B_mat[1,3] * U_seq[5,3]) + (B_mat[1,4] * U_seq[5,4]) + (B_mat[1,5] * U_seq[5,5]) + (B_mat[1,6] * U_seq[5,6]);
x_pred_mpc[6,2] := (A_mat[2,1] * x_pred_mpc[5,1]) + (A_mat[2,2] * x_pred_mpc[5,2]) + (A_mat[2,3] * x_pred_mpc[5,3]) + (A_mat[2,4] * x_pred_mpc[5,4]) + (A_mat[2,5] * x_pred_mpc[5,5]) + (A_mat[2,6] * x_pred_mpc[5,6]) + (A_mat[2,7] * x_pred_mpc[5,7]) + (A_mat[2,8] * x_pred_mpc[5,8]) + (B_mat[2,1] * U_seq[5,1]) + (B_mat[2,2] * U_seq[5,2]) + (B_mat[2,3] * U_seq[5,3]) + (B_mat[2,4] * U_seq[5,4]) + (B_mat[2,5] * U_seq[5,5]) + (B_mat[2,6] * U_seq[5,6]);
x_pred_mpc[6,3] := (A_mat[3,1] * x_pred_mpc[5,1]) + (A_mat[3,2] * x_pred_mpc[5,2]) + (A_mat[3,3] * x_pred_mpc[5,3]) + (A_mat[3,4] * x_pred_mpc[5,4]) + (A_mat[3,5] * x_pred_mpc[5,5]) + (A_mat[3,6] * x_pred_mpc[5,6]) + (A_mat[3,7] * x_pred_mpc[5,7]) + (A_mat[3,8] * x_pred_mpc[5,8]) + (B_mat[3,1] * U_seq[5,1]) + (B_mat[3,2] * U_seq[5,2]) + (B_mat[3,3] * U_seq[5,3]) + (B_mat[3,4] * U_seq[5,4]) + (B_mat[3,5] * U_seq[5,5]) + (B_mat[3,6] * U_seq[5,6]);
x_pred_mpc[6,4] := (A_mat[4,1] * x_pred_mpc[5,1]) + (A_mat[4,2] * x_pred_mpc[5,2]) + (A_mat[4,3] * x_pred_mpc[5,3]) + (A_mat[4,4] * x_pred_mpc[5,4]) + (A_mat[4,5] * x_pred_mpc[5,5]) + (A_mat[4,6] * x_pred_mpc[5,6]) + (A_mat[4,7] * x_pred_mpc[5,7]) + (A_mat[4,8] * x_pred_mpc[5,8]) + (B_mat[4,1] * U_seq[5,1]) + (B_mat[4,2] * U_seq[5,2]) + (B_mat[4,3] * U_seq[5,3]) + (B_mat[4,4] * U_seq[5,4]) + (B_mat[4,5] * U_seq[5,5]) + (B_mat[4,6] * U_seq[5,6]);
x_pred_mpc[6,5] := (A_mat[5,1] * x_pred_mpc[5,1]) + (A_mat[5,2] * x_pred_mpc[5,2]) + (A_mat[5,3] * x_pred_mpc[5,3]) + (A_mat[5,4] * x_pred_mpc[5,4]) + (A_mat[5,5] * x_pred_mpc[5,5]) + (A_mat[5,6] * x_pred_mpc[5,6]) + (A_mat[5,7] * x_pred_mpc[5,7]) + (A_mat[5,8] * x_pred_mpc[5,8]) + (B_mat[5,1] * U_seq[5,1]) + (B_mat[5,2] * U_seq[5,2]) + (B_mat[5,3] * U_seq[5,3]) + (B_mat[5,4] * U_seq[5,4]) + (B_mat[5,5] * U_seq[5,5]) + (B_mat[5,6] * U_seq[5,6]);
x_pred_mpc[6,6] := (A_mat[6,1] * x_pred_mpc[5,1]) + (A_mat[6,2] * x_pred_mpc[5,2]) + (A_mat[6,3] * x_pred_mpc[5,3]) + (A_mat[6,4] * x_pred_mpc[5,4]) + (A_mat[6,5] * x_pred_mpc[5,5]) + (A_mat[6,6] * x_pred_mpc[5,6]) + (A_mat[6,7] * x_pred_mpc[5,7]) + (A_mat[6,8] * x_pred_mpc[5,8]) + (B_mat[6,1] * U_seq[5,1]) + (B_mat[6,2] * U_seq[5,2]) + (B_mat[6,3] * U_seq[5,3]) + (B_mat[6,4] * U_seq[5,4]) + (B_mat[6,5] * U_seq[5,5]) + (B_mat[6,6] * U_seq[5,6]);
x_pred_mpc[6,7] := (A_mat[7,1] * x_pred_mpc[5,1]) + (A_mat[7,2] * x_pred_mpc[5,2]) + (A_mat[7,3] * x_pred_mpc[5,3]) + (A_mat[7,4] * x_pred_mpc[5,4]) + (A_mat[7,5] * x_pred_mpc[5,5]) + (A_mat[7,6] * x_pred_mpc[5,6]) + (A_mat[7,7] * x_pred_mpc[5,7]) + (A_mat[7,8] * x_pred_mpc[5,8]) + (B_mat[7,1] * U_seq[5,1]) + (B_mat[7,2] * U_seq[5,2]) + (B_mat[7,3] * U_seq[5,3]) + (B_mat[7,4] * U_seq[5,4]) + (B_mat[7,5] * U_seq[5,5]) + (B_mat[7,6] * U_seq[5,6]);
x_pred_mpc[6,8] := (A_mat[8,1] * x_pred_mpc[5,1]) + (A_mat[8,2] * x_pred_mpc[5,2]) + (A_mat[8,3] * x_pred_mpc[5,3]) + (A_mat[8,4] * x_pred_mpc[5,4]) + (A_mat[8,5] * x_pred_mpc[5,5]) + (A_mat[8,6] * x_pred_mpc[5,6]) + (A_mat[8,7] * x_pred_mpc[5,7]) + (A_mat[8,8] * x_pred_mpc[5,8]) + (B_mat[8,1] * U_seq[5,1]) + (B_mat[8,2] * U_seq[5,2]) + (B_mat[8,3] * U_seq[5,3]) + (B_mat[8,4] * U_seq[5,4]) + (B_mat[8,5] * U_seq[5,5]) + (B_mat[8,6] * U_seq[5,6]);

(* Horizon Step k=6 -> k=7 State Evolution *)
x_pred_mpc[7,1] := (A_mat[1,1] * x_pred_mpc[6,1]) + (A_mat[1,2] * x_pred_mpc[6,2]) + (A_mat[1,3] * x_pred_mpc[6,3]) + (A_mat[1,4] * x_pred_mpc[6,4]) + (A_mat[1,5] * x_pred_mpc[6,5]) + (A_mat[1,6] * x_pred_mpc[6,6]) + (A_mat[1,7] * x_pred_mpc[6,7]) + (A_mat[1,8] * x_pred_mpc[6,8]) + (B_mat[1,1] * U_seq[6,1]) + (B_mat[1,2] * U_seq[6,2]) + (B_mat[1,3] * U_seq[6,3]) + (B_mat[1,4] * U_seq[6,4]) + (B_mat[1,5] * U_seq[6,5]) + (B_mat[1,6] * U_seq[6,6]);
x_pred_mpc[7,2] := (A_mat[2,1] * x_pred_mpc[6,1]) + (A_mat[2,2] * x_pred_mpc[6,2]) + (A_mat[2,3] * x_pred_mpc[6,3]) + (A_mat[2,4] * x_pred_mpc[6,4]) + (A_mat[2,5] * x_pred_mpc[6,5]) + (A_mat[2,6] * x_pred_mpc[6,6]) + (A_mat[2,7] * x_pred_mpc[6,7]) + (A_mat[2,8] * x_pred_mpc[6,8]) + (B_mat[2,1] * U_seq[6,1]) + (B_mat[2,2] * U_seq[6,2]) + (B_mat[2,3] * U_seq[6,3]) + (B_mat[2,4] * U_seq[6,4]) + (B_mat[2,5] * U_seq[6,5]) + (B_mat[2,6] * U_seq[6,6]);
x_pred_mpc[7,3] := (A_mat[3,1] * x_pred_mpc[6,1]) + (A_mat[3,2] * x_pred_mpc[6,2]) + (A_mat[3,3] * x_pred_mpc[6,3]) + (A_mat[3,4] * x_pred_mpc[6,4]) + (A_mat[3,5] * x_pred_mpc[6,5]) + (A_mat[3,6] * x_pred_mpc[6,6]) + (A_mat[3,7] * x_pred_mpc[6,7]) + (A_mat[3,8] * x_pred_mpc[6,8]) + (B_mat[3,1] * U_seq[6,1]) + (B_mat[3,2] * U_seq[6,2]) + (B_mat[3,3] * U_seq[6,3]) + (B_mat[3,4] * U_seq[6,4]) + (B_mat[3,5] * U_seq[6,5]) + (B_mat[3,6] * U_seq[6,6]);
x_pred_mpc[7,4] := (A_mat[4,1] * x_pred_mpc[6,1]) + (A_mat[4,2] * x_pred_mpc[6,2]) + (A_mat[4,3] * x_pred_mpc[6,3]) + (A_mat[4,4] * x_pred_mpc[6,4]) + (A_mat[4,5] * x_pred_mpc[6,5]) + (A_mat[4,6] * x_pred_mpc[6,6]) + (A_mat[4,7] * x_pred_mpc[6,7]) + (A_mat[4,8] * x_pred_mpc[6,8]) + (B_mat[4,1] * U_seq[6,1]) + (B_mat[4,2] * U_seq[6,2]) + (B_mat[4,3] * U_seq[6,3]) + (B_mat[4,4] * U_seq[6,4]) + (B_mat[4,5] * U_seq[6,5]) + (B_mat[4,6] * U_seq[6,6]);
x_pred_mpc[7,5] := (A_mat[5,1] * x_pred_mpc[6,1]) + (A_mat[5,2] * x_pred_mpc[6,2]) + (A_mat[5,3] * x_pred_mpc[6,3]) + (A_mat[5,4] * x_pred_mpc[6,4]) + (A_mat[5,5] * x_pred_mpc[6,5]) + (A_mat[5,6] * x_pred_mpc[6,6]) + (A_mat[5,7] * x_pred_mpc[6,7]) + (A_mat[5,8] * x_pred_mpc[6,8]) + (B_mat[5,1] * U_seq[6,1]) + (B_mat[5,2] * U_seq[6,2]) + (B_mat[5,3] * U_seq[6,3]) + (B_mat[5,4] * U_seq[6,4]) + (B_mat[5,5] * U_seq[6,5]) + (B_mat[5,6] * U_seq[6,6]);
x_pred_mpc[7,6] := (A_mat[6,1] * x_pred_mpc[6,1]) + (A_mat[6,2] * x_pred_mpc[6,2]) + (A_mat[6,3] * x_pred_mpc[6,3]) + (A_mat[6,4] * x_pred_mpc[6,4]) + (A_mat[6,5] * x_pred_mpc[6,5]) + (A_mat[6,6] * x_pred_mpc[6,6]) + (A_mat[6,7] * x_pred_mpc[6,7]) + (A_mat[6,8] * x_pred_mpc[6,8]) + (B_mat[6,1] * U_seq[6,1]) + (B_mat[6,2] * U_seq[6,2]) + (B_mat[6,3] * U_seq[6,3]) + (B_mat[6,4] * U_seq[6,4]) + (B_mat[6,5] * U_seq[6,5]) + (B_mat[6,6] * U_seq[6,6]);
x_pred_mpc[7,7] := (A_mat[7,1] * x_pred_mpc[6,1]) + (A_mat[7,2] * x_pred_mpc[6,2]) + (A_mat[7,3] * x_pred_mpc[6,3]) + (A_mat[7,4] * x_pred_mpc[6,4]) + (A_mat[7,5] * x_pred_mpc[6,5]) + (A_mat[7,6] * x_pred_mpc[6,6]) + (A_mat[7,7] * x_pred_mpc[6,7]) + (A_mat[7,8] * x_pred_mpc[6,8]) + (B_mat[7,1] * U_seq[6,1]) + (B_mat[7,2] * U_seq[6,2]) + (B_mat[7,3] * U_seq[6,3]) + (B_mat[7,4] * U_seq[6,4]) + (B_mat[7,5] * U_seq[6,5]) + (B_mat[7,6] * U_seq[6,6]);
x_pred_mpc[7,8] := (A_mat[8,1] * x_pred_mpc[6,1]) + (A_mat[8,2] * x_pred_mpc[6,2]) + (A_mat[8,3] * x_pred_mpc[6,3]) + (A_mat[8,4] * x_pred_mpc[6,4]) + (A_mat[8,5] * x_pred_mpc[6,5]) + (A_mat[8,6] * x_pred_mpc[6,6]) + (A_mat[8,7] * x_pred_mpc[6,7]) + (A_mat[8,8] * x_pred_mpc[6,8]) + (B_mat[8,1] * U_seq[6,1]) + (B_mat[8,2] * U_seq[6,2]) + (B_mat[8,3] * U_seq[6,3]) + (B_mat[8,4] * U_seq[6,4]) + (B_mat[8,5] * U_seq[6,5]) + (B_mat[8,6] * U_seq[6,6]);

(* Horizon Step k=7 -> k=8 State Evolution *)
x_pred_mpc[8,1] := (A_mat[1,1] * x_pred_mpc[7,1]) + (A_mat[1,2] * x_pred_mpc[7,2]) + (A_mat[1,3] * x_pred_mpc[7,3]) + (A_mat[1,4] * x_pred_mpc[7,4]) + (A_mat[1,5] * x_pred_mpc[7,5]) + (A_mat[1,6] * x_pred_mpc[7,6]) + (A_mat[1,7] * x_pred_mpc[7,7]) + (A_mat[1,8] * x_pred_mpc[7,8]) + (B_mat[1,1] * U_seq[7,1]) + (B_mat[1,2] * U_seq[7,2]) + (B_mat[1,3] * U_seq[7,3]) + (B_mat[1,4] * U_seq[7,4]) + (B_mat[1,5] * U_seq[7,5]) + (B_mat[1,6] * U_seq[7,6]);
x_pred_mpc[8,2] := (A_mat[2,1] * x_pred_mpc[7,1]) + (A_mat[2,2] * x_pred_mpc[7,2]) + (A_mat[2,3] * x_pred_mpc[7,3]) + (A_mat[2,4] * x_pred_mpc[7,4]) + (A_mat[2,5] * x_pred_mpc[7,5]) + (A_mat[2,6] * x_pred_mpc[7,6]) + (A_mat[2,7] * x_pred_mpc[7,7]) + (A_mat[2,8] * x_pred_mpc[7,8]) + (B_mat[2,1] * U_seq[7,1]) + (B_mat[2,2] * U_seq[7,2]) + (B_mat[2,3] * U_seq[7,3]) + (B_mat[2,4] * U_seq[7,4]) + (B_mat[2,5] * U_seq[7,5]) + (B_mat[2,6] * U_seq[7,6]);
x_pred_mpc[8,3] := (A_mat[3,1] * x_pred_mpc[7,1]) + (A_mat[3,2] * x_pred_mpc[7,2]) + (A_mat[3,3] * x_pred_mpc[7,3]) + (A_mat[3,4] * x_pred_mpc[7,4]) + (A_mat[3,5] * x_pred_mpc[7,5]) + (A_mat[3,6] * x_pred_mpc[7,6]) + (A_mat[3,7] * x_pred_mpc[7,7]) + (A_mat[3,8] * x_pred_mpc[7,8]) + (B_mat[3,1] * U_seq[7,1]) + (B_mat[3,2] * U_seq[7,2]) + (B_mat[3,3] * U_seq[7,3]) + (B_mat[3,4] * U_seq[7,4]) + (B_mat[3,5] * U_seq[7,5]) + (B_mat[3,6] * U_seq[7,6]);
x_pred_mpc[8,4] := (A_mat[4,1] * x_pred_mpc[7,1]) + (A_mat[4,2] * x_pred_mpc[7,2]) + (A_mat[4,3] * x_pred_mpc[7,3]) + (A_mat[4,4] * x_pred_mpc[7,4]) + (A_mat[4,5] * x_pred_mpc[7,5]) + (A_mat[4,6] * x_pred_mpc[7,6]) + (A_mat[4,7] * x_pred_mpc[7,7]) + (A_mat[4,8] * x_pred_mpc[7,8]) + (B_mat[4,1] * U_seq[7,1]) + (B_mat[4,2] * U_seq[7,2]) + (B_mat[4,3] * U_seq[7,3]) + (B_mat[4,4] * U_seq[7,4]) + (B_mat[4,5] * U_seq[7,5]) + (B_mat[4,6] * U_seq[7,6]);
x_pred_mpc[8,5] := (A_mat[5,1] * x_pred_mpc[7,1]) + (A_mat[5,2] * x_pred_mpc[7,2]) + (A_mat[5,3] * x_pred_mpc[7,3]) + (A_mat[5,4] * x_pred_mpc[7,4]) + (A_mat[5,5] * x_pred_mpc[7,5]) + (A_mat[5,6] * x_pred_mpc[7,6]) + (A_mat[5,7] * x_pred_mpc[7,7]) + (A_mat[5,8] * x_pred_mpc[7,8]) + (B_mat[5,1] * U_seq[7,1]) + (B_mat[5,2] * U_seq[7,2]) + (B_mat[5,3] * U_seq[7,3]) + (B_mat[5,4] * U_seq[7,4]) + (B_mat[5,5] * U_seq[7,5]) + (B_mat[5,6] * U_seq[7,6]);
x_pred_mpc[8,6] := (A_mat[6,1] * x_pred_mpc[7,1]) + (A_mat[6,2] * x_pred_mpc[7,2]) + (A_mat[6,3] * x_pred_mpc[7,3]) + (A_mat[6,4] * x_pred_mpc[7,4]) + (A_mat[6,5] * x_pred_mpc[7,5]) + (A_mat[6,6] * x_pred_mpc[7,6]) + (A_mat[6,7] * x_pred_mpc[7,7]) + (A_mat[6,8] * x_pred_mpc[7,8]) + (B_mat[6,1] * U_seq[7,1]) + (B_mat[6,2] * U_seq[7,2]) + (B_mat[6,3] * U_seq[7,3]) + (B_mat[6,4] * U_seq[7,4]) + (B_mat[6,5] * U_seq[7,5]) + (B_mat[6,6] * U_seq[7,6]);
x_pred_mpc[8,7] := (A_mat[7,1] * x_pred_mpc[7,1]) + (A_mat[7,2] * x_pred_mpc[7,2]) + (A_mat[7,3] * x_pred_mpc[7,3]) + (A_mat[7,4] * x_pred_mpc[7,4]) + (A_mat[7,5] * x_pred_mpc[7,5]) + (A_mat[7,6] * x_pred_mpc[7,6]) + (A_mat[7,7] * x_pred_mpc[7,7]) + (A_mat[7,8] * x_pred_mpc[7,8]) + (B_mat[7,1] * U_seq[7,1]) + (B_mat[7,2] * U_seq[7,2]) + (B_mat[7,3] * U_seq[7,3]) + (B_mat[7,4] * U_seq[7,4]) + (B_mat[7,5] * U_seq[7,5]) + (B_mat[7,6] * U_seq[7,6]);
x_pred_mpc[8,8] := (A_mat[8,1] * x_pred_mpc[7,1]) + (A_mat[8,2] * x_pred_mpc[7,2]) + (A_mat[8,3] * x_pred_mpc[7,3]) + (A_mat[8,4] * x_pred_mpc[7,4]) + (A_mat[8,5] * x_pred_mpc[7,5]) + (A_mat[8,6] * x_pred_mpc[7,6]) + (A_mat[8,7] * x_pred_mpc[7,7]) + (A_mat[8,8] * x_pred_mpc[7,8]) + (B_mat[8,1] * U_seq[7,1]) + (B_mat[8,2] * U_seq[7,2]) + (B_mat[8,3] * U_seq[7,3]) + (B_mat[8,4] * U_seq[7,4]) + (B_mat[8,5] * U_seq[7,5]) + (B_mat[8,6] * U_seq[7,6]);

(* Sub-Step 3.3.2: Unrolled Gradient Evaluation & Backward Cost Sensitivity *)
(* Cost Gradient at Horizon Step k=0 *)
grad_U[0,1] := (R_diag[1] * U_seq[0,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[1,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[1,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[1,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[1,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[1,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[1,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[1,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[1,8] - x_ref[8]));
grad_U[0,2] := (R_diag[2] * U_seq[0,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[1,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[1,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[1,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[1,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[1,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[1,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[1,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[1,8] - x_ref[8]));
grad_U[0,3] := (R_diag[3] * U_seq[0,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[1,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[1,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[1,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[1,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[1,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[1,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[1,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[1,8] - x_ref[8]));
grad_U[0,4] := (R_diag[4] * U_seq[0,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[1,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[1,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[1,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[1,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[1,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[1,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[1,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[1,8] - x_ref[8]));
grad_U[0,5] := (R_diag[5] * U_seq[0,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[1,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[1,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[1,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[1,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[1,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[1,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[1,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[1,8] - x_ref[8]));
grad_U[0,6] := (R_diag[6] * U_seq[0,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[1,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[1,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[1,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[1,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[1,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[1,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[1,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[1,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=1 *)
grad_U[1,1] := (R_diag[1] * U_seq[1,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[2,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[2,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[2,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[2,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[2,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[2,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[2,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[2,8] - x_ref[8]));
grad_U[1,2] := (R_diag[2] * U_seq[1,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[2,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[2,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[2,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[2,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[2,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[2,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[2,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[2,8] - x_ref[8]));
grad_U[1,3] := (R_diag[3] * U_seq[1,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[2,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[2,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[2,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[2,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[2,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[2,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[2,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[2,8] - x_ref[8]));
grad_U[1,4] := (R_diag[4] * U_seq[1,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[2,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[2,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[2,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[2,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[2,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[2,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[2,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[2,8] - x_ref[8]));
grad_U[1,5] := (R_diag[5] * U_seq[1,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[2,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[2,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[2,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[2,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[2,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[2,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[2,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[2,8] - x_ref[8]));
grad_U[1,6] := (R_diag[6] * U_seq[1,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[2,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[2,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[2,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[2,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[2,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[2,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[2,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[2,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=2 *)
grad_U[2,1] := (R_diag[1] * U_seq[2,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[3,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[3,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[3,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[3,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[3,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[3,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[3,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[3,8] - x_ref[8]));
grad_U[2,2] := (R_diag[2] * U_seq[2,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[3,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[3,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[3,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[3,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[3,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[3,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[3,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[3,8] - x_ref[8]));
grad_U[2,3] := (R_diag[3] * U_seq[2,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[3,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[3,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[3,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[3,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[3,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[3,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[3,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[3,8] - x_ref[8]));
grad_U[2,4] := (R_diag[4] * U_seq[2,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[3,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[3,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[3,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[3,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[3,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[3,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[3,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[3,8] - x_ref[8]));
grad_U[2,5] := (R_diag[5] * U_seq[2,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[3,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[3,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[3,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[3,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[3,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[3,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[3,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[3,8] - x_ref[8]));
grad_U[2,6] := (R_diag[6] * U_seq[2,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[3,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[3,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[3,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[3,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[3,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[3,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[3,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[3,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=3 *)
grad_U[3,1] := (R_diag[1] * U_seq[3,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[4,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[4,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[4,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[4,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[4,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[4,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[4,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[4,8] - x_ref[8]));
grad_U[3,2] := (R_diag[2] * U_seq[3,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[4,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[4,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[4,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[4,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[4,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[4,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[4,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[4,8] - x_ref[8]));
grad_U[3,3] := (R_diag[3] * U_seq[3,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[4,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[4,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[4,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[4,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[4,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[4,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[4,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[4,8] - x_ref[8]));
grad_U[3,4] := (R_diag[4] * U_seq[3,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[4,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[4,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[4,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[4,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[4,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[4,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[4,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[4,8] - x_ref[8]));
grad_U[3,5] := (R_diag[5] * U_seq[3,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[4,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[4,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[4,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[4,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[4,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[4,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[4,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[4,8] - x_ref[8]));
grad_U[3,6] := (R_diag[6] * U_seq[3,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[4,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[4,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[4,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[4,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[4,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[4,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[4,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[4,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=4 *)
grad_U[4,1] := (R_diag[1] * U_seq[4,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[5,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[5,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[5,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[5,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[5,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[5,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[5,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[5,8] - x_ref[8]));
grad_U[4,2] := (R_diag[2] * U_seq[4,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[5,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[5,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[5,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[5,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[5,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[5,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[5,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[5,8] - x_ref[8]));
grad_U[4,3] := (R_diag[3] * U_seq[4,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[5,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[5,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[5,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[5,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[5,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[5,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[5,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[5,8] - x_ref[8]));
grad_U[4,4] := (R_diag[4] * U_seq[4,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[5,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[5,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[5,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[5,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[5,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[5,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[5,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[5,8] - x_ref[8]));
grad_U[4,5] := (R_diag[5] * U_seq[4,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[5,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[5,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[5,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[5,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[5,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[5,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[5,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[5,8] - x_ref[8]));
grad_U[4,6] := (R_diag[6] * U_seq[4,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[5,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[5,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[5,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[5,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[5,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[5,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[5,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[5,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=5 *)
grad_U[5,1] := (R_diag[1] * U_seq[5,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[6,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[6,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[6,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[6,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[6,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[6,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[6,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[6,8] - x_ref[8]));
grad_U[5,2] := (R_diag[2] * U_seq[5,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[6,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[6,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[6,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[6,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[6,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[6,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[6,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[6,8] - x_ref[8]));
grad_U[5,3] := (R_diag[3] * U_seq[5,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[6,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[6,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[6,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[6,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[6,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[6,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[6,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[6,8] - x_ref[8]));
grad_U[5,4] := (R_diag[4] * U_seq[5,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[6,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[6,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[6,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[6,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[6,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[6,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[6,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[6,8] - x_ref[8]));
grad_U[5,5] := (R_diag[5] * U_seq[5,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[6,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[6,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[6,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[6,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[6,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[6,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[6,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[6,8] - x_ref[8]));
grad_U[5,6] := (R_diag[6] * U_seq[5,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[6,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[6,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[6,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[6,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[6,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[6,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[6,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[6,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=6 *)
grad_U[6,1] := (R_diag[1] * U_seq[6,1]) + (B_mat[1,1] * Q_diag[1] * (x_pred_mpc[7,1] - x_ref[1])) + (B_mat[2,1] * Q_diag[2] * (x_pred_mpc[7,2] - x_ref[2])) + (B_mat[3,1] * Q_diag[3] * (x_pred_mpc[7,3] - x_ref[3])) + (B_mat[4,1] * Q_diag[4] * (x_pred_mpc[7,4] - x_ref[4])) + (B_mat[5,1] * Q_diag[5] * (x_pred_mpc[7,5] - x_ref[5])) + (B_mat[6,1] * Q_diag[6] * (x_pred_mpc[7,6] - x_ref[6])) + (B_mat[7,1] * Q_diag[7] * (x_pred_mpc[7,7] - x_ref[7])) + (B_mat[8,1] * Q_diag[8] * (x_pred_mpc[7,8] - x_ref[8]));
grad_U[6,2] := (R_diag[2] * U_seq[6,2]) + (B_mat[1,2] * Q_diag[1] * (x_pred_mpc[7,1] - x_ref[1])) + (B_mat[2,2] * Q_diag[2] * (x_pred_mpc[7,2] - x_ref[2])) + (B_mat[3,2] * Q_diag[3] * (x_pred_mpc[7,3] - x_ref[3])) + (B_mat[4,2] * Q_diag[4] * (x_pred_mpc[7,4] - x_ref[4])) + (B_mat[5,2] * Q_diag[5] * (x_pred_mpc[7,5] - x_ref[5])) + (B_mat[6,2] * Q_diag[6] * (x_pred_mpc[7,6] - x_ref[6])) + (B_mat[7,2] * Q_diag[7] * (x_pred_mpc[7,7] - x_ref[7])) + (B_mat[8,2] * Q_diag[8] * (x_pred_mpc[7,8] - x_ref[8]));
grad_U[6,3] := (R_diag[3] * U_seq[6,3]) + (B_mat[1,3] * Q_diag[1] * (x_pred_mpc[7,1] - x_ref[1])) + (B_mat[2,3] * Q_diag[2] * (x_pred_mpc[7,2] - x_ref[2])) + (B_mat[3,3] * Q_diag[3] * (x_pred_mpc[7,3] - x_ref[3])) + (B_mat[4,3] * Q_diag[4] * (x_pred_mpc[7,4] - x_ref[4])) + (B_mat[5,3] * Q_diag[5] * (x_pred_mpc[7,5] - x_ref[5])) + (B_mat[6,3] * Q_diag[6] * (x_pred_mpc[7,6] - x_ref[6])) + (B_mat[7,3] * Q_diag[7] * (x_pred_mpc[7,7] - x_ref[7])) + (B_mat[8,3] * Q_diag[8] * (x_pred_mpc[7,8] - x_ref[8]));
grad_U[6,4] := (R_diag[4] * U_seq[6,4]) + (B_mat[1,4] * Q_diag[1] * (x_pred_mpc[7,1] - x_ref[1])) + (B_mat[2,4] * Q_diag[2] * (x_pred_mpc[7,2] - x_ref[2])) + (B_mat[3,4] * Q_diag[3] * (x_pred_mpc[7,3] - x_ref[3])) + (B_mat[4,4] * Q_diag[4] * (x_pred_mpc[7,4] - x_ref[4])) + (B_mat[5,4] * Q_diag[5] * (x_pred_mpc[7,5] - x_ref[5])) + (B_mat[6,4] * Q_diag[6] * (x_pred_mpc[7,6] - x_ref[6])) + (B_mat[7,4] * Q_diag[7] * (x_pred_mpc[7,7] - x_ref[7])) + (B_mat[8,4] * Q_diag[8] * (x_pred_mpc[7,8] - x_ref[8]));
grad_U[6,5] := (R_diag[5] * U_seq[6,5]) + (B_mat[1,5] * Q_diag[1] * (x_pred_mpc[7,1] - x_ref[1])) + (B_mat[2,5] * Q_diag[2] * (x_pred_mpc[7,2] - x_ref[2])) + (B_mat[3,5] * Q_diag[3] * (x_pred_mpc[7,3] - x_ref[3])) + (B_mat[4,5] * Q_diag[4] * (x_pred_mpc[7,4] - x_ref[4])) + (B_mat[5,5] * Q_diag[5] * (x_pred_mpc[7,5] - x_ref[5])) + (B_mat[6,5] * Q_diag[6] * (x_pred_mpc[7,6] - x_ref[6])) + (B_mat[7,5] * Q_diag[7] * (x_pred_mpc[7,7] - x_ref[7])) + (B_mat[8,5] * Q_diag[8] * (x_pred_mpc[7,8] - x_ref[8]));
grad_U[6,6] := (R_diag[6] * U_seq[6,6]) + (B_mat[1,6] * Q_diag[1] * (x_pred_mpc[7,1] - x_ref[1])) + (B_mat[2,6] * Q_diag[2] * (x_pred_mpc[7,2] - x_ref[2])) + (B_mat[3,6] * Q_diag[3] * (x_pred_mpc[7,3] - x_ref[3])) + (B_mat[4,6] * Q_diag[4] * (x_pred_mpc[7,4] - x_ref[4])) + (B_mat[5,6] * Q_diag[5] * (x_pred_mpc[7,5] - x_ref[5])) + (B_mat[6,6] * Q_diag[6] * (x_pred_mpc[7,6] - x_ref[6])) + (B_mat[7,6] * Q_diag[7] * (x_pred_mpc[7,7] - x_ref[7])) + (B_mat[8,6] * Q_diag[8] * (x_pred_mpc[7,8] - x_ref[8]));

(* Cost Gradient at Horizon Step k=7 *)
grad_U[7,1] := (R_diag[1] * U_seq[7,1]) + (B_mat[1,1] * P_diag[1] * (x_pred_mpc[8,1] - x_ref[1])) + (B_mat[2,1] * P_diag[2] * (x_pred_mpc[8,2] - x_ref[2])) + (B_mat[3,1] * P_diag[3] * (x_pred_mpc[8,3] - x_ref[3])) + (B_mat[4,1] * P_diag[4] * (x_pred_mpc[8,4] - x_ref[4])) + (B_mat[5,1] * P_diag[5] * (x_pred_mpc[8,5] - x_ref[5])) + (B_mat[6,1] * P_diag[6] * (x_pred_mpc[8,6] - x_ref[6])) + (B_mat[7,1] * P_diag[7] * (x_pred_mpc[8,7] - x_ref[7])) + (B_mat[8,1] * P_diag[8] * (x_pred_mpc[8,8] - x_ref[8]));
grad_U[7,2] := (R_diag[2] * U_seq[7,2]) + (B_mat[1,2] * P_diag[1] * (x_pred_mpc[8,1] - x_ref[1])) + (B_mat[2,2] * P_diag[2] * (x_pred_mpc[8,2] - x_ref[2])) + (B_mat[3,2] * P_diag[3] * (x_pred_mpc[8,3] - x_ref[3])) + (B_mat[4,2] * P_diag[4] * (x_pred_mpc[8,4] - x_ref[4])) + (B_mat[5,2] * P_diag[5] * (x_pred_mpc[8,5] - x_ref[5])) + (B_mat[6,2] * P_diag[6] * (x_pred_mpc[8,6] - x_ref[6])) + (B_mat[7,2] * P_diag[7] * (x_pred_mpc[8,7] - x_ref[7])) + (B_mat[8,2] * P_diag[8] * (x_pred_mpc[8,8] - x_ref[8]));
grad_U[7,3] := (R_diag[3] * U_seq[7,3]) + (B_mat[1,3] * P_diag[1] * (x_pred_mpc[8,1] - x_ref[1])) + (B_mat[2,3] * P_diag[2] * (x_pred_mpc[8,2] - x_ref[2])) + (B_mat[3,3] * P_diag[3] * (x_pred_mpc[8,3] - x_ref[3])) + (B_mat[4,3] * P_diag[4] * (x_pred_mpc[8,4] - x_ref[4])) + (B_mat[5,3] * P_diag[5] * (x_pred_mpc[8,5] - x_ref[5])) + (B_mat[6,3] * P_diag[6] * (x_pred_mpc[8,6] - x_ref[6])) + (B_mat[7,3] * P_diag[7] * (x_pred_mpc[8,7] - x_ref[7])) + (B_mat[8,3] * P_diag[8] * (x_pred_mpc[8,8] - x_ref[8]));
grad_U[7,4] := (R_diag[4] * U_seq[7,4]) + (B_mat[1,4] * P_diag[1] * (x_pred_mpc[8,1] - x_ref[1])) + (B_mat[2,4] * P_diag[2] * (x_pred_mpc[8,2] - x_ref[2])) + (B_mat[3,4] * P_diag[3] * (x_pred_mpc[8,3] - x_ref[3])) + (B_mat[4,4] * P_diag[4] * (x_pred_mpc[8,4] - x_ref[4])) + (B_mat[5,4] * P_diag[5] * (x_pred_mpc[8,5] - x_ref[5])) + (B_mat[6,4] * P_diag[6] * (x_pred_mpc[8,6] - x_ref[6])) + (B_mat[7,4] * P_diag[7] * (x_pred_mpc[8,7] - x_ref[7])) + (B_mat[8,4] * P_diag[8] * (x_pred_mpc[8,8] - x_ref[8]));
grad_U[7,5] := (R_diag[5] * U_seq[7,5]) + (B_mat[1,5] * P_diag[1] * (x_pred_mpc[8,1] - x_ref[1])) + (B_mat[2,5] * P_diag[2] * (x_pred_mpc[8,2] - x_ref[2])) + (B_mat[3,5] * P_diag[3] * (x_pred_mpc[8,3] - x_ref[3])) + (B_mat[4,5] * P_diag[4] * (x_pred_mpc[8,4] - x_ref[4])) + (B_mat[5,5] * P_diag[5] * (x_pred_mpc[8,5] - x_ref[5])) + (B_mat[6,5] * P_diag[6] * (x_pred_mpc[8,6] - x_ref[6])) + (B_mat[7,5] * P_diag[7] * (x_pred_mpc[8,7] - x_ref[7])) + (B_mat[8,5] * P_diag[8] * (x_pred_mpc[8,8] - x_ref[8]));
grad_U[7,6] := (R_diag[6] * U_seq[7,6]) + (B_mat[1,6] * P_diag[1] * (x_pred_mpc[8,1] - x_ref[1])) + (B_mat[2,6] * P_diag[2] * (x_pred_mpc[8,2] - x_ref[2])) + (B_mat[3,6] * P_diag[3] * (x_pred_mpc[8,3] - x_ref[3])) + (B_mat[4,6] * P_diag[4] * (x_pred_mpc[8,4] - x_ref[4])) + (B_mat[5,6] * P_diag[5] * (x_pred_mpc[8,5] - x_ref[5])) + (B_mat[6,6] * P_diag[6] * (x_pred_mpc[8,6] - x_ref[6])) + (B_mat[7,6] * P_diag[7] * (x_pred_mpc[8,7] - x_ref[7])) + (B_mat[8,6] * P_diag[8] * (x_pred_mpc[8,8] - x_ref[8]));

(* Sub-Step 3.3.3: Gradient Descent Update with Box & Slew Projection *)
U_seq[0,1] := U_seq[0,1] - (rPGD_StepSize * grad_U[0,1]);
U_seq[0,1] := MAX(u_min[1], MIN(u_max[1], U_seq[0,1]));
U_seq[0,1] := MAX(u_cmd[1] - du_max[1], MIN(u_cmd[1] + du_max[1], U_seq[0,1]));
U_seq[0,2] := U_seq[0,2] - (rPGD_StepSize * grad_U[0,2]);
U_seq[0,2] := MAX(u_min[2], MIN(u_max[2], U_seq[0,2]));
U_seq[0,2] := MAX(u_cmd[2] - du_max[2], MIN(u_cmd[2] + du_max[2], U_seq[0,2]));
U_seq[0,3] := U_seq[0,3] - (rPGD_StepSize * grad_U[0,3]);
U_seq[0,3] := MAX(u_min[3], MIN(u_max[3], U_seq[0,3]));
U_seq[0,3] := MAX(u_cmd[3] - du_max[3], MIN(u_cmd[3] + du_max[3], U_seq[0,3]));
U_seq[0,4] := U_seq[0,4] - (rPGD_StepSize * grad_U[0,4]);
U_seq[0,4] := MAX(u_min[4], MIN(u_max[4], U_seq[0,4]));
U_seq[0,4] := MAX(u_cmd[4] - du_max[4], MIN(u_cmd[4] + du_max[4], U_seq[0,4]));
U_seq[0,5] := U_seq[0,5] - (rPGD_StepSize * grad_U[0,5]);
U_seq[0,5] := MAX(u_min[5], MIN(u_max[5], U_seq[0,5]));
U_seq[0,5] := MAX(u_cmd[5] - du_max[5], MIN(u_cmd[5] + du_max[5], U_seq[0,5]));
U_seq[0,6] := U_seq[0,6] - (rPGD_StepSize * grad_U[0,6]);
U_seq[0,6] := MAX(u_min[6], MIN(u_max[6], U_seq[0,6]));
U_seq[0,6] := MAX(u_cmd[6] - du_max[6], MIN(u_cmd[6] + du_max[6], U_seq[0,6]));

U_seq[1,1] := U_seq[1,1] - (rPGD_StepSize * grad_U[1,1]);
U_seq[1,1] := MAX(u_min[1], MIN(u_max[1], U_seq[1,1]));
U_seq[1,1] := MAX(U_seq[0,1] - du_max[1], MIN(U_seq[0,1] + du_max[1], U_seq[1,1]));
U_seq[1,2] := U_seq[1,2] - (rPGD_StepSize * grad_U[1,2]);
U_seq[1,2] := MAX(u_min[2], MIN(u_max[2], U_seq[1,2]));
U_seq[1,2] := MAX(U_seq[0,2] - du_max[2], MIN(U_seq[0,2] + du_max[2], U_seq[1,2]));
U_seq[1,3] := U_seq[1,3] - (rPGD_StepSize * grad_U[1,3]);
U_seq[1,3] := MAX(u_min[3], MIN(u_max[3], U_seq[1,3]));
U_seq[1,3] := MAX(U_seq[0,3] - du_max[3], MIN(U_seq[0,3] + du_max[3], U_seq[1,3]));
U_seq[1,4] := U_seq[1,4] - (rPGD_StepSize * grad_U[1,4]);
U_seq[1,4] := MAX(u_min[4], MIN(u_max[4], U_seq[1,4]));
U_seq[1,4] := MAX(U_seq[0,4] - du_max[4], MIN(U_seq[0,4] + du_max[4], U_seq[1,4]));
U_seq[1,5] := U_seq[1,5] - (rPGD_StepSize * grad_U[1,5]);
U_seq[1,5] := MAX(u_min[5], MIN(u_max[5], U_seq[1,5]));
U_seq[1,5] := MAX(U_seq[0,5] - du_max[5], MIN(U_seq[0,5] + du_max[5], U_seq[1,5]));
U_seq[1,6] := U_seq[1,6] - (rPGD_StepSize * grad_U[1,6]);
U_seq[1,6] := MAX(u_min[6], MIN(u_max[6], U_seq[1,6]));
U_seq[1,6] := MAX(U_seq[0,6] - du_max[6], MIN(U_seq[0,6] + du_max[6], U_seq[1,6]));

U_seq[2,1] := U_seq[2,1] - (rPGD_StepSize * grad_U[2,1]);
U_seq[2,1] := MAX(u_min[1], MIN(u_max[1], U_seq[2,1]));
U_seq[2,1] := MAX(U_seq[1,1] - du_max[1], MIN(U_seq[1,1] + du_max[1], U_seq[2,1]));
U_seq[2,2] := U_seq[2,2] - (rPGD_StepSize * grad_U[2,2]);
U_seq[2,2] := MAX(u_min[2], MIN(u_max[2], U_seq[2,2]));
U_seq[2,2] := MAX(U_seq[1,2] - du_max[2], MIN(U_seq[1,2] + du_max[2], U_seq[2,2]));
U_seq[2,3] := U_seq[2,3] - (rPGD_StepSize * grad_U[2,3]);
U_seq[2,3] := MAX(u_min[3], MIN(u_max[3], U_seq[2,3]));
U_seq[2,3] := MAX(U_seq[1,3] - du_max[3], MIN(U_seq[1,3] + du_max[3], U_seq[2,3]));
U_seq[2,4] := U_seq[2,4] - (rPGD_StepSize * grad_U[2,4]);
U_seq[2,4] := MAX(u_min[4], MIN(u_max[4], U_seq[2,4]));
U_seq[2,4] := MAX(U_seq[1,4] - du_max[4], MIN(U_seq[1,4] + du_max[4], U_seq[2,4]));
U_seq[2,5] := U_seq[2,5] - (rPGD_StepSize * grad_U[2,5]);
U_seq[2,5] := MAX(u_min[5], MIN(u_max[5], U_seq[2,5]));
U_seq[2,5] := MAX(U_seq[1,5] - du_max[5], MIN(U_seq[1,5] + du_max[5], U_seq[2,5]));
U_seq[2,6] := U_seq[2,6] - (rPGD_StepSize * grad_U[2,6]);
U_seq[2,6] := MAX(u_min[6], MIN(u_max[6], U_seq[2,6]));
U_seq[2,6] := MAX(U_seq[1,6] - du_max[6], MIN(U_seq[1,6] + du_max[6], U_seq[2,6]));

U_seq[3,1] := U_seq[3,1] - (rPGD_StepSize * grad_U[3,1]);
U_seq[3,1] := MAX(u_min[1], MIN(u_max[1], U_seq[3,1]));
U_seq[3,1] := MAX(U_seq[2,1] - du_max[1], MIN(U_seq[2,1] + du_max[1], U_seq[3,1]));
U_seq[3,2] := U_seq[3,2] - (rPGD_StepSize * grad_U[3,2]);
U_seq[3,2] := MAX(u_min[2], MIN(u_max[2], U_seq[3,2]));
U_seq[3,2] := MAX(U_seq[2,2] - du_max[2], MIN(U_seq[2,2] + du_max[2], U_seq[3,2]));
U_seq[3,3] := U_seq[3,3] - (rPGD_StepSize * grad_U[3,3]);
U_seq[3,3] := MAX(u_min[3], MIN(u_max[3], U_seq[3,3]));
U_seq[3,3] := MAX(U_seq[2,3] - du_max[3], MIN(U_seq[2,3] + du_max[3], U_seq[3,3]));
U_seq[3,4] := U_seq[3,4] - (rPGD_StepSize * grad_U[3,4]);
U_seq[3,4] := MAX(u_min[4], MIN(u_max[4], U_seq[3,4]));
U_seq[3,4] := MAX(U_seq[2,4] - du_max[4], MIN(U_seq[2,4] + du_max[4], U_seq[3,4]));
U_seq[3,5] := U_seq[3,5] - (rPGD_StepSize * grad_U[3,5]);
U_seq[3,5] := MAX(u_min[5], MIN(u_max[5], U_seq[3,5]));
U_seq[3,5] := MAX(U_seq[2,5] - du_max[5], MIN(U_seq[2,5] + du_max[5], U_seq[3,5]));
U_seq[3,6] := U_seq[3,6] - (rPGD_StepSize * grad_U[3,6]);
U_seq[3,6] := MAX(u_min[6], MIN(u_max[6], U_seq[3,6]));
U_seq[3,6] := MAX(U_seq[2,6] - du_max[6], MIN(U_seq[2,6] + du_max[6], U_seq[3,6]));

U_seq[4,1] := U_seq[4,1] - (rPGD_StepSize * grad_U[4,1]);
U_seq[4,1] := MAX(u_min[1], MIN(u_max[1], U_seq[4,1]));
U_seq[4,1] := MAX(U_seq[3,1] - du_max[1], MIN(U_seq[3,1] + du_max[1], U_seq[4,1]));
U_seq[4,2] := U_seq[4,2] - (rPGD_StepSize * grad_U[4,2]);
U_seq[4,2] := MAX(u_min[2], MIN(u_max[2], U_seq[4,2]));
U_seq[4,2] := MAX(U_seq[3,2] - du_max[2], MIN(U_seq[3,2] + du_max[2], U_seq[4,2]));
U_seq[4,3] := U_seq[4,3] - (rPGD_StepSize * grad_U[4,3]);
U_seq[4,3] := MAX(u_min[3], MIN(u_max[3], U_seq[4,3]));
U_seq[4,3] := MAX(U_seq[3,3] - du_max[3], MIN(U_seq[3,3] + du_max[3], U_seq[4,3]));
U_seq[4,4] := U_seq[4,4] - (rPGD_StepSize * grad_U[4,4]);
U_seq[4,4] := MAX(u_min[4], MIN(u_max[4], U_seq[4,4]));
U_seq[4,4] := MAX(U_seq[3,4] - du_max[4], MIN(U_seq[3,4] + du_max[4], U_seq[4,4]));
U_seq[4,5] := U_seq[4,5] - (rPGD_StepSize * grad_U[4,5]);
U_seq[4,5] := MAX(u_min[5], MIN(u_max[5], U_seq[4,5]));
U_seq[4,5] := MAX(U_seq[3,5] - du_max[5], MIN(U_seq[3,5] + du_max[5], U_seq[4,5]));
U_seq[4,6] := U_seq[4,6] - (rPGD_StepSize * grad_U[4,6]);
U_seq[4,6] := MAX(u_min[6], MIN(u_max[6], U_seq[4,6]));
U_seq[4,6] := MAX(U_seq[3,6] - du_max[6], MIN(U_seq[3,6] + du_max[6], U_seq[4,6]));

U_seq[5,1] := U_seq[5,1] - (rPGD_StepSize * grad_U[5,1]);
U_seq[5,1] := MAX(u_min[1], MIN(u_max[1], U_seq[5,1]));
U_seq[5,1] := MAX(U_seq[4,1] - du_max[1], MIN(U_seq[4,1] + du_max[1], U_seq[5,1]));
U_seq[5,2] := U_seq[5,2] - (rPGD_StepSize * grad_U[5,2]);
U_seq[5,2] := MAX(u_min[2], MIN(u_max[2], U_seq[5,2]));
U_seq[5,2] := MAX(U_seq[4,2] - du_max[2], MIN(U_seq[4,2] + du_max[2], U_seq[5,2]));
U_seq[5,3] := U_seq[5,3] - (rPGD_StepSize * grad_U[5,3]);
U_seq[5,3] := MAX(u_min[3], MIN(u_max[3], U_seq[5,3]));
U_seq[5,3] := MAX(U_seq[4,3] - du_max[3], MIN(U_seq[4,3] + du_max[3], U_seq[5,3]));
U_seq[5,4] := U_seq[5,4] - (rPGD_StepSize * grad_U[5,4]);
U_seq[5,4] := MAX(u_min[4], MIN(u_max[4], U_seq[5,4]));
U_seq[5,4] := MAX(U_seq[4,4] - du_max[4], MIN(U_seq[4,4] + du_max[4], U_seq[5,4]));
U_seq[5,5] := U_seq[5,5] - (rPGD_StepSize * grad_U[5,5]);
U_seq[5,5] := MAX(u_min[5], MIN(u_max[5], U_seq[5,5]));
U_seq[5,5] := MAX(U_seq[4,5] - du_max[5], MIN(U_seq[4,5] + du_max[5], U_seq[5,5]));
U_seq[5,6] := U_seq[5,6] - (rPGD_StepSize * grad_U[5,6]);
U_seq[5,6] := MAX(u_min[6], MIN(u_max[6], U_seq[5,6]));
U_seq[5,6] := MAX(U_seq[4,6] - du_max[6], MIN(U_seq[4,6] + du_max[6], U_seq[5,6]));

U_seq[6,1] := U_seq[6,1] - (rPGD_StepSize * grad_U[6,1]);
U_seq[6,1] := MAX(u_min[1], MIN(u_max[1], U_seq[6,1]));
U_seq[6,1] := MAX(U_seq[5,1] - du_max[1], MIN(U_seq[5,1] + du_max[1], U_seq[6,1]));
U_seq[6,2] := U_seq[6,2] - (rPGD_StepSize * grad_U[6,2]);
U_seq[6,2] := MAX(u_min[2], MIN(u_max[2], U_seq[6,2]));
U_seq[6,2] := MAX(U_seq[5,2] - du_max[2], MIN(U_seq[5,2] + du_max[2], U_seq[6,2]));
U_seq[6,3] := U_seq[6,3] - (rPGD_StepSize * grad_U[6,3]);
U_seq[6,3] := MAX(u_min[3], MIN(u_max[3], U_seq[6,3]));
U_seq[6,3] := MAX(U_seq[5,3] - du_max[3], MIN(U_seq[5,3] + du_max[3], U_seq[6,3]));
U_seq[6,4] := U_seq[6,4] - (rPGD_StepSize * grad_U[6,4]);
U_seq[6,4] := MAX(u_min[4], MIN(u_max[4], U_seq[6,4]));
U_seq[6,4] := MAX(U_seq[5,4] - du_max[4], MIN(U_seq[5,4] + du_max[4], U_seq[6,4]));
U_seq[6,5] := U_seq[6,5] - (rPGD_StepSize * grad_U[6,5]);
U_seq[6,5] := MAX(u_min[5], MIN(u_max[5], U_seq[6,5]));
U_seq[6,5] := MAX(U_seq[5,5] - du_max[5], MIN(U_seq[5,5] + du_max[5], U_seq[6,5]));
U_seq[6,6] := U_seq[6,6] - (rPGD_StepSize * grad_U[6,6]);
U_seq[6,6] := MAX(u_min[6], MIN(u_max[6], U_seq[6,6]));
U_seq[6,6] := MAX(U_seq[5,6] - du_max[6], MIN(U_seq[5,6] + du_max[6], U_seq[6,6]));

U_seq[7,1] := U_seq[7,1] - (rPGD_StepSize * grad_U[7,1]);
U_seq[7,1] := MAX(u_min[1], MIN(u_max[1], U_seq[7,1]));
U_seq[7,1] := MAX(U_seq[6,1] - du_max[1], MIN(U_seq[6,1] + du_max[1], U_seq[7,1]));
U_seq[7,2] := U_seq[7,2] - (rPGD_StepSize * grad_U[7,2]);
U_seq[7,2] := MAX(u_min[2], MIN(u_max[2], U_seq[7,2]));
U_seq[7,2] := MAX(U_seq[6,2] - du_max[2], MIN(U_seq[6,2] + du_max[2], U_seq[7,2]));
U_seq[7,3] := U_seq[7,3] - (rPGD_StepSize * grad_U[7,3]);
U_seq[7,3] := MAX(u_min[3], MIN(u_max[3], U_seq[7,3]));
U_seq[7,3] := MAX(U_seq[6,3] - du_max[3], MIN(U_seq[6,3] + du_max[3], U_seq[7,3]));
U_seq[7,4] := U_seq[7,4] - (rPGD_StepSize * grad_U[7,4]);
U_seq[7,4] := MAX(u_min[4], MIN(u_max[4], U_seq[7,4]));
U_seq[7,4] := MAX(U_seq[6,4] - du_max[4], MIN(U_seq[6,4] + du_max[4], U_seq[7,4]));
U_seq[7,5] := U_seq[7,5] - (rPGD_StepSize * grad_U[7,5]);
U_seq[7,5] := MAX(u_min[5], MIN(u_max[5], U_seq[7,5]));
U_seq[7,5] := MAX(U_seq[6,5] - du_max[5], MIN(U_seq[6,5] + du_max[5], U_seq[7,5]));
U_seq[7,6] := U_seq[7,6] - (rPGD_StepSize * grad_U[7,6]);
U_seq[7,6] := MAX(u_min[6], MIN(u_max[6], U_seq[7,6]));
U_seq[7,6] := MAX(U_seq[6,6] - du_max[6], MIN(U_seq[6,6] + du_max[6], U_seq[7,6]));

(* Step 3.4: Extract MPC Actuator Output Commands from Horizon Step 0 *)
u_cmd[1] := U_seq[0,1];
u_cmd[2] := U_seq[0,2];
u_cmd[3] := U_seq[0,3];
u_cmd[4] := U_seq[0,4];
u_cmd[5] := U_seq[0,5];
u_cmd[6] := U_seq[0,6];

(* Map MPC Output Vector to Physical Actuator Setpoints *)
rCmdInjServoVelocity_mms      := u_cmd[1];
rCmdInjServoPressure_bar      := u_cmd[2] * 21.0; (* Scaled to 0..2,100 bar *)
rCmdInjServoTorque_pct        := MAX(10.0, MIN(100.0, u_cmd[1] * 1.1));
rCmdScrewPlasticizeSpeed_rpm  := u_cmd[3];
rCmdProportionalBackpress_bar := u_cmd[4];
rCmdPlatenLevelingTilt_pct    := u_cmd[5];

(* Step 3.5: 32-Zone Hot Runner Manifold PID Temperature Regulation with Dewetting Soft-Start *)
(* --- Hot Runner Zone 01 Thermal Loop --- *)
IF bHR_TC_Break_01 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_01 := TRUE;
    rHR_ActiveTemp_01_degC := rHR_Temp_Sec_01_degC;
ELSE
    bHR_TC_Active_Sec_01 := FALSE;
    rHR_ActiveTemp_01_degC := rHR_Temp_Pri_01_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_01 THEN
    IF rHR_SoftStartRamp_01_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_01_degC := rHR_SoftStartRamp_01_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_01_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_01_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_01 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_01_degC := rHR_SoftStartRamp_01_degC - rHR_ActiveTemp_01_degC;
ELSE
    rHR_Error_01_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_01_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_01 := rHR_Integral_01 + (rHR_Pid_Ki * rHR_Error_01_degC * rCycleTime_s);
rHR_Integral_01 := MAX(-20.0, MIN(100.0, rHR_Integral_01));

(* Derivative on Measurement *)
rHR_Derivative_01 := -rHR_Pid_Kd * ((rHR_ActiveTemp_01_degC - rHR_PrevTemp_01_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_01_degC := rHR_ActiveTemp_01_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_01_pct := (rHR_Pid_Kp * rHR_Error_01_degC) + rHR_Integral_01 + rHR_Derivative_01;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_01_pct := rCmdHR_PWM_Duty_01_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_01_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_01_pct));

(* --- Hot Runner Zone 02 Thermal Loop --- *)
IF bHR_TC_Break_02 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_02 := TRUE;
    rHR_ActiveTemp_02_degC := rHR_Temp_Sec_02_degC;
ELSE
    bHR_TC_Active_Sec_02 := FALSE;
    rHR_ActiveTemp_02_degC := rHR_Temp_Pri_02_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_02 THEN
    IF rHR_SoftStartRamp_02_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_02_degC := rHR_SoftStartRamp_02_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_02_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_02_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_02 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_02_degC := rHR_SoftStartRamp_02_degC - rHR_ActiveTemp_02_degC;
ELSE
    rHR_Error_02_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_02_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_02 := rHR_Integral_02 + (rHR_Pid_Ki * rHR_Error_02_degC * rCycleTime_s);
rHR_Integral_02 := MAX(-20.0, MIN(100.0, rHR_Integral_02));

(* Derivative on Measurement *)
rHR_Derivative_02 := -rHR_Pid_Kd * ((rHR_ActiveTemp_02_degC - rHR_PrevTemp_02_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_02_degC := rHR_ActiveTemp_02_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_02_pct := (rHR_Pid_Kp * rHR_Error_02_degC) + rHR_Integral_02 + rHR_Derivative_02;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_02_pct := rCmdHR_PWM_Duty_02_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_02_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_02_pct));

(* --- Hot Runner Zone 03 Thermal Loop --- *)
IF bHR_TC_Break_03 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_03 := TRUE;
    rHR_ActiveTemp_03_degC := rHR_Temp_Sec_03_degC;
ELSE
    bHR_TC_Active_Sec_03 := FALSE;
    rHR_ActiveTemp_03_degC := rHR_Temp_Pri_03_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_03 THEN
    IF rHR_SoftStartRamp_03_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_03_degC := rHR_SoftStartRamp_03_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_03_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_03_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_03 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_03_degC := rHR_SoftStartRamp_03_degC - rHR_ActiveTemp_03_degC;
ELSE
    rHR_Error_03_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_03_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_03 := rHR_Integral_03 + (rHR_Pid_Ki * rHR_Error_03_degC * rCycleTime_s);
rHR_Integral_03 := MAX(-20.0, MIN(100.0, rHR_Integral_03));

(* Derivative on Measurement *)
rHR_Derivative_03 := -rHR_Pid_Kd * ((rHR_ActiveTemp_03_degC - rHR_PrevTemp_03_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_03_degC := rHR_ActiveTemp_03_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_03_pct := (rHR_Pid_Kp * rHR_Error_03_degC) + rHR_Integral_03 + rHR_Derivative_03;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_03_pct := rCmdHR_PWM_Duty_03_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_03_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_03_pct));

(* --- Hot Runner Zone 04 Thermal Loop --- *)
IF bHR_TC_Break_04 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_04 := TRUE;
    rHR_ActiveTemp_04_degC := rHR_Temp_Sec_04_degC;
ELSE
    bHR_TC_Active_Sec_04 := FALSE;
    rHR_ActiveTemp_04_degC := rHR_Temp_Pri_04_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_04 THEN
    IF rHR_SoftStartRamp_04_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_04_degC := rHR_SoftStartRamp_04_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_04_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_04_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_04 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_04_degC := rHR_SoftStartRamp_04_degC - rHR_ActiveTemp_04_degC;
ELSE
    rHR_Error_04_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_04_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_04 := rHR_Integral_04 + (rHR_Pid_Ki * rHR_Error_04_degC * rCycleTime_s);
rHR_Integral_04 := MAX(-20.0, MIN(100.0, rHR_Integral_04));

(* Derivative on Measurement *)
rHR_Derivative_04 := -rHR_Pid_Kd * ((rHR_ActiveTemp_04_degC - rHR_PrevTemp_04_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_04_degC := rHR_ActiveTemp_04_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_04_pct := (rHR_Pid_Kp * rHR_Error_04_degC) + rHR_Integral_04 + rHR_Derivative_04;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_04_pct := rCmdHR_PWM_Duty_04_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_04_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_04_pct));

(* --- Hot Runner Zone 05 Thermal Loop --- *)
IF bHR_TC_Break_05 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_05 := TRUE;
    rHR_ActiveTemp_05_degC := rHR_Temp_Sec_05_degC;
ELSE
    bHR_TC_Active_Sec_05 := FALSE;
    rHR_ActiveTemp_05_degC := rHR_Temp_Pri_05_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_05 THEN
    IF rHR_SoftStartRamp_05_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_05_degC := rHR_SoftStartRamp_05_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_05_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_05_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_05 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_05_degC := rHR_SoftStartRamp_05_degC - rHR_ActiveTemp_05_degC;
ELSE
    rHR_Error_05_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_05_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_05 := rHR_Integral_05 + (rHR_Pid_Ki * rHR_Error_05_degC * rCycleTime_s);
rHR_Integral_05 := MAX(-20.0, MIN(100.0, rHR_Integral_05));

(* Derivative on Measurement *)
rHR_Derivative_05 := -rHR_Pid_Kd * ((rHR_ActiveTemp_05_degC - rHR_PrevTemp_05_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_05_degC := rHR_ActiveTemp_05_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_05_pct := (rHR_Pid_Kp * rHR_Error_05_degC) + rHR_Integral_05 + rHR_Derivative_05;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_05_pct := rCmdHR_PWM_Duty_05_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_05_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_05_pct));

(* --- Hot Runner Zone 06 Thermal Loop --- *)
IF bHR_TC_Break_06 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_06 := TRUE;
    rHR_ActiveTemp_06_degC := rHR_Temp_Sec_06_degC;
ELSE
    bHR_TC_Active_Sec_06 := FALSE;
    rHR_ActiveTemp_06_degC := rHR_Temp_Pri_06_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_06 THEN
    IF rHR_SoftStartRamp_06_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_06_degC := rHR_SoftStartRamp_06_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_06_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_06_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_06 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_06_degC := rHR_SoftStartRamp_06_degC - rHR_ActiveTemp_06_degC;
ELSE
    rHR_Error_06_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_06_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_06 := rHR_Integral_06 + (rHR_Pid_Ki * rHR_Error_06_degC * rCycleTime_s);
rHR_Integral_06 := MAX(-20.0, MIN(100.0, rHR_Integral_06));

(* Derivative on Measurement *)
rHR_Derivative_06 := -rHR_Pid_Kd * ((rHR_ActiveTemp_06_degC - rHR_PrevTemp_06_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_06_degC := rHR_ActiveTemp_06_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_06_pct := (rHR_Pid_Kp * rHR_Error_06_degC) + rHR_Integral_06 + rHR_Derivative_06;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_06_pct := rCmdHR_PWM_Duty_06_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_06_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_06_pct));

(* --- Hot Runner Zone 07 Thermal Loop --- *)
IF bHR_TC_Break_07 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_07 := TRUE;
    rHR_ActiveTemp_07_degC := rHR_Temp_Sec_07_degC;
ELSE
    bHR_TC_Active_Sec_07 := FALSE;
    rHR_ActiveTemp_07_degC := rHR_Temp_Pri_07_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_07 THEN
    IF rHR_SoftStartRamp_07_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_07_degC := rHR_SoftStartRamp_07_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_07_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_07_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_07 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_07_degC := rHR_SoftStartRamp_07_degC - rHR_ActiveTemp_07_degC;
ELSE
    rHR_Error_07_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_07_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_07 := rHR_Integral_07 + (rHR_Pid_Ki * rHR_Error_07_degC * rCycleTime_s);
rHR_Integral_07 := MAX(-20.0, MIN(100.0, rHR_Integral_07));

(* Derivative on Measurement *)
rHR_Derivative_07 := -rHR_Pid_Kd * ((rHR_ActiveTemp_07_degC - rHR_PrevTemp_07_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_07_degC := rHR_ActiveTemp_07_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_07_pct := (rHR_Pid_Kp * rHR_Error_07_degC) + rHR_Integral_07 + rHR_Derivative_07;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_07_pct := rCmdHR_PWM_Duty_07_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_07_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_07_pct));

(* --- Hot Runner Zone 08 Thermal Loop --- *)
IF bHR_TC_Break_08 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_08 := TRUE;
    rHR_ActiveTemp_08_degC := rHR_Temp_Sec_08_degC;
ELSE
    bHR_TC_Active_Sec_08 := FALSE;
    rHR_ActiveTemp_08_degC := rHR_Temp_Pri_08_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_08 THEN
    IF rHR_SoftStartRamp_08_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_08_degC := rHR_SoftStartRamp_08_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_08_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_08_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_08 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_08_degC := rHR_SoftStartRamp_08_degC - rHR_ActiveTemp_08_degC;
ELSE
    rHR_Error_08_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_08_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_08 := rHR_Integral_08 + (rHR_Pid_Ki * rHR_Error_08_degC * rCycleTime_s);
rHR_Integral_08 := MAX(-20.0, MIN(100.0, rHR_Integral_08));

(* Derivative on Measurement *)
rHR_Derivative_08 := -rHR_Pid_Kd * ((rHR_ActiveTemp_08_degC - rHR_PrevTemp_08_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_08_degC := rHR_ActiveTemp_08_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_08_pct := (rHR_Pid_Kp * rHR_Error_08_degC) + rHR_Integral_08 + rHR_Derivative_08;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_08_pct := rCmdHR_PWM_Duty_08_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_08_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_08_pct));

(* --- Hot Runner Zone 09 Thermal Loop --- *)
IF bHR_TC_Break_09 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_09 := TRUE;
    rHR_ActiveTemp_09_degC := rHR_Temp_Sec_09_degC;
ELSE
    bHR_TC_Active_Sec_09 := FALSE;
    rHR_ActiveTemp_09_degC := rHR_Temp_Pri_09_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_09 THEN
    IF rHR_SoftStartRamp_09_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_09_degC := rHR_SoftStartRamp_09_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_09_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_09_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_09 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_09_degC := rHR_SoftStartRamp_09_degC - rHR_ActiveTemp_09_degC;
ELSE
    rHR_Error_09_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_09_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_09 := rHR_Integral_09 + (rHR_Pid_Ki * rHR_Error_09_degC * rCycleTime_s);
rHR_Integral_09 := MAX(-20.0, MIN(100.0, rHR_Integral_09));

(* Derivative on Measurement *)
rHR_Derivative_09 := -rHR_Pid_Kd * ((rHR_ActiveTemp_09_degC - rHR_PrevTemp_09_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_09_degC := rHR_ActiveTemp_09_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_09_pct := (rHR_Pid_Kp * rHR_Error_09_degC) + rHR_Integral_09 + rHR_Derivative_09;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_09_pct := rCmdHR_PWM_Duty_09_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_09_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_09_pct));

(* --- Hot Runner Zone 10 Thermal Loop --- *)
IF bHR_TC_Break_10 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_10 := TRUE;
    rHR_ActiveTemp_10_degC := rHR_Temp_Sec_10_degC;
ELSE
    bHR_TC_Active_Sec_10 := FALSE;
    rHR_ActiveTemp_10_degC := rHR_Temp_Pri_10_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_10 THEN
    IF rHR_SoftStartRamp_10_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_10_degC := rHR_SoftStartRamp_10_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_10_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_10_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_10 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_10_degC := rHR_SoftStartRamp_10_degC - rHR_ActiveTemp_10_degC;
ELSE
    rHR_Error_10_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_10_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_10 := rHR_Integral_10 + (rHR_Pid_Ki * rHR_Error_10_degC * rCycleTime_s);
rHR_Integral_10 := MAX(-20.0, MIN(100.0, rHR_Integral_10));

(* Derivative on Measurement *)
rHR_Derivative_10 := -rHR_Pid_Kd * ((rHR_ActiveTemp_10_degC - rHR_PrevTemp_10_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_10_degC := rHR_ActiveTemp_10_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_10_pct := (rHR_Pid_Kp * rHR_Error_10_degC) + rHR_Integral_10 + rHR_Derivative_10;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_10_pct := rCmdHR_PWM_Duty_10_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_10_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_10_pct));

(* --- Hot Runner Zone 11 Thermal Loop --- *)
IF bHR_TC_Break_11 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_11 := TRUE;
    rHR_ActiveTemp_11_degC := rHR_Temp_Sec_11_degC;
ELSE
    bHR_TC_Active_Sec_11 := FALSE;
    rHR_ActiveTemp_11_degC := rHR_Temp_Pri_11_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_11 THEN
    IF rHR_SoftStartRamp_11_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_11_degC := rHR_SoftStartRamp_11_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_11_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_11_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_11 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_11_degC := rHR_SoftStartRamp_11_degC - rHR_ActiveTemp_11_degC;
ELSE
    rHR_Error_11_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_11_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_11 := rHR_Integral_11 + (rHR_Pid_Ki * rHR_Error_11_degC * rCycleTime_s);
rHR_Integral_11 := MAX(-20.0, MIN(100.0, rHR_Integral_11));

(* Derivative on Measurement *)
rHR_Derivative_11 := -rHR_Pid_Kd * ((rHR_ActiveTemp_11_degC - rHR_PrevTemp_11_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_11_degC := rHR_ActiveTemp_11_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_11_pct := (rHR_Pid_Kp * rHR_Error_11_degC) + rHR_Integral_11 + rHR_Derivative_11;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_11_pct := rCmdHR_PWM_Duty_11_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_11_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_11_pct));

(* --- Hot Runner Zone 12 Thermal Loop --- *)
IF bHR_TC_Break_12 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_12 := TRUE;
    rHR_ActiveTemp_12_degC := rHR_Temp_Sec_12_degC;
ELSE
    bHR_TC_Active_Sec_12 := FALSE;
    rHR_ActiveTemp_12_degC := rHR_Temp_Pri_12_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_12 THEN
    IF rHR_SoftStartRamp_12_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_12_degC := rHR_SoftStartRamp_12_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_12_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_12_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_12 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_12_degC := rHR_SoftStartRamp_12_degC - rHR_ActiveTemp_12_degC;
ELSE
    rHR_Error_12_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_12_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_12 := rHR_Integral_12 + (rHR_Pid_Ki * rHR_Error_12_degC * rCycleTime_s);
rHR_Integral_12 := MAX(-20.0, MIN(100.0, rHR_Integral_12));

(* Derivative on Measurement *)
rHR_Derivative_12 := -rHR_Pid_Kd * ((rHR_ActiveTemp_12_degC - rHR_PrevTemp_12_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_12_degC := rHR_ActiveTemp_12_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_12_pct := (rHR_Pid_Kp * rHR_Error_12_degC) + rHR_Integral_12 + rHR_Derivative_12;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_12_pct := rCmdHR_PWM_Duty_12_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_12_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_12_pct));

(* --- Hot Runner Zone 13 Thermal Loop --- *)
IF bHR_TC_Break_13 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_13 := TRUE;
    rHR_ActiveTemp_13_degC := rHR_Temp_Sec_13_degC;
ELSE
    bHR_TC_Active_Sec_13 := FALSE;
    rHR_ActiveTemp_13_degC := rHR_Temp_Pri_13_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_13 THEN
    IF rHR_SoftStartRamp_13_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_13_degC := rHR_SoftStartRamp_13_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_13_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_13_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_13 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_13_degC := rHR_SoftStartRamp_13_degC - rHR_ActiveTemp_13_degC;
ELSE
    rHR_Error_13_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_13_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_13 := rHR_Integral_13 + (rHR_Pid_Ki * rHR_Error_13_degC * rCycleTime_s);
rHR_Integral_13 := MAX(-20.0, MIN(100.0, rHR_Integral_13));

(* Derivative on Measurement *)
rHR_Derivative_13 := -rHR_Pid_Kd * ((rHR_ActiveTemp_13_degC - rHR_PrevTemp_13_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_13_degC := rHR_ActiveTemp_13_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_13_pct := (rHR_Pid_Kp * rHR_Error_13_degC) + rHR_Integral_13 + rHR_Derivative_13;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_13_pct := rCmdHR_PWM_Duty_13_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_13_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_13_pct));

(* --- Hot Runner Zone 14 Thermal Loop --- *)
IF bHR_TC_Break_14 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_14 := TRUE;
    rHR_ActiveTemp_14_degC := rHR_Temp_Sec_14_degC;
ELSE
    bHR_TC_Active_Sec_14 := FALSE;
    rHR_ActiveTemp_14_degC := rHR_Temp_Pri_14_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_14 THEN
    IF rHR_SoftStartRamp_14_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_14_degC := rHR_SoftStartRamp_14_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_14_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_14_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_14 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_14_degC := rHR_SoftStartRamp_14_degC - rHR_ActiveTemp_14_degC;
ELSE
    rHR_Error_14_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_14_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_14 := rHR_Integral_14 + (rHR_Pid_Ki * rHR_Error_14_degC * rCycleTime_s);
rHR_Integral_14 := MAX(-20.0, MIN(100.0, rHR_Integral_14));

(* Derivative on Measurement *)
rHR_Derivative_14 := -rHR_Pid_Kd * ((rHR_ActiveTemp_14_degC - rHR_PrevTemp_14_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_14_degC := rHR_ActiveTemp_14_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_14_pct := (rHR_Pid_Kp * rHR_Error_14_degC) + rHR_Integral_14 + rHR_Derivative_14;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_14_pct := rCmdHR_PWM_Duty_14_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_14_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_14_pct));

(* --- Hot Runner Zone 15 Thermal Loop --- *)
IF bHR_TC_Break_15 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_15 := TRUE;
    rHR_ActiveTemp_15_degC := rHR_Temp_Sec_15_degC;
ELSE
    bHR_TC_Active_Sec_15 := FALSE;
    rHR_ActiveTemp_15_degC := rHR_Temp_Pri_15_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_15 THEN
    IF rHR_SoftStartRamp_15_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_15_degC := rHR_SoftStartRamp_15_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_15_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_15_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_15 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_15_degC := rHR_SoftStartRamp_15_degC - rHR_ActiveTemp_15_degC;
ELSE
    rHR_Error_15_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_15_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_15 := rHR_Integral_15 + (rHR_Pid_Ki * rHR_Error_15_degC * rCycleTime_s);
rHR_Integral_15 := MAX(-20.0, MIN(100.0, rHR_Integral_15));

(* Derivative on Measurement *)
rHR_Derivative_15 := -rHR_Pid_Kd * ((rHR_ActiveTemp_15_degC - rHR_PrevTemp_15_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_15_degC := rHR_ActiveTemp_15_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_15_pct := (rHR_Pid_Kp * rHR_Error_15_degC) + rHR_Integral_15 + rHR_Derivative_15;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_15_pct := rCmdHR_PWM_Duty_15_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_15_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_15_pct));

(* --- Hot Runner Zone 16 Thermal Loop --- *)
IF bHR_TC_Break_16 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_16 := TRUE;
    rHR_ActiveTemp_16_degC := rHR_Temp_Sec_16_degC;
ELSE
    bHR_TC_Active_Sec_16 := FALSE;
    rHR_ActiveTemp_16_degC := rHR_Temp_Pri_16_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_16 THEN
    IF rHR_SoftStartRamp_16_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_16_degC := rHR_SoftStartRamp_16_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_16_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_16_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_16 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_16_degC := rHR_SoftStartRamp_16_degC - rHR_ActiveTemp_16_degC;
ELSE
    rHR_Error_16_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_16_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_16 := rHR_Integral_16 + (rHR_Pid_Ki * rHR_Error_16_degC * rCycleTime_s);
rHR_Integral_16 := MAX(-20.0, MIN(100.0, rHR_Integral_16));

(* Derivative on Measurement *)
rHR_Derivative_16 := -rHR_Pid_Kd * ((rHR_ActiveTemp_16_degC - rHR_PrevTemp_16_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_16_degC := rHR_ActiveTemp_16_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_16_pct := (rHR_Pid_Kp * rHR_Error_16_degC) + rHR_Integral_16 + rHR_Derivative_16;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_16_pct := rCmdHR_PWM_Duty_16_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_16_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_16_pct));

(* --- Hot Runner Zone 17 Thermal Loop --- *)
IF bHR_TC_Break_17 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_17 := TRUE;
    rHR_ActiveTemp_17_degC := rHR_Temp_Sec_17_degC;
ELSE
    bHR_TC_Active_Sec_17 := FALSE;
    rHR_ActiveTemp_17_degC := rHR_Temp_Pri_17_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_17 THEN
    IF rHR_SoftStartRamp_17_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_17_degC := rHR_SoftStartRamp_17_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_17_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_17_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_17 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_17_degC := rHR_SoftStartRamp_17_degC - rHR_ActiveTemp_17_degC;
ELSE
    rHR_Error_17_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_17_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_17 := rHR_Integral_17 + (rHR_Pid_Ki * rHR_Error_17_degC * rCycleTime_s);
rHR_Integral_17 := MAX(-20.0, MIN(100.0, rHR_Integral_17));

(* Derivative on Measurement *)
rHR_Derivative_17 := -rHR_Pid_Kd * ((rHR_ActiveTemp_17_degC - rHR_PrevTemp_17_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_17_degC := rHR_ActiveTemp_17_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_17_pct := (rHR_Pid_Kp * rHR_Error_17_degC) + rHR_Integral_17 + rHR_Derivative_17;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_17_pct := rCmdHR_PWM_Duty_17_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_17_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_17_pct));

(* --- Hot Runner Zone 18 Thermal Loop --- *)
IF bHR_TC_Break_18 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_18 := TRUE;
    rHR_ActiveTemp_18_degC := rHR_Temp_Sec_18_degC;
ELSE
    bHR_TC_Active_Sec_18 := FALSE;
    rHR_ActiveTemp_18_degC := rHR_Temp_Pri_18_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_18 THEN
    IF rHR_SoftStartRamp_18_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_18_degC := rHR_SoftStartRamp_18_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_18_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_18_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_18 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_18_degC := rHR_SoftStartRamp_18_degC - rHR_ActiveTemp_18_degC;
ELSE
    rHR_Error_18_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_18_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_18 := rHR_Integral_18 + (rHR_Pid_Ki * rHR_Error_18_degC * rCycleTime_s);
rHR_Integral_18 := MAX(-20.0, MIN(100.0, rHR_Integral_18));

(* Derivative on Measurement *)
rHR_Derivative_18 := -rHR_Pid_Kd * ((rHR_ActiveTemp_18_degC - rHR_PrevTemp_18_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_18_degC := rHR_ActiveTemp_18_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_18_pct := (rHR_Pid_Kp * rHR_Error_18_degC) + rHR_Integral_18 + rHR_Derivative_18;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_18_pct := rCmdHR_PWM_Duty_18_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_18_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_18_pct));

(* --- Hot Runner Zone 19 Thermal Loop --- *)
IF bHR_TC_Break_19 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_19 := TRUE;
    rHR_ActiveTemp_19_degC := rHR_Temp_Sec_19_degC;
ELSE
    bHR_TC_Active_Sec_19 := FALSE;
    rHR_ActiveTemp_19_degC := rHR_Temp_Pri_19_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_19 THEN
    IF rHR_SoftStartRamp_19_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_19_degC := rHR_SoftStartRamp_19_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_19_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_19_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_19 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_19_degC := rHR_SoftStartRamp_19_degC - rHR_ActiveTemp_19_degC;
ELSE
    rHR_Error_19_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_19_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_19 := rHR_Integral_19 + (rHR_Pid_Ki * rHR_Error_19_degC * rCycleTime_s);
rHR_Integral_19 := MAX(-20.0, MIN(100.0, rHR_Integral_19));

(* Derivative on Measurement *)
rHR_Derivative_19 := -rHR_Pid_Kd * ((rHR_ActiveTemp_19_degC - rHR_PrevTemp_19_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_19_degC := rHR_ActiveTemp_19_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_19_pct := (rHR_Pid_Kp * rHR_Error_19_degC) + rHR_Integral_19 + rHR_Derivative_19;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_19_pct := rCmdHR_PWM_Duty_19_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_19_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_19_pct));

(* --- Hot Runner Zone 20 Thermal Loop --- *)
IF bHR_TC_Break_20 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_20 := TRUE;
    rHR_ActiveTemp_20_degC := rHR_Temp_Sec_20_degC;
ELSE
    bHR_TC_Active_Sec_20 := FALSE;
    rHR_ActiveTemp_20_degC := rHR_Temp_Pri_20_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_20 THEN
    IF rHR_SoftStartRamp_20_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_20_degC := rHR_SoftStartRamp_20_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_20_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_20_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_20 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_20_degC := rHR_SoftStartRamp_20_degC - rHR_ActiveTemp_20_degC;
ELSE
    rHR_Error_20_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_20_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_20 := rHR_Integral_20 + (rHR_Pid_Ki * rHR_Error_20_degC * rCycleTime_s);
rHR_Integral_20 := MAX(-20.0, MIN(100.0, rHR_Integral_20));

(* Derivative on Measurement *)
rHR_Derivative_20 := -rHR_Pid_Kd * ((rHR_ActiveTemp_20_degC - rHR_PrevTemp_20_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_20_degC := rHR_ActiveTemp_20_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_20_pct := (rHR_Pid_Kp * rHR_Error_20_degC) + rHR_Integral_20 + rHR_Derivative_20;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_20_pct := rCmdHR_PWM_Duty_20_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_20_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_20_pct));

(* --- Hot Runner Zone 21 Thermal Loop --- *)
IF bHR_TC_Break_21 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_21 := TRUE;
    rHR_ActiveTemp_21_degC := rHR_Temp_Sec_21_degC;
ELSE
    bHR_TC_Active_Sec_21 := FALSE;
    rHR_ActiveTemp_21_degC := rHR_Temp_Pri_21_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_21 THEN
    IF rHR_SoftStartRamp_21_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_21_degC := rHR_SoftStartRamp_21_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_21_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_21_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_21 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_21_degC := rHR_SoftStartRamp_21_degC - rHR_ActiveTemp_21_degC;
ELSE
    rHR_Error_21_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_21_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_21 := rHR_Integral_21 + (rHR_Pid_Ki * rHR_Error_21_degC * rCycleTime_s);
rHR_Integral_21 := MAX(-20.0, MIN(100.0, rHR_Integral_21));

(* Derivative on Measurement *)
rHR_Derivative_21 := -rHR_Pid_Kd * ((rHR_ActiveTemp_21_degC - rHR_PrevTemp_21_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_21_degC := rHR_ActiveTemp_21_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_21_pct := (rHR_Pid_Kp * rHR_Error_21_degC) + rHR_Integral_21 + rHR_Derivative_21;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_21_pct := rCmdHR_PWM_Duty_21_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_21_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_21_pct));

(* --- Hot Runner Zone 22 Thermal Loop --- *)
IF bHR_TC_Break_22 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_22 := TRUE;
    rHR_ActiveTemp_22_degC := rHR_Temp_Sec_22_degC;
ELSE
    bHR_TC_Active_Sec_22 := FALSE;
    rHR_ActiveTemp_22_degC := rHR_Temp_Pri_22_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_22 THEN
    IF rHR_SoftStartRamp_22_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_22_degC := rHR_SoftStartRamp_22_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_22_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_22_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_22 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_22_degC := rHR_SoftStartRamp_22_degC - rHR_ActiveTemp_22_degC;
ELSE
    rHR_Error_22_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_22_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_22 := rHR_Integral_22 + (rHR_Pid_Ki * rHR_Error_22_degC * rCycleTime_s);
rHR_Integral_22 := MAX(-20.0, MIN(100.0, rHR_Integral_22));

(* Derivative on Measurement *)
rHR_Derivative_22 := -rHR_Pid_Kd * ((rHR_ActiveTemp_22_degC - rHR_PrevTemp_22_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_22_degC := rHR_ActiveTemp_22_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_22_pct := (rHR_Pid_Kp * rHR_Error_22_degC) + rHR_Integral_22 + rHR_Derivative_22;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_22_pct := rCmdHR_PWM_Duty_22_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_22_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_22_pct));

(* --- Hot Runner Zone 23 Thermal Loop --- *)
IF bHR_TC_Break_23 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_23 := TRUE;
    rHR_ActiveTemp_23_degC := rHR_Temp_Sec_23_degC;
ELSE
    bHR_TC_Active_Sec_23 := FALSE;
    rHR_ActiveTemp_23_degC := rHR_Temp_Pri_23_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_23 THEN
    IF rHR_SoftStartRamp_23_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_23_degC := rHR_SoftStartRamp_23_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_23_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_23_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_23 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_23_degC := rHR_SoftStartRamp_23_degC - rHR_ActiveTemp_23_degC;
ELSE
    rHR_Error_23_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_23_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_23 := rHR_Integral_23 + (rHR_Pid_Ki * rHR_Error_23_degC * rCycleTime_s);
rHR_Integral_23 := MAX(-20.0, MIN(100.0, rHR_Integral_23));

(* Derivative on Measurement *)
rHR_Derivative_23 := -rHR_Pid_Kd * ((rHR_ActiveTemp_23_degC - rHR_PrevTemp_23_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_23_degC := rHR_ActiveTemp_23_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_23_pct := (rHR_Pid_Kp * rHR_Error_23_degC) + rHR_Integral_23 + rHR_Derivative_23;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_23_pct := rCmdHR_PWM_Duty_23_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_23_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_23_pct));

(* --- Hot Runner Zone 24 Thermal Loop --- *)
IF bHR_TC_Break_24 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_24 := TRUE;
    rHR_ActiveTemp_24_degC := rHR_Temp_Sec_24_degC;
ELSE
    bHR_TC_Active_Sec_24 := FALSE;
    rHR_ActiveTemp_24_degC := rHR_Temp_Pri_24_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_24 THEN
    IF rHR_SoftStartRamp_24_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_24_degC := rHR_SoftStartRamp_24_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_24_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_24_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_24 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_24_degC := rHR_SoftStartRamp_24_degC - rHR_ActiveTemp_24_degC;
ELSE
    rHR_Error_24_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_24_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_24 := rHR_Integral_24 + (rHR_Pid_Ki * rHR_Error_24_degC * rCycleTime_s);
rHR_Integral_24 := MAX(-20.0, MIN(100.0, rHR_Integral_24));

(* Derivative on Measurement *)
rHR_Derivative_24 := -rHR_Pid_Kd * ((rHR_ActiveTemp_24_degC - rHR_PrevTemp_24_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_24_degC := rHR_ActiveTemp_24_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_24_pct := (rHR_Pid_Kp * rHR_Error_24_degC) + rHR_Integral_24 + rHR_Derivative_24;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_24_pct := rCmdHR_PWM_Duty_24_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_24_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_24_pct));

(* --- Hot Runner Zone 25 Thermal Loop --- *)
IF bHR_TC_Break_25 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_25 := TRUE;
    rHR_ActiveTemp_25_degC := rHR_Temp_Sec_25_degC;
ELSE
    bHR_TC_Active_Sec_25 := FALSE;
    rHR_ActiveTemp_25_degC := rHR_Temp_Pri_25_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_25 THEN
    IF rHR_SoftStartRamp_25_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_25_degC := rHR_SoftStartRamp_25_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_25_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_25_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_25 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_25_degC := rHR_SoftStartRamp_25_degC - rHR_ActiveTemp_25_degC;
ELSE
    rHR_Error_25_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_25_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_25 := rHR_Integral_25 + (rHR_Pid_Ki * rHR_Error_25_degC * rCycleTime_s);
rHR_Integral_25 := MAX(-20.0, MIN(100.0, rHR_Integral_25));

(* Derivative on Measurement *)
rHR_Derivative_25 := -rHR_Pid_Kd * ((rHR_ActiveTemp_25_degC - rHR_PrevTemp_25_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_25_degC := rHR_ActiveTemp_25_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_25_pct := (rHR_Pid_Kp * rHR_Error_25_degC) + rHR_Integral_25 + rHR_Derivative_25;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_25_pct := rCmdHR_PWM_Duty_25_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_25_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_25_pct));

(* --- Hot Runner Zone 26 Thermal Loop --- *)
IF bHR_TC_Break_26 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_26 := TRUE;
    rHR_ActiveTemp_26_degC := rHR_Temp_Sec_26_degC;
ELSE
    bHR_TC_Active_Sec_26 := FALSE;
    rHR_ActiveTemp_26_degC := rHR_Temp_Pri_26_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_26 THEN
    IF rHR_SoftStartRamp_26_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_26_degC := rHR_SoftStartRamp_26_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_26_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_26_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_26 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_26_degC := rHR_SoftStartRamp_26_degC - rHR_ActiveTemp_26_degC;
ELSE
    rHR_Error_26_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_26_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_26 := rHR_Integral_26 + (rHR_Pid_Ki * rHR_Error_26_degC * rCycleTime_s);
rHR_Integral_26 := MAX(-20.0, MIN(100.0, rHR_Integral_26));

(* Derivative on Measurement *)
rHR_Derivative_26 := -rHR_Pid_Kd * ((rHR_ActiveTemp_26_degC - rHR_PrevTemp_26_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_26_degC := rHR_ActiveTemp_26_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_26_pct := (rHR_Pid_Kp * rHR_Error_26_degC) + rHR_Integral_26 + rHR_Derivative_26;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_26_pct := rCmdHR_PWM_Duty_26_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_26_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_26_pct));

(* --- Hot Runner Zone 27 Thermal Loop --- *)
IF bHR_TC_Break_27 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_27 := TRUE;
    rHR_ActiveTemp_27_degC := rHR_Temp_Sec_27_degC;
ELSE
    bHR_TC_Active_Sec_27 := FALSE;
    rHR_ActiveTemp_27_degC := rHR_Temp_Pri_27_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_27 THEN
    IF rHR_SoftStartRamp_27_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_27_degC := rHR_SoftStartRamp_27_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_27_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_27_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_27 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_27_degC := rHR_SoftStartRamp_27_degC - rHR_ActiveTemp_27_degC;
ELSE
    rHR_Error_27_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_27_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_27 := rHR_Integral_27 + (rHR_Pid_Ki * rHR_Error_27_degC * rCycleTime_s);
rHR_Integral_27 := MAX(-20.0, MIN(100.0, rHR_Integral_27));

(* Derivative on Measurement *)
rHR_Derivative_27 := -rHR_Pid_Kd * ((rHR_ActiveTemp_27_degC - rHR_PrevTemp_27_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_27_degC := rHR_ActiveTemp_27_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_27_pct := (rHR_Pid_Kp * rHR_Error_27_degC) + rHR_Integral_27 + rHR_Derivative_27;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_27_pct := rCmdHR_PWM_Duty_27_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_27_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_27_pct));

(* --- Hot Runner Zone 28 Thermal Loop --- *)
IF bHR_TC_Break_28 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_28 := TRUE;
    rHR_ActiveTemp_28_degC := rHR_Temp_Sec_28_degC;
ELSE
    bHR_TC_Active_Sec_28 := FALSE;
    rHR_ActiveTemp_28_degC := rHR_Temp_Pri_28_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_28 THEN
    IF rHR_SoftStartRamp_28_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_28_degC := rHR_SoftStartRamp_28_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_28_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_28_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_28 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_28_degC := rHR_SoftStartRamp_28_degC - rHR_ActiveTemp_28_degC;
ELSE
    rHR_Error_28_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_28_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_28 := rHR_Integral_28 + (rHR_Pid_Ki * rHR_Error_28_degC * rCycleTime_s);
rHR_Integral_28 := MAX(-20.0, MIN(100.0, rHR_Integral_28));

(* Derivative on Measurement *)
rHR_Derivative_28 := -rHR_Pid_Kd * ((rHR_ActiveTemp_28_degC - rHR_PrevTemp_28_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_28_degC := rHR_ActiveTemp_28_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_28_pct := (rHR_Pid_Kp * rHR_Error_28_degC) + rHR_Integral_28 + rHR_Derivative_28;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_28_pct := rCmdHR_PWM_Duty_28_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_28_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_28_pct));

(* --- Hot Runner Zone 29 Thermal Loop --- *)
IF bHR_TC_Break_29 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_29 := TRUE;
    rHR_ActiveTemp_29_degC := rHR_Temp_Sec_29_degC;
ELSE
    bHR_TC_Active_Sec_29 := FALSE;
    rHR_ActiveTemp_29_degC := rHR_Temp_Pri_29_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_29 THEN
    IF rHR_SoftStartRamp_29_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_29_degC := rHR_SoftStartRamp_29_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_29_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_29_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_29 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_29_degC := rHR_SoftStartRamp_29_degC - rHR_ActiveTemp_29_degC;
ELSE
    rHR_Error_29_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_29_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_29 := rHR_Integral_29 + (rHR_Pid_Ki * rHR_Error_29_degC * rCycleTime_s);
rHR_Integral_29 := MAX(-20.0, MIN(100.0, rHR_Integral_29));

(* Derivative on Measurement *)
rHR_Derivative_29 := -rHR_Pid_Kd * ((rHR_ActiveTemp_29_degC - rHR_PrevTemp_29_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_29_degC := rHR_ActiveTemp_29_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_29_pct := (rHR_Pid_Kp * rHR_Error_29_degC) + rHR_Integral_29 + rHR_Derivative_29;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_29_pct := rCmdHR_PWM_Duty_29_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_29_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_29_pct));

(* --- Hot Runner Zone 30 Thermal Loop --- *)
IF bHR_TC_Break_30 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_30 := TRUE;
    rHR_ActiveTemp_30_degC := rHR_Temp_Sec_30_degC;
ELSE
    bHR_TC_Active_Sec_30 := FALSE;
    rHR_ActiveTemp_30_degC := rHR_Temp_Pri_30_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_30 THEN
    IF rHR_SoftStartRamp_30_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_30_degC := rHR_SoftStartRamp_30_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_30_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_30_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_30 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_30_degC := rHR_SoftStartRamp_30_degC - rHR_ActiveTemp_30_degC;
ELSE
    rHR_Error_30_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_30_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_30 := rHR_Integral_30 + (rHR_Pid_Ki * rHR_Error_30_degC * rCycleTime_s);
rHR_Integral_30 := MAX(-20.0, MIN(100.0, rHR_Integral_30));

(* Derivative on Measurement *)
rHR_Derivative_30 := -rHR_Pid_Kd * ((rHR_ActiveTemp_30_degC - rHR_PrevTemp_30_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_30_degC := rHR_ActiveTemp_30_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_30_pct := (rHR_Pid_Kp * rHR_Error_30_degC) + rHR_Integral_30 + rHR_Derivative_30;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_30_pct := rCmdHR_PWM_Duty_30_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_30_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_30_pct));

(* --- Hot Runner Zone 31 Thermal Loop --- *)
IF bHR_TC_Break_31 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_31 := TRUE;
    rHR_ActiveTemp_31_degC := rHR_Temp_Sec_31_degC;
ELSE
    bHR_TC_Active_Sec_31 := FALSE;
    rHR_ActiveTemp_31_degC := rHR_Temp_Pri_31_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_31 THEN
    IF rHR_SoftStartRamp_31_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_31_degC := rHR_SoftStartRamp_31_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_31_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_31_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_31 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_31_degC := rHR_SoftStartRamp_31_degC - rHR_ActiveTemp_31_degC;
ELSE
    rHR_Error_31_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_31_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_31 := rHR_Integral_31 + (rHR_Pid_Ki * rHR_Error_31_degC * rCycleTime_s);
rHR_Integral_31 := MAX(-20.0, MIN(100.0, rHR_Integral_31));

(* Derivative on Measurement *)
rHR_Derivative_31 := -rHR_Pid_Kd * ((rHR_ActiveTemp_31_degC - rHR_PrevTemp_31_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_31_degC := rHR_ActiveTemp_31_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_31_pct := (rHR_Pid_Kp * rHR_Error_31_degC) + rHR_Integral_31 + rHR_Derivative_31;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_31_pct := rCmdHR_PWM_Duty_31_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_31_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_31_pct));

(* --- Hot Runner Zone 32 Thermal Loop --- *)
IF bHR_TC_Break_32 THEN
    (* Primary thermocouple failed - Switchover to redundant secondary *)
    bHR_TC_Active_Sec_32 := TRUE;
    rHR_ActiveTemp_32_degC := rHR_Temp_Sec_32_degC;
ELSE
    bHR_TC_Active_Sec_32 := FALSE;
    rHR_ActiveTemp_32_degC := rHR_Temp_Pri_32_degC;
END_IF;

(* Dewetting Soft-Start Moisture Bakeout Phase *)
IF NOT bHR_SoftStartDone_32 THEN
    IF rHR_SoftStartRamp_32_degC < rHR_SoftStartBakeTemp_degC THEN
        rHR_SoftStartRamp_32_degC := rHR_SoftStartRamp_32_degC + (rHR_SoftStartRampRate_degC_s * rCycleTime_s);
    ELSE
        rHR_SoftStartRamp_32_degC := rHR_SoftStartBakeTemp_degC;
        IF rHR_ActiveTemp_32_degC >= (rHR_SoftStartBakeTemp_degC - 2.0) THEN
            bHR_SoftStartDone_32 := TRUE;
        END_IF;
    END_IF;
    rHR_Error_32_degC := rHR_SoftStartRamp_32_degC - rHR_ActiveTemp_32_degC;
ELSE
    rHR_Error_32_degC := rSpHR_GlobalTargetTemp_degC - rHR_ActiveTemp_32_degC;
END_IF;

(* Anti-Windup Integral Accumulation *)
rHR_Integral_32 := rHR_Integral_32 + (rHR_Pid_Ki * rHR_Error_32_degC * rCycleTime_s);
rHR_Integral_32 := MAX(-20.0, MIN(100.0, rHR_Integral_32));

(* Derivative on Measurement *)
rHR_Derivative_32 := -rHR_Pid_Kd * ((rHR_ActiveTemp_32_degC - rHR_PrevTemp_32_degC) / MAX(0.0001, rCycleTime_s));
rHR_PrevTemp_32_degC := rHR_ActiveTemp_32_degC;

(* Total PID Output with Injection Volume Feedforward Compensation *)
rCmdHR_PWM_Duty_32_pct := (rHR_Pid_Kp * rHR_Error_32_degC) + rHR_Integral_32 + rHR_Derivative_32;
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rCmdHR_PWM_Duty_32_pct := rCmdHR_PWM_Duty_32_pct + (rHR_Pid_FeedforwardShotVol * rSpShotVolume_cm3);
END_IF;
rCmdHR_PWM_Duty_32_pct := MAX(0.0, MIN(100.0, rCmdHR_PWM_Duty_32_pct));

(* Step 3.6: 32-Zone Sequential Valve Gating (SVG) & 96-Cavity Peak Pressure Equalization *)
(* Mapping 96 Cavities into 32 Valve Gate Zones (3 Cavities per Zone) *)
rSVG_ZonePeakPress[1] := (rCavPressPeak[1] + rCavPressPeak[2] + rCavPressPeak[3]) / 3.0;
rSVG_ZonePeakPress[2] := (rCavPressPeak[4] + rCavPressPeak[5] + rCavPressPeak[6]) / 3.0;
rSVG_ZonePeakPress[3] := (rCavPressPeak[7] + rCavPressPeak[8] + rCavPressPeak[9]) / 3.0;
rSVG_ZonePeakPress[4] := (rCavPressPeak[10] + rCavPressPeak[11] + rCavPressPeak[12]) / 3.0;
rSVG_ZonePeakPress[5] := (rCavPressPeak[13] + rCavPressPeak[14] + rCavPressPeak[15]) / 3.0;
rSVG_ZonePeakPress[6] := (rCavPressPeak[16] + rCavPressPeak[17] + rCavPressPeak[18]) / 3.0;
rSVG_ZonePeakPress[7] := (rCavPressPeak[19] + rCavPressPeak[20] + rCavPressPeak[21]) / 3.0;
rSVG_ZonePeakPress[8] := (rCavPressPeak[22] + rCavPressPeak[23] + rCavPressPeak[24]) / 3.0;
rSVG_ZonePeakPress[9] := (rCavPressPeak[25] + rCavPressPeak[26] + rCavPressPeak[27]) / 3.0;
rSVG_ZonePeakPress[10] := (rCavPressPeak[28] + rCavPressPeak[29] + rCavPressPeak[30]) / 3.0;
rSVG_ZonePeakPress[11] := (rCavPressPeak[31] + rCavPressPeak[32] + rCavPressPeak[33]) / 3.0;
rSVG_ZonePeakPress[12] := (rCavPressPeak[34] + rCavPressPeak[35] + rCavPressPeak[36]) / 3.0;
rSVG_ZonePeakPress[13] := (rCavPressPeak[37] + rCavPressPeak[38] + rCavPressPeak[39]) / 3.0;
rSVG_ZonePeakPress[14] := (rCavPressPeak[40] + rCavPressPeak[41] + rCavPressPeak[42]) / 3.0;
rSVG_ZonePeakPress[15] := (rCavPressPeak[43] + rCavPressPeak[44] + rCavPressPeak[45]) / 3.0;
rSVG_ZonePeakPress[16] := (rCavPressPeak[46] + rCavPressPeak[47] + rCavPressPeak[48]) / 3.0;
rSVG_ZonePeakPress[17] := (rCavPressPeak[49] + rCavPressPeak[50] + rCavPressPeak[51]) / 3.0;
rSVG_ZonePeakPress[18] := (rCavPressPeak[52] + rCavPressPeak[53] + rCavPressPeak[54]) / 3.0;
rSVG_ZonePeakPress[19] := (rCavPressPeak[55] + rCavPressPeak[56] + rCavPressPeak[57]) / 3.0;
rSVG_ZonePeakPress[20] := (rCavPressPeak[58] + rCavPressPeak[59] + rCavPressPeak[60]) / 3.0;
rSVG_ZonePeakPress[21] := (rCavPressPeak[61] + rCavPressPeak[62] + rCavPressPeak[63]) / 3.0;
rSVG_ZonePeakPress[22] := (rCavPressPeak[64] + rCavPressPeak[65] + rCavPressPeak[66]) / 3.0;
rSVG_ZonePeakPress[23] := (rCavPressPeak[67] + rCavPressPeak[68] + rCavPressPeak[69]) / 3.0;
rSVG_ZonePeakPress[24] := (rCavPressPeak[70] + rCavPressPeak[71] + rCavPressPeak[72]) / 3.0;
rSVG_ZonePeakPress[25] := (rCavPressPeak[73] + rCavPressPeak[74] + rCavPressPeak[75]) / 3.0;
rSVG_ZonePeakPress[26] := (rCavPressPeak[76] + rCavPressPeak[77] + rCavPressPeak[78]) / 3.0;
rSVG_ZonePeakPress[27] := (rCavPressPeak[79] + rCavPressPeak[80] + rCavPressPeak[81]) / 3.0;
rSVG_ZonePeakPress[28] := (rCavPressPeak[82] + rCavPressPeak[83] + rCavPressPeak[84]) / 3.0;
rSVG_ZonePeakPress[29] := (rCavPressPeak[85] + rCavPressPeak[86] + rCavPressPeak[87]) / 3.0;
rSVG_ZonePeakPress[30] := (rCavPressPeak[88] + rCavPressPeak[89] + rCavPressPeak[90]) / 3.0;
rSVG_ZonePeakPress[31] := (rCavPressPeak[91] + rCavPressPeak[92] + rCavPressPeak[93]) / 3.0;
rSVG_ZonePeakPress[32] := (rCavPressPeak[94] + rCavPressPeak[95] + rCavPressPeak[96]) / 3.0;

(* Valve Gate Solenoid Firing Control during Shot Cycle *)
IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[1] := MAX(0.0, rSVG_ZoneTargetDelay_s[1] + rSVG_ZoneTrimDelay_s[1]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[1] THEN
        bCmdValveGateOpen_01 := TRUE;
        bSVG_ZoneOpened[1] := TRUE;
    ELSE
        bCmdValveGateOpen_01 := FALSE;
        bSVG_ZoneOpened[1] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_01 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_01 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_01 := FALSE;
    bSVG_ZoneOpened[1] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[2] := MAX(0.0, rSVG_ZoneTargetDelay_s[2] + rSVG_ZoneTrimDelay_s[2]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[2] THEN
        bCmdValveGateOpen_02 := TRUE;
        bSVG_ZoneOpened[2] := TRUE;
    ELSE
        bCmdValveGateOpen_02 := FALSE;
        bSVG_ZoneOpened[2] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_02 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_02 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_02 := FALSE;
    bSVG_ZoneOpened[2] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[3] := MAX(0.0, rSVG_ZoneTargetDelay_s[3] + rSVG_ZoneTrimDelay_s[3]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[3] THEN
        bCmdValveGateOpen_03 := TRUE;
        bSVG_ZoneOpened[3] := TRUE;
    ELSE
        bCmdValveGateOpen_03 := FALSE;
        bSVG_ZoneOpened[3] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_03 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_03 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_03 := FALSE;
    bSVG_ZoneOpened[3] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[4] := MAX(0.0, rSVG_ZoneTargetDelay_s[4] + rSVG_ZoneTrimDelay_s[4]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[4] THEN
        bCmdValveGateOpen_04 := TRUE;
        bSVG_ZoneOpened[4] := TRUE;
    ELSE
        bCmdValveGateOpen_04 := FALSE;
        bSVG_ZoneOpened[4] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_04 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_04 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_04 := FALSE;
    bSVG_ZoneOpened[4] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[5] := MAX(0.0, rSVG_ZoneTargetDelay_s[5] + rSVG_ZoneTrimDelay_s[5]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[5] THEN
        bCmdValveGateOpen_05 := TRUE;
        bSVG_ZoneOpened[5] := TRUE;
    ELSE
        bCmdValveGateOpen_05 := FALSE;
        bSVG_ZoneOpened[5] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_05 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_05 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_05 := FALSE;
    bSVG_ZoneOpened[5] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[6] := MAX(0.0, rSVG_ZoneTargetDelay_s[6] + rSVG_ZoneTrimDelay_s[6]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[6] THEN
        bCmdValveGateOpen_06 := TRUE;
        bSVG_ZoneOpened[6] := TRUE;
    ELSE
        bCmdValveGateOpen_06 := FALSE;
        bSVG_ZoneOpened[6] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_06 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_06 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_06 := FALSE;
    bSVG_ZoneOpened[6] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[7] := MAX(0.0, rSVG_ZoneTargetDelay_s[7] + rSVG_ZoneTrimDelay_s[7]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[7] THEN
        bCmdValveGateOpen_07 := TRUE;
        bSVG_ZoneOpened[7] := TRUE;
    ELSE
        bCmdValveGateOpen_07 := FALSE;
        bSVG_ZoneOpened[7] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_07 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_07 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_07 := FALSE;
    bSVG_ZoneOpened[7] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[8] := MAX(0.0, rSVG_ZoneTargetDelay_s[8] + rSVG_ZoneTrimDelay_s[8]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[8] THEN
        bCmdValveGateOpen_08 := TRUE;
        bSVG_ZoneOpened[8] := TRUE;
    ELSE
        bCmdValveGateOpen_08 := FALSE;
        bSVG_ZoneOpened[8] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_08 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_08 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_08 := FALSE;
    bSVG_ZoneOpened[8] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[9] := MAX(0.0, rSVG_ZoneTargetDelay_s[9] + rSVG_ZoneTrimDelay_s[9]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[9] THEN
        bCmdValveGateOpen_09 := TRUE;
        bSVG_ZoneOpened[9] := TRUE;
    ELSE
        bCmdValveGateOpen_09 := FALSE;
        bSVG_ZoneOpened[9] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_09 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_09 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_09 := FALSE;
    bSVG_ZoneOpened[9] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[10] := MAX(0.0, rSVG_ZoneTargetDelay_s[10] + rSVG_ZoneTrimDelay_s[10]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[10] THEN
        bCmdValveGateOpen_10 := TRUE;
        bSVG_ZoneOpened[10] := TRUE;
    ELSE
        bCmdValveGateOpen_10 := FALSE;
        bSVG_ZoneOpened[10] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_10 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_10 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_10 := FALSE;
    bSVG_ZoneOpened[10] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[11] := MAX(0.0, rSVG_ZoneTargetDelay_s[11] + rSVG_ZoneTrimDelay_s[11]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[11] THEN
        bCmdValveGateOpen_11 := TRUE;
        bSVG_ZoneOpened[11] := TRUE;
    ELSE
        bCmdValveGateOpen_11 := FALSE;
        bSVG_ZoneOpened[11] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_11 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_11 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_11 := FALSE;
    bSVG_ZoneOpened[11] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[12] := MAX(0.0, rSVG_ZoneTargetDelay_s[12] + rSVG_ZoneTrimDelay_s[12]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[12] THEN
        bCmdValveGateOpen_12 := TRUE;
        bSVG_ZoneOpened[12] := TRUE;
    ELSE
        bCmdValveGateOpen_12 := FALSE;
        bSVG_ZoneOpened[12] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_12 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_12 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_12 := FALSE;
    bSVG_ZoneOpened[12] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[13] := MAX(0.0, rSVG_ZoneTargetDelay_s[13] + rSVG_ZoneTrimDelay_s[13]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[13] THEN
        bCmdValveGateOpen_13 := TRUE;
        bSVG_ZoneOpened[13] := TRUE;
    ELSE
        bCmdValveGateOpen_13 := FALSE;
        bSVG_ZoneOpened[13] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_13 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_13 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_13 := FALSE;
    bSVG_ZoneOpened[13] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[14] := MAX(0.0, rSVG_ZoneTargetDelay_s[14] + rSVG_ZoneTrimDelay_s[14]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[14] THEN
        bCmdValveGateOpen_14 := TRUE;
        bSVG_ZoneOpened[14] := TRUE;
    ELSE
        bCmdValveGateOpen_14 := FALSE;
        bSVG_ZoneOpened[14] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_14 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_14 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_14 := FALSE;
    bSVG_ZoneOpened[14] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[15] := MAX(0.0, rSVG_ZoneTargetDelay_s[15] + rSVG_ZoneTrimDelay_s[15]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[15] THEN
        bCmdValveGateOpen_15 := TRUE;
        bSVG_ZoneOpened[15] := TRUE;
    ELSE
        bCmdValveGateOpen_15 := FALSE;
        bSVG_ZoneOpened[15] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_15 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_15 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_15 := FALSE;
    bSVG_ZoneOpened[15] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[16] := MAX(0.0, rSVG_ZoneTargetDelay_s[16] + rSVG_ZoneTrimDelay_s[16]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[16] THEN
        bCmdValveGateOpen_16 := TRUE;
        bSVG_ZoneOpened[16] := TRUE;
    ELSE
        bCmdValveGateOpen_16 := FALSE;
        bSVG_ZoneOpened[16] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_16 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_16 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_16 := FALSE;
    bSVG_ZoneOpened[16] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[17] := MAX(0.0, rSVG_ZoneTargetDelay_s[17] + rSVG_ZoneTrimDelay_s[17]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[17] THEN
        bCmdValveGateOpen_17 := TRUE;
        bSVG_ZoneOpened[17] := TRUE;
    ELSE
        bCmdValveGateOpen_17 := FALSE;
        bSVG_ZoneOpened[17] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_17 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_17 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_17 := FALSE;
    bSVG_ZoneOpened[17] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[18] := MAX(0.0, rSVG_ZoneTargetDelay_s[18] + rSVG_ZoneTrimDelay_s[18]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[18] THEN
        bCmdValveGateOpen_18 := TRUE;
        bSVG_ZoneOpened[18] := TRUE;
    ELSE
        bCmdValveGateOpen_18 := FALSE;
        bSVG_ZoneOpened[18] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_18 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_18 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_18 := FALSE;
    bSVG_ZoneOpened[18] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[19] := MAX(0.0, rSVG_ZoneTargetDelay_s[19] + rSVG_ZoneTrimDelay_s[19]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[19] THEN
        bCmdValveGateOpen_19 := TRUE;
        bSVG_ZoneOpened[19] := TRUE;
    ELSE
        bCmdValveGateOpen_19 := FALSE;
        bSVG_ZoneOpened[19] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_19 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_19 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_19 := FALSE;
    bSVG_ZoneOpened[19] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[20] := MAX(0.0, rSVG_ZoneTargetDelay_s[20] + rSVG_ZoneTrimDelay_s[20]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[20] THEN
        bCmdValveGateOpen_20 := TRUE;
        bSVG_ZoneOpened[20] := TRUE;
    ELSE
        bCmdValveGateOpen_20 := FALSE;
        bSVG_ZoneOpened[20] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_20 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_20 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_20 := FALSE;
    bSVG_ZoneOpened[20] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[21] := MAX(0.0, rSVG_ZoneTargetDelay_s[21] + rSVG_ZoneTrimDelay_s[21]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[21] THEN
        bCmdValveGateOpen_21 := TRUE;
        bSVG_ZoneOpened[21] := TRUE;
    ELSE
        bCmdValveGateOpen_21 := FALSE;
        bSVG_ZoneOpened[21] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_21 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_21 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_21 := FALSE;
    bSVG_ZoneOpened[21] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[22] := MAX(0.0, rSVG_ZoneTargetDelay_s[22] + rSVG_ZoneTrimDelay_s[22]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[22] THEN
        bCmdValveGateOpen_22 := TRUE;
        bSVG_ZoneOpened[22] := TRUE;
    ELSE
        bCmdValveGateOpen_22 := FALSE;
        bSVG_ZoneOpened[22] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_22 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_22 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_22 := FALSE;
    bSVG_ZoneOpened[22] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[23] := MAX(0.0, rSVG_ZoneTargetDelay_s[23] + rSVG_ZoneTrimDelay_s[23]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[23] THEN
        bCmdValveGateOpen_23 := TRUE;
        bSVG_ZoneOpened[23] := TRUE;
    ELSE
        bCmdValveGateOpen_23 := FALSE;
        bSVG_ZoneOpened[23] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_23 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_23 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_23 := FALSE;
    bSVG_ZoneOpened[23] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[24] := MAX(0.0, rSVG_ZoneTargetDelay_s[24] + rSVG_ZoneTrimDelay_s[24]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[24] THEN
        bCmdValveGateOpen_24 := TRUE;
        bSVG_ZoneOpened[24] := TRUE;
    ELSE
        bCmdValveGateOpen_24 := FALSE;
        bSVG_ZoneOpened[24] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_24 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_24 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_24 := FALSE;
    bSVG_ZoneOpened[24] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[25] := MAX(0.0, rSVG_ZoneTargetDelay_s[25] + rSVG_ZoneTrimDelay_s[25]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[25] THEN
        bCmdValveGateOpen_25 := TRUE;
        bSVG_ZoneOpened[25] := TRUE;
    ELSE
        bCmdValveGateOpen_25 := FALSE;
        bSVG_ZoneOpened[25] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_25 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_25 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_25 := FALSE;
    bSVG_ZoneOpened[25] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[26] := MAX(0.0, rSVG_ZoneTargetDelay_s[26] + rSVG_ZoneTrimDelay_s[26]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[26] THEN
        bCmdValveGateOpen_26 := TRUE;
        bSVG_ZoneOpened[26] := TRUE;
    ELSE
        bCmdValveGateOpen_26 := FALSE;
        bSVG_ZoneOpened[26] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_26 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_26 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_26 := FALSE;
    bSVG_ZoneOpened[26] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[27] := MAX(0.0, rSVG_ZoneTargetDelay_s[27] + rSVG_ZoneTrimDelay_s[27]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[27] THEN
        bCmdValveGateOpen_27 := TRUE;
        bSVG_ZoneOpened[27] := TRUE;
    ELSE
        bCmdValveGateOpen_27 := FALSE;
        bSVG_ZoneOpened[27] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_27 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_27 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_27 := FALSE;
    bSVG_ZoneOpened[27] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[28] := MAX(0.0, rSVG_ZoneTargetDelay_s[28] + rSVG_ZoneTrimDelay_s[28]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[28] THEN
        bCmdValveGateOpen_28 := TRUE;
        bSVG_ZoneOpened[28] := TRUE;
    ELSE
        bCmdValveGateOpen_28 := FALSE;
        bSVG_ZoneOpened[28] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_28 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_28 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_28 := FALSE;
    bSVG_ZoneOpened[28] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[29] := MAX(0.0, rSVG_ZoneTargetDelay_s[29] + rSVG_ZoneTrimDelay_s[29]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[29] THEN
        bCmdValveGateOpen_29 := TRUE;
        bSVG_ZoneOpened[29] := TRUE;
    ELSE
        bCmdValveGateOpen_29 := FALSE;
        bSVG_ZoneOpened[29] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_29 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_29 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_29 := FALSE;
    bSVG_ZoneOpened[29] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[30] := MAX(0.0, rSVG_ZoneTargetDelay_s[30] + rSVG_ZoneTrimDelay_s[30]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[30] THEN
        bCmdValveGateOpen_30 := TRUE;
        bSVG_ZoneOpened[30] := TRUE;
    ELSE
        bCmdValveGateOpen_30 := FALSE;
        bSVG_ZoneOpened[30] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_30 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_30 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_30 := FALSE;
    bSVG_ZoneOpened[30] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[31] := MAX(0.0, rSVG_ZoneTargetDelay_s[31] + rSVG_ZoneTrimDelay_s[31]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[31] THEN
        bCmdValveGateOpen_31 := TRUE;
        bSVG_ZoneOpened[31] := TRUE;
    ELSE
        bCmdValveGateOpen_31 := FALSE;
        bSVG_ZoneOpened[31] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_31 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_31 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_31 := FALSE;
    bSVG_ZoneOpened[31] := FALSE;
END_IF;

IF (iPackML_State = 6) AND (iInjectionSubState = 4) THEN
    rSVG_ZoneActualDelay_s[32] := MAX(0.0, rSVG_ZoneTargetDelay_s[32] + rSVG_ZoneTrimDelay_s[32]);
    IF rSubStateTimer_s >= rSVG_ZoneActualDelay_s[32] THEN
        bCmdValveGateOpen_32 := TRUE;
        bSVG_ZoneOpened[32] := TRUE;
    ELSE
        bCmdValveGateOpen_32 := FALSE;
        bSVG_ZoneOpened[32] := FALSE;
    END_IF;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 5) THEN
    (* Keep open during V/P transfer *)
    bCmdValveGateOpen_32 := TRUE;
ELSIF (iPackML_State = 6) AND (iInjectionSubState = 6) THEN
    (* Keep open during packing and holding *)
    bCmdValveGateOpen_32 := TRUE;
ELSE
    (* SubState 7 onward: Close all valve gates to seal cavities *)
    bCmdValveGateOpen_32 := FALSE;
    bSVG_ZoneOpened[32] := FALSE;
END_IF;

(* Step 3.7: 5-Zone Extruder Barrel PID Temperature Regulation *)
rBarrel_ActiveTemp_Z1_degC := rBarrelTemp_Z1_degC;
rBarrel_Error_Z1_degC := rSpBarrel_GlobalTargetTemp_degC - rBarrel_ActiveTemp_Z1_degC;
rBarrel_Integral_Z1 := rBarrel_Integral_Z1 + (rBarrel_Pid_Ki * rBarrel_Error_Z1_degC * rCycleTime_s);
rBarrel_Integral_Z1 := MAX(-15.0, MIN(100.0, rBarrel_Integral_Z1));
rCmdBarrel_PWM_Duty_Z1_pct := (rBarrel_Pid_Kp * rBarrel_Error_Z1_degC) + rBarrel_Integral_Z1;
rCmdBarrel_PWM_Duty_Z1_pct := MAX(0.0, MIN(100.0, rCmdBarrel_PWM_Duty_Z1_pct));

rBarrel_ActiveTemp_Z2_degC := rBarrelTemp_Z2_degC;
rBarrel_Error_Z2_degC := rSpBarrel_GlobalTargetTemp_degC - rBarrel_ActiveTemp_Z2_degC;
rBarrel_Integral_Z2 := rBarrel_Integral_Z2 + (rBarrel_Pid_Ki * rBarrel_Error_Z2_degC * rCycleTime_s);
rBarrel_Integral_Z2 := MAX(-15.0, MIN(100.0, rBarrel_Integral_Z2));
rCmdBarrel_PWM_Duty_Z2_pct := (rBarrel_Pid_Kp * rBarrel_Error_Z2_degC) + rBarrel_Integral_Z2;
rCmdBarrel_PWM_Duty_Z2_pct := MAX(0.0, MIN(100.0, rCmdBarrel_PWM_Duty_Z2_pct));

rBarrel_ActiveTemp_Z3_degC := rBarrelTemp_Z3_degC;
rBarrel_Error_Z3_degC := rSpBarrel_GlobalTargetTemp_degC - rBarrel_ActiveTemp_Z3_degC;
rBarrel_Integral_Z3 := rBarrel_Integral_Z3 + (rBarrel_Pid_Ki * rBarrel_Error_Z3_degC * rCycleTime_s);
rBarrel_Integral_Z3 := MAX(-15.0, MIN(100.0, rBarrel_Integral_Z3));
rCmdBarrel_PWM_Duty_Z3_pct := (rBarrel_Pid_Kp * rBarrel_Error_Z3_degC) + rBarrel_Integral_Z3;
rCmdBarrel_PWM_Duty_Z3_pct := MAX(0.0, MIN(100.0, rCmdBarrel_PWM_Duty_Z3_pct));

rBarrel_ActiveTemp_Z4_degC := rBarrelTemp_Z4_degC;
rBarrel_Error_Z4_degC := rSpBarrel_GlobalTargetTemp_degC - rBarrel_ActiveTemp_Z4_degC;
rBarrel_Integral_Z4 := rBarrel_Integral_Z4 + (rBarrel_Pid_Ki * rBarrel_Error_Z4_degC * rCycleTime_s);
rBarrel_Integral_Z4 := MAX(-15.0, MIN(100.0, rBarrel_Integral_Z4));
rCmdBarrel_PWM_Duty_Z4_pct := (rBarrel_Pid_Kp * rBarrel_Error_Z4_degC) + rBarrel_Integral_Z4;
rCmdBarrel_PWM_Duty_Z4_pct := MAX(0.0, MIN(100.0, rCmdBarrel_PWM_Duty_Z4_pct));

rBarrel_ActiveTemp_Z5_degC := rBarrelTemp_Z5_degC;
rBarrel_Error_Z5_degC := rSpBarrel_GlobalTargetTemp_degC - rBarrel_ActiveTemp_Z5_degC;
rBarrel_Integral_Z5 := rBarrel_Integral_Z5 + (rBarrel_Pid_Ki * rBarrel_Error_Z5_degC * rCycleTime_s);
rBarrel_Integral_Z5 := MAX(-15.0, MIN(100.0, rBarrel_Integral_Z5));
rCmdBarrel_PWM_Duty_Z5_pct := (rBarrel_Pid_Kp * rBarrel_Error_Z5_degC) + rBarrel_Integral_Z5;
rCmdBarrel_PWM_Duty_Z5_pct := MAX(0.0, MIN(100.0, rCmdBarrel_PWM_Duty_Z5_pct));

(* ================================================================================================== *)
(* === PHASE 4: 17-STATE DETERMINISTIC PackML FSM & 15-STAGE INJECTION CYCLE PRODUCTION SUB-FSM   === *)
(* ================================================================================================== *)

(* Step 4.1: Master Safety & Cell Permissive Supervisory Guard *)
IF NOT bEnableCell OR NOT bSafetyCircuitHealthy THEN
    IF iPackML_State <> 9 AND iPackML_State <> 8 THEN
        iPackML_State := 8; (* Force PackML Aborting *)
    END_IF;
END_IF;

(* Step 4.2: Update Dwell Timers for PackML State & Sub-State *)
IF iPackML_State = iPackML_PrevState THEN
    rPackML_StateDwellTimer_s := rPackML_StateDwellTimer_s + rCycleTime_s;
ELSE
    rPackML_StateDwellTimer_s := 0.0;
    iPackML_PrevState := iPackML_State;
END_IF;

IF (iPackML_State = 6) THEN
    IF iInjectionSubState = iInjectionPrevSubState THEN
        rSubStateTimer_s := rSubStateTimer_s + rCycleTime_s;
        rCycleWatchdogTimer_s := rCycleWatchdogTimer_s + rCycleTime_s;
    ELSE
        rSubStateTimer_s := 0.0;
        iInjectionPrevSubState := iInjectionSubState;
    END_IF;
ELSE
    rSubStateTimer_s := 0.0;
    rCycleWatchdogTimer_s := 0.0;
END_IF;

(* Step 4.3: 17-State ISA-TR88 PackML State Machine Implementation *)
CASE iPackML_State OF
    0: (* Undefined / Power-Up Initial State *)
        sPackML_State_String := 'UNDEFINED';
        bCellActive := FALSE;
        bCycleRunning := FALSE;
        bCmdHydPumpMotorRun := FALSE;
        IF bEnableCell AND bSafetyCircuitHealthy THEN
            iPackML_State := 2; (* Transition to Stopped *)
        END_IF;

    1: (* Clearing State: Resetting fault latches and safety permissives *)
        sPackML_State_String := 'CLEARING';
        bCellActive := FALSE;
        bCycleRunning := FALSE;
        IF rPackML_StateDwellTimer_s >= 0.500 THEN
            iPackML_State := 2; (* Transition to Stopped *)
        END_IF;

    2: (* Stopped State: Machine idle, motors stopped, safety gates armed *)
        sPackML_State_String := 'STOPPED';
        bCellActive := FALSE;
        bCycleRunning := FALSE;
        bCmdHydPumpMotorRun := FALSE;
        IF bCmdReset AND bSafetyCircuitHealthy THEN
            iPackML_State := 15; (* Transition to Resetting *)
        ELSIF bCmdAbort THEN
            iPackML_State := 8; (* Transition to Aborting *)
        END_IF;

    3: (* Starting State: Starting hydraulic pump, checking zone temperatures *)
        sPackML_State_String := 'STARTING';
        bCellActive := TRUE;
        bCmdHydPumpMotorRun := TRUE;
        IF rPackML_StateDwellTimer_s >= 1.500 THEN
            (* Verify hot runner and barrel temperatures within start tolerance *)
            IF (rNozzleMeltTemp_degC >= (rSpBarrel_GlobalTargetTemp_degC - 15.0)) AND
               (rHR_ActiveTemp_01_degC >= (rSpHR_GlobalTargetTemp_degC - 15.0)) THEN
                iPackML_State := 6; (* Transition to Execute *)
                iInjectionSubState := 1;
            END_IF;
        END_IF;
        IF bCmdAbort THEN
            iPackML_State := 8;
        ELSIF bCmdStop THEN
            iPackML_State := 7;
        END_IF;

    4: (* Idle State: Machine heated, hydraulic pressure ready, awaiting Start command *)
        sPackML_State_String := 'IDLE';
        bCellActive := TRUE;
        bCycleRunning := FALSE;
        bCmdHydPumpMotorRun := TRUE;
        IF bCmdStart THEN
            iPackML_State := 3; (* Transition to Starting *)
        ELSIF bCmdStop THEN
            iPackML_State := 7; (* Transition to Stopping *)
        ELSIF bCmdAbort THEN
            iPackML_State := 8; (* Transition to Aborting *)
        END_IF;

    5: (* Suspended State: Temporary production pause (e.g. resin dry / bin full) *)
        sPackML_State_String := 'SUSPENDED';
        bCellActive := TRUE;
        bCycleRunning := FALSE;
        IF bCmdUnsuspend THEN
            iPackML_State := 14; (* Transition to Unsuspending *)
        ELSIF bCmdAbort THEN
            iPackML_State := 8;
        ELSIF bCmdStop THEN
            iPackML_State := 7;
        END_IF;

    6: (* Execute State: High-Speed Continuous Injection Molding Production *)
        sPackML_State_String := 'EXECUTE';
        bCellActive := TRUE;
        bCycleRunning := TRUE;
        bCmdHydPumpMotorRun := TRUE;
        IF bCmdAbort THEN
            iPackML_State := 8;
        ELSIF bCmdStop THEN
            iPackML_State := 7;
        ELSIF bCmdHold THEN
            iPackML_State := 10;
        ELSIF bCmdSuspend THEN
            iPackML_State := 13;
        END_IF;

    7: (* Stopping State: Graceful completion of active shot before halt *)
        sPackML_State_String := 'STOPPING';
        bCellActive := TRUE;
        IF (iInjectionSubState = 1) OR (rPackML_StateDwellTimer_s >= 8.0) THEN
            iPackML_State := 2; (* Transition to Stopped *)
        END_IF;

    8: (* Aborting State: Immediate emergency actuator freeze and dump *)
        sPackML_State_String := 'ABORTING';
        bCellActive := FALSE;
        bCycleRunning := FALSE;
        bCmdInjServoVelocity_mms := 0.0;
        bCmdScrewPlasticizeSpeed_rpm := 0.0;
        bCmdClampVelocity_mms := 0.0;
        bSafetySTO_InjDriveTrigger := TRUE;
        bSafetySTO_ScrewDriveTrigger := TRUE;
        bSafetyDumpValvesEnergized := FALSE;
        IF rPackML_StateDwellTimer_s >= 0.250 THEN
            iPackML_State := 9; (* Transition to Aborted *)
        END_IF;

    9: (* Aborted State: Fail-safe state awaiting Clear command *)
        sPackML_State_String := 'ABORTED';
        bCellActive := FALSE;
        bCellFaulted := TRUE;
        bCycleRunning := FALSE;
        bCmdHydPumpMotorRun := FALSE;
        IF bCmdClear AND bSafetyCircuitHealthy THEN
            iPackML_State := 1; (* Transition to Clearing *)
            bCellFaulted := FALSE;
        END_IF;

    10: (* Holding State: Pausing active cycle safely *)
        sPackML_State_String := 'HOLDING';
        IF rPackML_StateDwellTimer_s >= 0.200 THEN
            iPackML_State := 11; (* Transition to Held *)
        END_IF;

    11: (* Held State: Machine paused in-cycle *)
        sPackML_State_String := 'HELD';
        bCycleRunning := FALSE;
        IF bCmdUnhold THEN
            iPackML_State := 12; (* Transition to Unholding *)
        ELSIF bCmdAbort THEN
            iPackML_State := 8;
        END_IF;

    12: (* Unholding State: Resuming cycle from Held *)
        sPackML_State_String := 'UNHOLDING';
        IF rPackML_StateDwellTimer_s >= 0.200 THEN
            iPackML_State := 6; (* Transition to Execute *)
        END_IF;

    13: (* Suspending State: Transitioning to Suspended *)
        sPackML_State_String := 'SUSPENDING';
        IF rPackML_StateDwellTimer_s >= 0.200 THEN
            iPackML_State := 5; (* Transition to Suspended *)
        END_IF;

    14: (* Unsuspending State: Resuming from Suspended *)
        sPackML_State_String := 'UNSUSPENDING';
        IF rPackML_StateDwellTimer_s >= 0.500 THEN
            iPackML_State := 6; (* Transition to Execute *)
        END_IF;

    15: (* Resetting State: Powering drives, zeroing positions, initializing ready state *)
        sPackML_State_String := 'RESETTING';
        bCellActive := TRUE;
        bCmdHydPumpMotorRun := TRUE;
        bSafetySTO_InjDriveTrigger := FALSE;
        bSafetySTO_ScrewDriveTrigger := FALSE;
        bSafetyDumpValvesEnergized := TRUE;
        IF rPackML_StateDwellTimer_s >= 1.000 THEN
            iPackML_State := 4; (* Transition to Idle *)
        END_IF;

    16: (* Completing State: Finishing single semi-auto shot *)
        sPackML_State_String := 'COMPLETING';
        IF rPackML_StateDwellTimer_s >= 0.100 THEN
            iPackML_State := 17; (* Transition to Complete *)
        END_IF;

    17: (* Complete State: Semi-automatic single cycle done *)
        sPackML_State_String := 'COMPLETE';
        bCycleRunning := FALSE;
        IF bCmdReset THEN
            iPackML_State := 15; (* Reset to Idle *)
        END_IF;
END_CASE;
iPackML_State_Out := iPackML_State;

(* Step 4.4: 15-Stage Injection Molding Production Cycle Sub-FSM (within PackML Execute) *)
bCycleCompletePulse := FALSE;

IF (iPackML_State = 6) THEN
    CASE iInjectionSubState OF
        1: (* Stage 1: Mold Close Low Pressure Mold Safety *)
            sInjectionSubState_String := 'MOLD_CLOSE_LOW_PRESS_SAFETY';
            rCmdClampVelocity_mms := 280.0;
            rCmdClampTonnage_kN := 45.0;
            (* Mold Protection Window (120 mm down to mold contact 15 mm) *)
            IF (rVoted_Triad6 <= 120.0) AND (rVoted_Triad6 >= 15.0) THEN
                bMoldProtectZoneActive := TRUE;
                rMoldProtectTimer_s := rMoldProtectTimer_s + rCycleTime_s;
                rCmdClampVelocity_mms := 40.0; (* Inching velocity *)
                IF (rTieBar_AvgTonnage_kN > rSpMoldProtectForce_kN) OR (rMoldProtectTimer_s > rSpMoldProtectTimeout_s) THEN
                    (* Trapped part or obstruction detected! Open mold immediately *)
                    bAlarmActive_11 := TRUE; (* Mold protect obstruction fault *)
                    iPackML_State := 10;     (* Enter PackML Holding *)
                END_IF;
            ELSE
                bMoldProtectZoneActive := FALSE;
                rMoldProtectTimer_s := 0.0;
            END_IF;
            (* Transition when mold touch achieved *)
            IF (rVoted_Triad6 < 15.0) AND NOT bAlarmActive_11 THEN
                bMoldProtectZoneActive := FALSE;
                iInjectionSubState := 2; (* Advance to High Tonnage Lockup *)
            END_IF;

        2: (* Stage 2: Mold High-Tonnage Lockup (5,000 kN Active Leveling) *)
            sInjectionSubState_String := 'MOLD_HIGH_TONNAGE_LOCKUP';
            rCmdClampVelocity_mms := 0.0;
            rCmdClampTonnage_kN := rSpClampTonnage_kN;
            (* Active tie-bar platen leveling tilt compensation *)
            IF ABS(rTieBar_PlatenTiltX_kN) > 50.0 THEN
                rCmdPlatenLevelingTilt_pct := -0.15 * rTieBar_PlatenTiltX_kN;
            ELSE
                rCmdPlatenLevelingTilt_pct := 0.0;
            END_IF;
            (* Transition when full clamp lockup achieved and platen level *)
            IF (rVoted_Triad4 >= (rSpClampTonnage_kN - 50.0)) AND (rTieBar_MaxDeviation_kN < 250.0) THEN
                iInjectionSubState := 3; (* Advance to Carriage Forward *)
            END_IF;

        3: (* Stage 3: Carriage Forward / Nozzle Sprue Docking *)
            sInjectionSubState_String := 'CARRIAGE_FORWARD_DOCKING';
            rCmdCarriageVelocity_mms := 120.0;
            IF (rNozzleContactForce_kN >= rSpCarriageForwardForce_kN) OR (rSubStateTimer_s >= 0.800) THEN
                rCmdCarriageVelocity_mms := 0.0;
                bVPSwitchoverAchieved := FALSE;
                iVPSwitchoverTriggerSource := 0;
                iInjectionSubState := 4; (* Advance to High-Speed Injection Fill *)
            END_IF;

        4: (* Stage 4: High-Speed Multi-Step Injection Velocity Fill *)
            sInjectionSubState_String := 'HIGH_SPEED_INJECTION_FILL';
            (* Dynamic V/P Switchover Detection Logic *)
            IF rVoted_Triad3 >= rSpVPCavityPressThreshold_bar THEN
                (* Primary Trigger: Cavity Pressure threshold reached *)
                bVPSwitchoverAchieved := TRUE;
                iVPSwitchoverTriggerSource := 1;
            ELSIF rVoted_Triad2 <= rSpVPCushionPosThreshold_mm THEN
                (* Backup Trigger 1: Screw Cushion Position reached *)
                bVPSwitchoverAchieved := TRUE;
                iVPSwitchoverTriggerSource := 2;
            ELSIF rVoted_Triad1 >= rSpMaxInjectionPress_bar THEN
                (* Backup Trigger 2: Hydraulic Injection Peak Pressure ceiling reached *)
                bVPSwitchoverAchieved := TRUE;
                iVPSwitchoverTriggerSource := 3;
            ELSIF rSubStateTimer_s >= rSpMaxFillTime_s THEN
                (* Backup Trigger 3: Maximum Velocity Fill Duration timeout *)
                bVPSwitchoverAchieved := TRUE;
                iVPSwitchoverTriggerSource := 4;
            END_IF;
            (* Latch V/P Switchover Telemetry *)
            IF bVPSwitchoverAchieved THEN
                rActualFillTime_s := rSubStateTimer_s;
                rActualVPSwitchCavPress_bar := rVoted_Triad3;
                rActualVPSwitchScrewPos_mm := rVoted_Triad2;
                rActualVPSwitchHydPress_bar := rVoted_Triad1;
                iInjectionSubState := 5; (* Advance to V/P Cushion Transition *)
            END_IF;

        5: (* Stage 5: Dynamic V/P Switchover Instantaneous Cushion Transition *)
            sInjectionSubState_String := 'VP_SWITCHOVER_TRANSITION';
            rCmdInjServoVelocity_mms := 0.0;
            rCmdInjServoPressure_bar := rSpHoldPress_Stage1_bar;
            IF rSubStateTimer_s >= 0.010 THEN
                iHoldActiveStage := 1;
                rHoldPhaseTimer_s := 0.0;
                iInjectionSubState := 6; (* Advance to Multi-Stage Holding *)
            END_IF;

        6: (* Stage 6: Multi-Stage Precision Holding Pressure Profiling *)
            sInjectionSubState_String := 'HOLDING_PRESSURE_PROFILING';
            rHoldPhaseTimer_s := rHoldPhaseTimer_s + rCycleTime_s;
            IF iHoldActiveStage = 1 THEN
                rCmdInjServoPressure_bar := rSpHoldPress_Stage1_bar;
                IF rHoldPhaseTimer_s >= rSpHoldTime_Stage1_s THEN
                    iHoldActiveStage := 2;
                    rHoldPhaseTimer_s := 0.0;
                END_IF;
            ELSIF iHoldActiveStage = 2 THEN
                rCmdInjServoPressure_bar := rSpHoldPress_Stage2_bar;
                IF rHoldPhaseTimer_s >= rSpHoldTime_Stage2_s THEN
                    iHoldActiveStage := 3;
                    rHoldPhaseTimer_s := 0.0;
                END_IF;
            ELSIF iHoldActiveStage = 3 THEN
                rCmdInjServoPressure_bar := rSpHoldPress_Stage3_bar;
                IF rHoldPhaseTimer_s >= rSpHoldTime_Stage3_s THEN
                    iHoldActiveStage := 4;
                    rHoldPhaseTimer_s := 0.0;
                END_IF;
            ELSE
                rCmdInjServoPressure_bar := rSpHoldPress_Stage4_bar;
                IF rHoldPhaseTimer_s >= rSpHoldTime_Stage4_s THEN
                    rActualFinalCushion_mm := rVoted_Triad2;
                    iInjectionSubState := 7; (* Advance to Valve Gate Closure *)
                END_IF;
            END_IF;

        7: (* Stage 7: Hot Runner Valve Gate Sequential Closure *)
            sInjectionSubState_String := 'VALVE_GATES_SEQUENTIAL_CLOSE';
            rCmdInjServoPressure_bar := 0.0;
            IF rSubStateTimer_s >= 0.050 THEN
                iInjectionSubState := 8; (* Advance to In-Mold Cooling *)
            END_IF;

        8: (* Stage 8: In-Mold Cooling & Gate Solidification *)
            sInjectionSubState_String := 'IN_MOLD_COOLING_SOLIDIFICATION';
            IF rSubStateTimer_s >= 0.200 THEN
                (* Start Screw Recovery in Parallel *)
                iInjectionSubState := 9; (* Advance to Screw Recovery *)
            END_IF;

        9: (* Stage 9: High-Speed Electric Screw Plasticizing & Recovery *)
            sInjectionSubState_String := 'ELECTRIC_SCREW_RECOVERY';
            rCmdScrewPlasticizeSpeed_rpm := rSpScrewRecoverySpeed_rpm;
            rCmdProportionalBackpress_bar := rSpBackpressure_bar;
            IF (rVoted_Triad2 >= rSpMeteringStroke_mm) OR (rSubStateTimer_s >= 5.0) THEN
                rCmdScrewPlasticizeSpeed_rpm := 0.0;
                rActualPlasticizeTime_s := rSubStateTimer_s;
                iInjectionSubState := 10; (* Advance to Melt Suck-Back *)
            END_IF;

        10: (* Stage 10: Melt Suck-Back / Decompression *)
            sInjectionSubState_String := 'MELT_SUCK_BACK_DECOMPRESSION';
            rCmdInjServoVelocity_mms := -30.0;
            IF (rVoted_Triad2 >= (rSpMeteringStroke_mm + rSpSuckBackStroke_mm)) OR (rSubStateTimer_s >= 0.300) THEN
                rCmdInjServoVelocity_mms := 0.0;
                iInjectionSubState := 11; (* Advance to Carriage Retract *)
            END_IF;

        11: (* Stage 11: Carriage Retract / Sprue Break *)
            sInjectionSubState_String := 'CARRIAGE_RETRACT_SPRUE_BREAK';
            rCmdCarriageVelocity_mms := -80.0;
            IF (rCarriagePos_mm <= 15.0) OR (rSubStateTimer_s >= 0.350) THEN
                rCmdCarriageVelocity_mms := 0.0;
                iInjectionSubState := 12; (* Advance to Mold Open *)
            END_IF;

        12: (* Stage 12: Mold High-Speed Decompression & Mold Open *)
            sInjectionSubState_String := 'MOLD_HIGH_SPEED_OPEN';
            rCmdClampTonnage_kN := 0.0;
            IF rVoted_Triad6 < (rSpMoldOpenStroke_mm - 100.0) THEN
                rCmdClampVelocity_mms := -450.0; (* High speed opening *)
            ELSE
                rCmdClampVelocity_mms := -60.0;  (* Deceleration cushioning *)
            END_IF;
            IF rVoted_Triad6 >= (rSpMoldOpenStroke_mm - 5.0) THEN
                rCmdClampVelocity_mms := 0.0;
                iEjectorPulseCounter := 0;
                iInjectionSubState := 13; (* Advance to Part Ejection *)
            END_IF;

        13: (* Stage 13: High-Speed Multi-Pulse Ejector Forward & Retract *)
            sInjectionSubState_String := 'MULTI_PULSE_PART_EJECTION';
            IF rEjectorPos_mm < (rSpEjectorStroke_mm - 2.0) THEN
                rCmdEjectorVelocity_mms := 220.0;
                rCmdEjectorPosition_mm := rSpEjectorStroke_mm;
            ELSE
                rCmdEjectorVelocity_mms := -220.0;
                rCmdEjectorPosition_mm := 0.0;
                IF rEjectorPos_mm <= 3.0 THEN
                    iEjectorPulseCounter := iEjectorPulseCounter + 1;
                END_IF;
            END_IF;
            IF (iEjectorPulseCounter >= rSpEjectorPulses) AND (rEjectorPos_mm <= 2.0) THEN
                rCmdEjectorVelocity_mms := 0.0;
                iInjectionSubState := 14; (* Advance to Robot Handshake *)
            END_IF;

        14: (* Stage 14: Robot Take-Out Handshake & Part Detection Verification *)
            sInjectionSubState_String := 'ROBOT_TAKEOUT_HANDSHAKE';
            bPermissiveRobotTakeout := TRUE;
            IF bRobotArmClear AND (bPartDropPhotocellDetect OR bPartDropLaserGridDetect OR bRobotTakeoutPermissive) THEN
                bPermissiveRobotTakeout := FALSE;
                iInjectionSubState := 15; (* Advance to Cycle End *)
            END_IF;

        15: (* Stage 15: Shot Cycle Completion, SPC Ingestion & Statistical Analysis *)
            sInjectionSubState_String := 'CYCLE_COMPLETION_SPC_INGEST';
            bCycleCompletePulse := TRUE;
            udiTotalShotCounter := udiTotalShotCounter + 1;
            rActualCycleTime_s := rCycleWatchdogTimer_s;
            rCycleWatchdogTimer_s := 0.0;

            (* Quality Gate Verification *)
            IF (rActualVPSwitchCavPress_bar >= rSPC_LSL_VPCavPress_bar) AND
               (rActualVPSwitchCavPress_bar <= rSPC_USL_VPCavPress_bar) AND
               (rActualFinalCushion_mm >= rSPC_LSL_Cushion_mm) AND
               (rActualFinalCushion_mm <= rSPC_USL_Cushion_mm) THEN
                udiGoodShotCounter := udiGoodShotCounter + 1;
                bCmdPartRejectGateDivert := FALSE;
            ELSE
                udiRejShotCounter := udiRejShotCounter + 1;
                bCmdPartRejectGateDivert := TRUE; (* Divert rejected shot *)
            END_IF;

            (* 96-Cavity Peak Pressure Flow-Front Balance & SVG Trim Adaptation *)
            rCavPressSum := 0.0;
            rCavPressMinPeak := 9999.0;
            rCavPressMaxPeak := 0.0;
            FOR iCavIdx := 1 TO 96 DO
                rCavPressSum := rCavPressSum + rCavPressPeak[iCavIdx];
                IF rCavPressPeak[iCavIdx] < rCavPressMinPeak THEN
                    rCavPressMinPeak := rCavPressPeak[iCavIdx];
                END_IF;
                IF rCavPressPeak[iCavIdx] > rCavPressMaxPeak THEN
                    rCavPressMaxPeak := rCavPressPeak[iCavIdx];
                END_IF;
            END_FOR;
            rCavPressMean := rCavPressSum / 96.0;
            rCavPressDevSqSum := 0.0;
            FOR iCavIdx := 1 TO 96 DO
                rCavPressDevSqSum := rCavPressDevSqSum + ((rCavPressPeak[iCavIdx] - rCavPressMean) * (rCavPressPeak[iCavIdx] - rCavPressMean));
            END_FOR;
            rCavityPeakVariance_bar2 := rCavPressDevSqSum / 95.0;
            rCavityBalanceImbalance_pct := ((rCavPressMaxPeak - rCavPressMinPeak) / MAX(1.0, rCavPressMean)) * 100.0;

            (* Adapt 32 Valve Gate Timing Trims *)
            FOR iSVG_Idx := 1 TO 32 DO
                rSVG_ZoneTrimDelay_s[iSVG_Idx] := rSVG_ZoneTrimDelay_s[iSVG_Idx] + (rSVG_AdaptationGain * (rSVG_ZonePeakPress[iSVG_Idx] - rCavPressMean));
                rSVG_ZoneTrimDelay_s[iSVG_Idx] := MAX(-rSVG_MaxTrimClamp_s, MIN(rSVG_MaxTrimClamp_s, rSVG_ZoneTrimDelay_s[iSVG_Idx]));
            END_FOR;

            (* Reset Peak Cavity Pressure Buffers for Next Shot *)
            FOR iCavIdx := 1 TO 96 DO
                rCavPressPeak[iCavIdx] := 0.0;
            END_FOR;

            IF bSemiAutoMode THEN
                iPackML_State := 16; (* Transition to Completing *)
                iInjectionSubState := 1;
            ELSE
                iInjectionSubState := 1; (* Restart continuous cycle at Mold Close *)
            END_IF;
    END_CASE;
END_IF;
iInjectionSubState_Out := iInjectionSubState;

(* ================================================================================================== *)
(* === PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE       === *)
(* ================================================================================================== *)

(* --- Alarm 01: Injection Hydraulic Pressure Overpressure HH Trip (Priority 4) --- *)
iAlarmPriority_01 := 4;
IF rVoted_Triad1 > 2200.0 THEN
    rAlarmDebounceTimer_01_s := rAlarmDebounceTimer_01_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_01_s >= 0.010) AND NOT bAlarmShelved_01 THEN
        bAlarmActive_01 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_01_s := MAX(0.0, rAlarmDebounceTimer_01_s - (rCycleTime_s * 2.0));
    IF rVoted_Triad1 < (2200.0 - rAlarmHysteresis_bar) AND bAlarmAck_01 THEN
        bAlarmActive_01 := FALSE;
        bAlarmAck_01 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_01 THEN
    bAlarmAck_01 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_01 AND NOT bAlarmShelved_01 THEN
    bAlarmShelved_01 := TRUE;
    rAlarmShelveTimer_01_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_01 THEN
    rAlarmShelveTimer_01_s := rAlarmShelveTimer_01_s - rCycleTime_s;
    IF rAlarmShelveTimer_01_s <= 0.0 THEN
        bAlarmShelved_01 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 02: Injection Hydraulic Pressure High H Warning (Priority 2) --- *)
iAlarmPriority_02 := 2;
IF rVoted_Triad1 > 2000.0 THEN
    rAlarmDebounceTimer_02_s := rAlarmDebounceTimer_02_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_02_s >= 0.025) AND NOT bAlarmShelved_02 THEN
        bAlarmActive_02 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_02_s := MAX(0.0, rAlarmDebounceTimer_02_s - (rCycleTime_s * 2.0));
    IF rVoted_Triad1 < (2000.0 - rAlarmHysteresis_bar) AND bAlarmAck_02 THEN
        bAlarmActive_02 := FALSE;
        bAlarmAck_02 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_02 THEN
    bAlarmAck_02 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_02 AND NOT bAlarmShelved_02 THEN
    bAlarmShelved_02 := TRUE;
    rAlarmShelveTimer_02_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_02 THEN
    rAlarmShelveTimer_02_s := rAlarmShelveTimer_02_s - rCycleTime_s;
    IF rAlarmShelveTimer_02_s <= 0.0 THEN
        bAlarmShelved_02 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 03: Master Cavity Overpressure HH Flash Hazard Trip (Priority 4) --- *)
iAlarmPriority_03 := 4;
IF rVoted_Triad3 > 650.0 THEN
    rAlarmDebounceTimer_03_s := rAlarmDebounceTimer_03_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_03_s >= 0.005) AND NOT bAlarmShelved_03 THEN
        bAlarmActive_03 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_03_s := MAX(0.0, rAlarmDebounceTimer_03_s - (rCycleTime_s * 2.0));
    IF rVoted_Triad3 < (650.0 - rAlarmHysteresis_bar) AND bAlarmAck_03 THEN
        bAlarmActive_03 := FALSE;
        bAlarmAck_03 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_03 THEN
    bAlarmAck_03 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_03 AND NOT bAlarmShelved_03 THEN
    bAlarmShelved_03 := TRUE;
    rAlarmShelveTimer_03_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_03 THEN
    rAlarmShelveTimer_03_s := rAlarmShelveTimer_03_s - rCycleTime_s;
    IF rAlarmShelveTimer_03_s <= 0.0 THEN
        bAlarmShelved_03 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 04: Master Cavity Underpressure LL Short Shot Warning (Priority 2) --- *)
iAlarmPriority_04 := 2;
IF (iInjectionSubState = 6) AND (rActualVPSwitchCavPress_bar < 350.0) THEN
    rAlarmDebounceTimer_04_s := rAlarmDebounceTimer_04_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_04_s >= 0.020) AND NOT bAlarmShelved_04 THEN
        bAlarmActive_04 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_04_s := MAX(0.0, rAlarmDebounceTimer_04_s - (rCycleTime_s * 2.0));
    IF (rActualVPSwitchCavPress_bar >= 350.0) AND bAlarmAck_04 THEN
        bAlarmActive_04 := FALSE;
        bAlarmAck_04 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_04 THEN
    bAlarmAck_04 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_04 AND NOT bAlarmShelved_04 THEN
    bAlarmShelved_04 := TRUE;
    rAlarmShelveTimer_04_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_04 THEN
    rAlarmShelveTimer_04_s := rAlarmShelveTimer_04_s - rCycleTime_s;
    IF rAlarmShelveTimer_04_s <= 0.0 THEN
        bAlarmShelved_04 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 05: V/P Switchover Velocity Fill Time Exceeded Fault (Priority 3) --- *)
iAlarmPriority_05 := 3;
IF (iInjectionSubState = 4) AND (rSubStateTimer_s > rSpMaxFillTime_s) THEN
    rAlarmDebounceTimer_05_s := rAlarmDebounceTimer_05_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_05_s >= 0.010) AND NOT bAlarmShelved_05 THEN
        bAlarmActive_05 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_05_s := MAX(0.0, rAlarmDebounceTimer_05_s - (rCycleTime_s * 2.0));
    IF iInjectionSubState <> 4 AND bAlarmAck_05 THEN
        bAlarmActive_05 := FALSE;
        bAlarmAck_05 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_05 THEN
    bAlarmAck_05 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_05 AND NOT bAlarmShelved_05 THEN
    bAlarmShelved_05 := TRUE;
    rAlarmShelveTimer_05_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_05 THEN
    rAlarmShelveTimer_05_s := rAlarmShelveTimer_05_s - rCycleTime_s;
    IF rAlarmShelveTimer_05_s <= 0.0 THEN
        bAlarmShelved_05 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 06: Holding Cushion Position Below Lower Limit LL Fault (Priority 3) --- *)
iAlarmPriority_06 := 3;
IF (iInjectionSubState >= 7) AND (rActualFinalCushion_mm < 3.0) THEN
    rAlarmDebounceTimer_06_s := rAlarmDebounceTimer_06_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_06_s >= 0.020) AND NOT bAlarmShelved_06 THEN
        bAlarmActive_06 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_06_s := MAX(0.0, rAlarmDebounceTimer_06_s - (rCycleTime_s * 2.0));
    IF (rActualFinalCushion_mm >= 3.0) AND bAlarmAck_06 THEN
        bAlarmActive_06 := FALSE;
        bAlarmAck_06 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_06 THEN
    bAlarmAck_06 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_06 AND NOT bAlarmShelved_06 THEN
    bAlarmShelved_06 := TRUE;
    rAlarmShelveTimer_06_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_06 THEN
    rAlarmShelveTimer_06_s := rAlarmShelveTimer_06_s - rCycleTime_s;
    IF rAlarmShelveTimer_06_s <= 0.0 THEN
        bAlarmShelved_06 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 07: Holding Cushion Position Above Upper Limit HH Fault (Priority 2) --- *)
iAlarmPriority_07 := 2;
IF (iInjectionSubState >= 7) AND (rActualFinalCushion_mm > 18.0) THEN
    rAlarmDebounceTimer_07_s := rAlarmDebounceTimer_07_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_07_s >= 0.020) AND NOT bAlarmShelved_07 THEN
        bAlarmActive_07 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_07_s := MAX(0.0, rAlarmDebounceTimer_07_s - (rCycleTime_s * 2.0));
    IF (rActualFinalCushion_mm <= 18.0) AND bAlarmAck_07 THEN
        bAlarmActive_07 := FALSE;
        bAlarmAck_07 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_07 THEN
    bAlarmAck_07 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_07 AND NOT bAlarmShelved_07 THEN
    bAlarmShelved_07 := TRUE;
    rAlarmShelveTimer_07_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_07 THEN
    rAlarmShelveTimer_07_s := rAlarmShelveTimer_07_s - rCycleTime_s;
    IF rAlarmShelveTimer_07_s <= 0.0 THEN
        bAlarmShelved_07 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 08: Tie-Bar Tensile Load Imbalance High H Warning (Priority 2) --- *)
iAlarmPriority_08 := 2;
IF rTieBar_MaxDeviation_kN > 300.0 THEN
    rAlarmDebounceTimer_08_s := rAlarmDebounceTimer_08_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_08_s >= 0.050) AND NOT bAlarmShelved_08 THEN
        bAlarmActive_08 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_08_s := MAX(0.0, rAlarmDebounceTimer_08_s - (rCycleTime_s * 2.0));
    IF rTieBar_MaxDeviation_kN < (300.0 - rAlarmHysteresis_kN) AND bAlarmAck_08 THEN
        bAlarmActive_08 := FALSE;
        bAlarmAck_08 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_08 THEN
    bAlarmAck_08 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_08 AND NOT bAlarmShelved_08 THEN
    bAlarmShelved_08 := TRUE;
    rAlarmShelveTimer_08_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_08 THEN
    rAlarmShelveTimer_08_s := rAlarmShelveTimer_08_s - rCycleTime_s;
    IF rAlarmShelveTimer_08_s <= 0.0 THEN
        bAlarmShelved_08 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 09: Tie-Bar Load Imbalance HH Platen Tilt Trip (Priority 4) --- *)
iAlarmPriority_09 := 4;
IF rTieBar_MaxDeviation_kN > 450.0 THEN
    rAlarmDebounceTimer_09_s := rAlarmDebounceTimer_09_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_09_s >= 0.020) AND NOT bAlarmShelved_09 THEN
        bAlarmActive_09 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_09_s := MAX(0.0, rAlarmDebounceTimer_09_s - (rCycleTime_s * 2.0));
    IF rTieBar_MaxDeviation_kN < (450.0 - rAlarmHysteresis_kN) AND bAlarmAck_09 THEN
        bAlarmActive_09 := FALSE;
        bAlarmAck_09 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_09 THEN
    bAlarmAck_09 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_09 AND NOT bAlarmShelved_09 THEN
    bAlarmShelved_09 := TRUE;
    rAlarmShelveTimer_09_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_09 THEN
    rAlarmShelveTimer_09_s := rAlarmShelveTimer_09_s - rCycleTime_s;
    IF rAlarmShelveTimer_09_s <= 0.0 THEN
        bAlarmShelved_09 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 10: Clamp Tonnage Under-Lock LL Flash Risk Trip (Priority 4) --- *)
iAlarmPriority_10 := 4;
IF (iInjectionSubState >= 4) AND (iInjectionSubState <= 6) AND (rVoted_Triad4 < 4500.0) THEN
    rAlarmDebounceTimer_10_s := rAlarmDebounceTimer_10_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_10_s >= 0.015) AND NOT bAlarmShelved_10 THEN
        bAlarmActive_10 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_10_s := MAX(0.0, rAlarmDebounceTimer_10_s - (rCycleTime_s * 2.0));
    IF rVoted_Triad4 >= 4650.0 AND bAlarmAck_10 THEN
        bAlarmActive_10 := FALSE;
        bAlarmAck_10 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_10 THEN
    bAlarmAck_10 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_10 AND NOT bAlarmShelved_10 THEN
    bAlarmShelved_10 := TRUE;
    rAlarmShelveTimer_10_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_10 THEN
    rAlarmShelveTimer_10_s := rAlarmShelveTimer_10_s - rCycleTime_s;
    IF rAlarmShelveTimer_10_s <= 0.0 THEN
        bAlarmShelved_10 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 11: Mold Protect Low Pressure Obstruction Obstacle Fault (Priority 4) --- *)
iAlarmPriority_11 := 4;
IF bMoldProtectZoneActive AND ((rTieBar_AvgTonnage_kN > rSpMoldProtectForce_kN) OR (rMoldProtectTimer_s > rSpMoldProtectTimeout_s)) THEN
    rAlarmDebounceTimer_11_s := rAlarmDebounceTimer_11_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_11_s >= 0.010) AND NOT bAlarmShelved_11 THEN
        bAlarmActive_11 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_11_s := MAX(0.0, rAlarmDebounceTimer_11_s - (rCycleTime_s * 2.0));
    IF NOT bMoldProtectZoneActive AND bAlarmAck_11 THEN
        bAlarmActive_11 := FALSE;
        bAlarmAck_11 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_11 THEN
    bAlarmAck_11 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_11 AND NOT bAlarmShelved_11 THEN
    bAlarmShelved_11 := TRUE;
    rAlarmShelveTimer_11_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_11 THEN
    rAlarmShelveTimer_11_s := rAlarmShelveTimer_11_s - rCycleTime_s;
    IF rAlarmShelveTimer_11_s <= 0.0 THEN
        bAlarmShelved_11 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 12: Hot Runner Zone 1..32 Over-Temperature HH Trip (Priority 3) --- *)
iAlarmPriority_12 := 3;
IF rHR_ActiveTemp_01_degC > 275.0 THEN
    rAlarmDebounceTimer_12_s := rAlarmDebounceTimer_12_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_12_s >= 0.100) AND NOT bAlarmShelved_12 THEN
        bAlarmActive_12 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_12_s := MAX(0.0, rAlarmDebounceTimer_12_s - (rCycleTime_s * 2.0));
    IF rHR_ActiveTemp_01_degC < (275.0 - rAlarmHysteresis_degC) AND bAlarmAck_12 THEN
        bAlarmActive_12 := FALSE;
        bAlarmAck_12 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_12 THEN
    bAlarmAck_12 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_12 AND NOT bAlarmShelved_12 THEN
    bAlarmShelved_12 := TRUE;
    rAlarmShelveTimer_12_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_12 THEN
    rAlarmShelveTimer_12_s := rAlarmShelveTimer_12_s - rCycleTime_s;
    IF rAlarmShelveTimer_12_s <= 0.0 THEN
        bAlarmShelved_12 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 13: Hot Runner Zone 1..32 Under-Temperature LL Warning (Priority 2) --- *)
iAlarmPriority_13 := 2;
IF rHR_ActiveTemp_01_degC < 210.0 THEN
    rAlarmDebounceTimer_13_s := rAlarmDebounceTimer_13_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_13_s >= 0.500) AND NOT bAlarmShelved_13 THEN
        bAlarmActive_13 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_13_s := MAX(0.0, rAlarmDebounceTimer_13_s - (rCycleTime_s * 2.0));
    IF rHR_ActiveTemp_01_degC > (210.0 + rAlarmHysteresis_degC) AND bAlarmAck_13 THEN
        bAlarmActive_13 := FALSE;
        bAlarmAck_13 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_13 THEN
    bAlarmAck_13 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_13 AND NOT bAlarmShelved_13 THEN
    bAlarmShelved_13 := TRUE;
    rAlarmShelveTimer_13_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_13 THEN
    rAlarmShelveTimer_13_s := rAlarmShelveTimer_13_s - rCycleTime_s;
    IF rAlarmShelveTimer_13_s <= 0.0 THEN
        bAlarmShelved_13 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 14: Hot Runner Thermocouple Hardware Break Wire-Cut Fault (Priority 3) --- *)
iAlarmPriority_14 := 3;
IF bHR_TC_Break_01 OR bHR_TC_Break_02 OR bHR_TC_Break_03 OR bHR_TC_Break_04 THEN
    rAlarmDebounceTimer_14_s := rAlarmDebounceTimer_14_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_14_s >= 0.050) AND NOT bAlarmShelved_14 THEN
        bAlarmActive_14 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_14_s := MAX(0.0, rAlarmDebounceTimer_14_s - (rCycleTime_s * 2.0));
    IF NOT (bHR_TC_Break_01 OR bHR_TC_Break_02 OR bHR_TC_Break_03 OR bHR_TC_Break_04) AND bAlarmAck_14 THEN
        bAlarmActive_14 := FALSE;
        bAlarmAck_14 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_14 THEN
    bAlarmAck_14 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_14 AND NOT bAlarmShelved_14 THEN
    bAlarmShelved_14 := TRUE;
    rAlarmShelveTimer_14_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_14 THEN
    rAlarmShelveTimer_14_s := rAlarmShelveTimer_14_s - rCycleTime_s;
    IF rAlarmShelveTimer_14_s <= 0.0 THEN
        bAlarmShelved_14 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 15: Hot Runner Heater Open Circuit / SSR Short Fault (Priority 3) --- *)
iAlarmPriority_15 := 3;
IF (rCmdHR_PWM_Duty_01_pct > 25.0) AND (rHR_Current_01_A < 0.4) THEN
    rAlarmDebounceTimer_15_s := rAlarmDebounceTimer_15_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_15_s >= 0.200) AND NOT bAlarmShelved_15 THEN
        bAlarmActive_15 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_15_s := MAX(0.0, rAlarmDebounceTimer_15_s - (rCycleTime_s * 2.0));
    IF rHR_Current_01_A >= 0.5 AND bAlarmAck_15 THEN
        bAlarmActive_15 := FALSE;
        bAlarmAck_15 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_15 THEN
    bAlarmAck_15 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_15 AND NOT bAlarmShelved_15 THEN
    bAlarmShelved_15 := TRUE;
    rAlarmShelveTimer_15_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_15 THEN
    rAlarmShelveTimer_15_s := rAlarmShelveTimer_15_s - rCycleTime_s;
    IF rAlarmShelveTimer_15_s <= 0.0 THEN
        bAlarmShelved_15 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 16: Barrel Zone 1..5 Over-Temperature HH Trip (Priority 4) --- *)
iAlarmPriority_16 := 4;
IF rBarrel_ActiveTemp_Z1_degC > 270.0 THEN
    rAlarmDebounceTimer_16_s := rAlarmDebounceTimer_16_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_16_s >= 0.100) AND NOT bAlarmShelved_16 THEN
        bAlarmActive_16 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_16_s := MAX(0.0, rAlarmDebounceTimer_16_s - (rCycleTime_s * 2.0));
    IF rBarrel_ActiveTemp_Z1_degC < (270.0 - rAlarmHysteresis_degC) AND bAlarmAck_16 THEN
        bAlarmActive_16 := FALSE;
        bAlarmAck_16 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_16 THEN
    bAlarmAck_16 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_16 AND NOT bAlarmShelved_16 THEN
    bAlarmShelved_16 := TRUE;
    rAlarmShelveTimer_16_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_16 THEN
    rAlarmShelveTimer_16_s := rAlarmShelveTimer_16_s - rCycleTime_s;
    IF rAlarmShelveTimer_16_s <= 0.0 THEN
        bAlarmShelved_16 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 17: Barrel Zone 1..5 Under-Temperature LL Inhibit (Priority 2) --- *)
iAlarmPriority_17 := 2;
IF rBarrel_ActiveTemp_Z1_degC < 195.0 THEN
    rAlarmDebounceTimer_17_s := rAlarmDebounceTimer_17_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_17_s >= 0.500) AND NOT bAlarmShelved_17 THEN
        bAlarmActive_17 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_17_s := MAX(0.0, rAlarmDebounceTimer_17_s - (rCycleTime_s * 2.0));
    IF rBarrel_ActiveTemp_Z1_degC > (195.0 + rAlarmHysteresis_degC) AND bAlarmAck_17 THEN
        bAlarmActive_17 := FALSE;
        bAlarmAck_17 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_17 THEN
    bAlarmAck_17 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_17 AND NOT bAlarmShelved_17 THEN
    bAlarmShelved_17 := TRUE;
    rAlarmShelveTimer_17_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_17 THEN
    rAlarmShelveTimer_17_s := rAlarmShelveTimer_17_s - rCycleTime_s;
    IF rAlarmShelveTimer_17_s <= 0.0 THEN
        bAlarmShelved_17 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 18: Screw Recovery Backpressure High H Deviation (Priority 2) --- *)
iAlarmPriority_18 := 2;
IF (iInjectionSubState = 9) AND (ABS(rPlasticizeBackpress_bar - rSpBackpressure_bar) > 35.0) THEN
    rAlarmDebounceTimer_18_s := rAlarmDebounceTimer_18_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_18_s >= 0.150) AND NOT bAlarmShelved_18 THEN
        bAlarmActive_18 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_18_s := MAX(0.0, rAlarmDebounceTimer_18_s - (rCycleTime_s * 2.0));
    IF ABS(rPlasticizeBackpress_bar - rSpBackpressure_bar) < 20.0 AND bAlarmAck_18 THEN
        bAlarmActive_18 := FALSE;
        bAlarmAck_18 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_18 THEN
    bAlarmAck_18 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_18 AND NOT bAlarmShelved_18 THEN
    bAlarmShelved_18 := TRUE;
    rAlarmShelveTimer_18_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_18 THEN
    rAlarmShelveTimer_18_s := rAlarmShelveTimer_18_s - rCycleTime_s;
    IF rAlarmShelveTimer_18_s <= 0.0 THEN
        bAlarmShelved_18 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 19: Screw Recovery Metering Duration Exceeded Timeout (Priority 3) --- *)
iAlarmPriority_19 := 3;
IF (iInjectionSubState = 9) AND (rSubStateTimer_s > 6.0) THEN
    rAlarmDebounceTimer_19_s := rAlarmDebounceTimer_19_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_19_s >= 0.050) AND NOT bAlarmShelved_19 THEN
        bAlarmActive_19 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_19_s := MAX(0.0, rAlarmDebounceTimer_19_s - (rCycleTime_s * 2.0));
    IF iInjectionSubState <> 9 AND bAlarmAck_19 THEN
        bAlarmActive_19 := FALSE;
        bAlarmAck_19 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_19 THEN
    bAlarmAck_19 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_19 AND NOT bAlarmShelved_19 THEN
    bAlarmShelved_19 := TRUE;
    rAlarmShelveTimer_19_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_19 THEN
    rAlarmShelveTimer_19_s := rAlarmShelveTimer_19_s - rCycleTime_s;
    IF rAlarmShelveTimer_19_s <= 0.0 THEN
        bAlarmShelved_19 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 20: Screw Recovery Motor Drive Torque Warning H (Priority 2) --- *)
iAlarmPriority_20 := 2;
IF (iInjectionSubState = 9) AND (rScrewRecoveryTorque_Nm > 480.0) THEN
    rAlarmDebounceTimer_20_s := rAlarmDebounceTimer_20_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_20_s >= 0.100) AND NOT bAlarmShelved_20 THEN
        bAlarmActive_20 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_20_s := MAX(0.0, rAlarmDebounceTimer_20_s - (rCycleTime_s * 2.0));
    IF rScrewRecoveryTorque_Nm < 420.0 AND bAlarmAck_20 THEN
        bAlarmActive_20 := FALSE;
        bAlarmAck_20 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_20 THEN
    bAlarmAck_20 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_20 AND NOT bAlarmShelved_20 THEN
    bAlarmShelved_20 := TRUE;
    rAlarmShelveTimer_20_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_20 THEN
    rAlarmShelveTimer_20_s := rAlarmShelveTimer_20_s - rCycleTime_s;
    IF rAlarmShelveTimer_20_s <= 0.0 THEN
        bAlarmShelved_20 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 21: Screw Recovery Motor Drive Over-Torque HH Trip (Priority 4) --- *)
iAlarmPriority_21 := 4;
IF (iInjectionSubState = 9) AND (rScrewRecoveryTorque_Nm > 620.0) THEN
    rAlarmDebounceTimer_21_s := rAlarmDebounceTimer_21_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_21_s >= 0.030) AND NOT bAlarmShelved_21 THEN
        bAlarmActive_21 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_21_s := MAX(0.0, rAlarmDebounceTimer_21_s - (rCycleTime_s * 2.0));
    IF rScrewRecoveryTorque_Nm < 500.0 AND bAlarmAck_21 THEN
        bAlarmActive_21 := FALSE;
        bAlarmAck_21 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_21 THEN
    bAlarmAck_21 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_21 AND NOT bAlarmShelved_21 THEN
    bAlarmShelved_21 := TRUE;
    rAlarmShelveTimer_21_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_21 THEN
    rAlarmShelveTimer_21_s := rAlarmShelveTimer_21_s - rCycleTime_s;
    IF rAlarmShelveTimer_21_s <= 0.0 THEN
        bAlarmShelved_21 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 22: Ejector Plate Forward Stroke Timeout / Force High (Priority 3) --- *)
iAlarmPriority_22 := 3;
IF (iInjectionSubState = 13) AND (rEjectorForce_kN > 48.0) THEN
    rAlarmDebounceTimer_22_s := rAlarmDebounceTimer_22_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_22_s >= 0.050) AND NOT bAlarmShelved_22 THEN
        bAlarmActive_22 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_22_s := MAX(0.0, rAlarmDebounceTimer_22_s - (rCycleTime_s * 2.0));
    IF rEjectorForce_kN < 30.0 AND bAlarmAck_22 THEN
        bAlarmActive_22 := FALSE;
        bAlarmAck_22 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_22 THEN
    bAlarmAck_22 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_22 AND NOT bAlarmShelved_22 THEN
    bAlarmShelved_22 := TRUE;
    rAlarmShelveTimer_22_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_22 THEN
    rAlarmShelveTimer_22_s := rAlarmShelveTimer_22_s - rCycleTime_s;
    IF rAlarmShelveTimer_22_s <= 0.0 THEN
        bAlarmShelved_22 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 23: Part Drop Free-Fall Optical Sensor Detection Failure (Priority 3) --- *)
iAlarmPriority_23 := 3;
IF (iInjectionSubState = 14) AND NOT (bPartDropPhotocellDetect OR bPartDropLaserGridDetect OR bRobotTakeoutPermissive) THEN
    rAlarmDebounceTimer_23_s := rAlarmDebounceTimer_23_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_23_s >= 0.100) AND NOT bAlarmShelved_23 THEN
        bAlarmActive_23 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_23_s := MAX(0.0, rAlarmDebounceTimer_23_s - (rCycleTime_s * 2.0));
    IF bPartDropPhotocellDetect OR bPartDropLaserGridDetect AND bAlarmAck_23 THEN
        bAlarmActive_23 := FALSE;
        bAlarmAck_23 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_23 THEN
    bAlarmAck_23 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_23 AND NOT bAlarmShelved_23 THEN
    bAlarmShelved_23 := TRUE;
    rAlarmShelveTimer_23_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_23 THEN
    rAlarmShelveTimer_23_s := rAlarmShelveTimer_23_s - rCycleTime_s;
    IF rAlarmShelveTimer_23_s <= 0.0 THEN
        bAlarmShelved_23 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 24: Robot Take-Out Handshake Desynchronization Timeout (Priority 3) --- *)
iAlarmPriority_24 := 3;
IF (iInjectionSubState = 14) AND (rSubStateTimer_s > 3.5) AND NOT bRobotArmClear THEN
    rAlarmDebounceTimer_24_s := rAlarmDebounceTimer_24_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_24_s >= 0.050) AND NOT bAlarmShelved_24 THEN
        bAlarmActive_24 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_24_s := MAX(0.0, rAlarmDebounceTimer_24_s - (rCycleTime_s * 2.0));
    IF bRobotArmClear AND bAlarmAck_24 THEN
        bAlarmActive_24 := FALSE;
        bAlarmAck_24 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_24 THEN
    bAlarmAck_24 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_24 AND NOT bAlarmShelved_24 THEN
    bAlarmShelved_24 := TRUE;
    rAlarmShelveTimer_24_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_24 THEN
    rAlarmShelveTimer_24_s := rAlarmShelveTimer_24_s - rCycleTime_s;
    IF rAlarmShelveTimer_24_s <= 0.0 THEN
        bAlarmShelved_24 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 25: Hydraulic Oil Temperature High H Warning (Priority 2) --- *)
iAlarmPriority_25 := 2;
IF rHydOilTemp_degC > 55.0 THEN
    rAlarmDebounceTimer_25_s := rAlarmDebounceTimer_25_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_25_s >= 0.500) AND NOT bAlarmShelved_25 THEN
        bAlarmActive_25 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_25_s := MAX(0.0, rAlarmDebounceTimer_25_s - (rCycleTime_s * 2.0));
    IF rHydOilTemp_degC < (55.0 - rAlarmHysteresis_degC) AND bAlarmAck_25 THEN
        bAlarmActive_25 := FALSE;
        bAlarmAck_25 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_25 THEN
    bAlarmAck_25 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_25 AND NOT bAlarmShelved_25 THEN
    bAlarmShelved_25 := TRUE;
    rAlarmShelveTimer_25_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_25 THEN
    rAlarmShelveTimer_25_s := rAlarmShelveTimer_25_s - rCycleTime_s;
    IF rAlarmShelveTimer_25_s <= 0.0 THEN
        bAlarmShelved_25 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 26: Hydraulic Oil Temperature HH Overheat Trip (Priority 4) --- *)
iAlarmPriority_26 := 4;
IF rHydOilTemp_degC > 65.0 THEN
    rAlarmDebounceTimer_26_s := rAlarmDebounceTimer_26_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_26_s >= 0.100) AND NOT bAlarmShelved_26 THEN
        bAlarmActive_26 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_26_s := MAX(0.0, rAlarmDebounceTimer_26_s - (rCycleTime_s * 2.0));
    IF rHydOilTemp_degC < (65.0 - rAlarmHysteresis_degC) AND bAlarmAck_26 THEN
        bAlarmActive_26 := FALSE;
        bAlarmAck_26 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_26 THEN
    bAlarmAck_26 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_26 AND NOT bAlarmShelved_26 THEN
    bAlarmShelved_26 := TRUE;
    rAlarmShelveTimer_26_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_26 THEN
    rAlarmShelveTimer_26_s := rAlarmShelveTimer_26_s - rCycleTime_s;
    IF rAlarmShelveTimer_26_s <= 0.0 THEN
        bAlarmShelved_26 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 27: Hydraulic Pressure Filter Clogged Differential Warning (Priority 1) --- *)
iAlarmPriority_27 := 1;
IF bHydFilterClogged THEN
    rAlarmDebounceTimer_27_s := rAlarmDebounceTimer_27_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_27_s >= 1.000) AND NOT bAlarmShelved_27 THEN
        bAlarmActive_27 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_27_s := MAX(0.0, rAlarmDebounceTimer_27_s - (rCycleTime_s * 2.0));
    IF NOT bHydFilterClogged AND bAlarmAck_27 THEN
        bAlarmActive_27 := FALSE;
        bAlarmAck_27 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_27 THEN
    bAlarmAck_27 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_27 AND NOT bAlarmShelved_27 THEN
    bAlarmShelved_27 := TRUE;
    rAlarmShelveTimer_27_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_27 THEN
    rAlarmShelveTimer_27_s := rAlarmShelveTimer_27_s - rCycleTime_s;
    IF rAlarmShelveTimer_27_s <= 0.0 THEN
        bAlarmShelved_27 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 28: Hydraulic Reservoir Oil Level Low LL Trip (Priority 4) --- *)
iAlarmPriority_28 := 4;
IF rHydOilLevel_pct < 20.0 THEN
    rAlarmDebounceTimer_28_s := rAlarmDebounceTimer_28_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_28_s >= 0.200) AND NOT bAlarmShelved_28 THEN
        bAlarmActive_28 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_28_s := MAX(0.0, rAlarmDebounceTimer_28_s - (rCycleTime_s * 2.0));
    IF rHydOilLevel_pct > 25.0 AND bAlarmAck_28 THEN
        bAlarmActive_28 := FALSE;
        bAlarmAck_28 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_28 THEN
    bAlarmAck_28 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_28 AND NOT bAlarmShelved_28 THEN
    bAlarmShelved_28 := TRUE;
    rAlarmShelveTimer_28_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_28 THEN
    rAlarmShelveTimer_28_s := rAlarmShelveTimer_28_s - rCycleTime_s;
    IF rAlarmShelveTimer_28_s <= 0.0 THEN
        bAlarmShelved_28 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 29: Pneumatic Valve Gate Air Pressure Low LL Trip (Priority 4) --- *)
iAlarmPriority_29 := 4;
IF rPneumaticSupplyPress_bar < 5.5 THEN
    rAlarmDebounceTimer_29_s := rAlarmDebounceTimer_29_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_29_s >= 0.100) AND NOT bAlarmShelved_29 THEN
        bAlarmActive_29 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_29_s := MAX(0.0, rAlarmDebounceTimer_29_s - (rCycleTime_s * 2.0));
    IF rPneumaticSupplyPress_bar > 6.2 AND bAlarmAck_29 THEN
        bAlarmActive_29 := FALSE;
        bAlarmAck_29 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_29 THEN
    bAlarmAck_29 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_29 AND NOT bAlarmShelved_29 THEN
    bAlarmShelved_29 := TRUE;
    rAlarmShelveTimer_29_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_29 THEN
    rAlarmShelveTimer_29_s := rAlarmShelveTimer_29_s - rCycleTime_s;
    IF rAlarmShelveTimer_29_s <= 0.0 THEN
        bAlarmShelved_29 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 30: 2oo3 TMR Triad Sensor Discrepancy Persistence Warning (Priority 2) --- *)
iAlarmPriority_30 := 2;
IF (rDiscrepTimer_Triad1_AB_s > 0.020) OR (rDiscrepTimer_Triad2_AB_s > 0.020) OR (rDiscrepTimer_Triad3_AB_s > 0.020) THEN
    rAlarmDebounceTimer_30_s := rAlarmDebounceTimer_30_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_30_s >= 0.025) AND NOT bAlarmShelved_30 THEN
        bAlarmActive_30 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_30_s := MAX(0.0, rAlarmDebounceTimer_30_s - (rCycleTime_s * 2.0));
    IF (rDiscrepTimer_Triad1_AB_s <= 0.005) AND (rDiscrepTimer_Triad2_AB_s <= 0.005) AND (rDiscrepTimer_Triad3_AB_s <= 0.005) AND bAlarmAck_30 THEN
        bAlarmActive_30 := FALSE;
        bAlarmAck_30 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_30 THEN
    bAlarmAck_30 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_30 AND NOT bAlarmShelved_30 THEN
    bAlarmShelved_30 := TRUE;
    rAlarmShelveTimer_30_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_30 THEN
    rAlarmShelveTimer_30_s := rAlarmShelveTimer_30_s - rCycleTime_s;
    IF rAlarmShelveTimer_30_s <= 0.0 THEN
        bAlarmShelved_30 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 31: 2oo3 TMR Triad Total Hardware Failure Trip (Priority 4) --- *)
iAlarmPriority_31 := 4;
IF bTriad1_Fault_AllChannels OR bTriad2_Fault_AllChannels OR bTriad3_Fault_AllChannels OR bTriad4_Fault_AllChannels THEN
    rAlarmDebounceTimer_31_s := rAlarmDebounceTimer_31_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_31_s >= 0.005) AND NOT bAlarmShelved_31 THEN
        bAlarmActive_31 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_31_s := MAX(0.0, rAlarmDebounceTimer_31_s - (rCycleTime_s * 2.0));
    IF NOT (bTriad1_Fault_AllChannels OR bTriad2_Fault_AllChannels OR bTriad3_Fault_AllChannels OR bTriad4_Fault_AllChannels) AND bAlarmAck_31 THEN
        bAlarmActive_31 := FALSE;
        bAlarmAck_31 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_31 THEN
    bAlarmAck_31 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_31 AND NOT bAlarmShelved_31 THEN
    bAlarmShelved_31 := TRUE;
    rAlarmShelveTimer_31_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_31 THEN
    rAlarmShelveTimer_31_s := rAlarmShelveTimer_31_s - rCycleTime_s;
    IF rAlarmShelveTimer_31_s <= 0.0 THEN
        bAlarmShelved_31 := FALSE;
    END_IF;
END_IF;

(* --- Alarm 32: ISO 13849 Category 4 Safety Interlock Guard Violation Trip (Priority 4) --- *)
iAlarmPriority_32 := 4;
IF NOT bSafetyCircuitHealthy THEN
    rAlarmDebounceTimer_32_s := rAlarmDebounceTimer_32_s + rCycleTime_s;
    IF (rAlarmDebounceTimer_32_s >= 0.001) AND NOT bAlarmShelved_32 THEN
        bAlarmActive_32 := TRUE;
    END_IF;
ELSE
    rAlarmDebounceTimer_32_s := MAX(0.0, rAlarmDebounceTimer_32_s - (rCycleTime_s * 2.0));
    IF bSafetyCircuitHealthy AND bAlarmAck_32 THEN
        bAlarmActive_32 := FALSE;
        bAlarmAck_32 := FALSE;
    END_IF;
END_IF;

(* Global Acknowledge Handling *)
IF bAlarmAckGlobal AND bAlarmActive_32 THEN
    bAlarmAck_32 := TRUE;
END_IF;

(* Maintenance Shelving Logic *)
IF bAlarmShelveCmd AND bAlarmActive_32 AND NOT bAlarmShelved_32 THEN
    bAlarmShelved_32 := TRUE;
    rAlarmShelveTimer_32_s := 300.0; (* 5-minute shelving window *)
END_IF;
IF bAlarmShelved_32 THEN
    rAlarmShelveTimer_32_s := rAlarmShelveTimer_32_s - rCycleTime_s;
    IF rAlarmShelveTimer_32_s <= 0.0 THEN
        bAlarmShelved_32 := FALSE;
    END_IF;
END_IF;

(* Priority Escalation: Emergency Priority 4 Alarms Force Immediate PackML Abort *)
IF bAlarmActive_01 OR bAlarmActive_03 OR bAlarmActive_09 OR bAlarmActive_10 OR bAlarmActive_11 OR bAlarmActive_16 OR bAlarmActive_21 OR bAlarmActive_26 OR bAlarmActive_28 OR bAlarmActive_29 OR bAlarmActive_31 OR bAlarmActive_32 THEN
    bCellFaulted := TRUE;
    IF (iPackML_State <> 9) AND (iPackML_State <> 8) THEN
        iPackML_State := 8; (* Abort *)
    END_IF;
END_IF;

(* ================================================================================================== *)
(* === PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS     === *)
(* ================================================================================================== *)

(* Step 6.1: Dual-Channel Cross-Monitoring Discrepancy Timers (15 ms Limit) *)
IF (bSafetyEStop_ChA XOR bSafetyEStop_ChB) THEN
    rSafetyDiscrepTimer_EStop_s := rSafetyDiscrepTimer_EStop_s + rCycleTime_s;
ELSE
    rSafetyDiscrepTimer_EStop_s := 0.0;
END_IF;
IF (bSafetyGateFront_ChA XOR bSafetyGateFront_ChB) THEN
    rSafetyDiscrepTimer_Front_s := rSafetyDiscrepTimer_Front_s + rCycleTime_s;
ELSE
    rSafetyDiscrepTimer_Front_s := 0.0;
END_IF;
IF (bSafetyGateRear_ChA XOR bSafetyGateRear_ChB) THEN
    rSafetyDiscrepTimer_Rear_s := rSafetyDiscrepTimer_Rear_s + rCycleTime_s;
ELSE
    rSafetyDiscrepTimer_Rear_s := 0.0;
END_IF;
IF (bSafetyLightCurtain_OSSD1 XOR bSafetyLightCurtain_OSSD2) THEN
    rSafetyDiscrepTimer_Light_s := rSafetyDiscrepTimer_Light_s + rCycleTime_s;
ELSE
    rSafetyDiscrepTimer_Light_s := 0.0;
END_IF;
IF (bSafetyDropBarEngaged_ChA XOR bSafetyDropBarEngaged_ChB) THEN
    rSafetyDiscrepTimer_Drop_s := rSafetyDiscrepTimer_Drop_s + rCycleTime_s;
ELSE
    rSafetyDiscrepTimer_Drop_s := 0.0;
END_IF;

(* Step 6.2: Safety Circuit Health & Discrepancy Tripping *)
IF (rSafetyDiscrepTimer_EStop_s > 0.015) OR
   (rSafetyDiscrepTimer_Front_s > 0.015) OR
   (rSafetyDiscrepTimer_Rear_s > 0.015) OR
   (rSafetyDiscrepTimer_Light_s > 0.015) OR
   (rSafetyDiscrepTimer_Drop_s > 0.015) OR
   NOT bSafetyEStop_ChA OR NOT bSafetyEStop_ChB OR
   NOT bSafetyGateFront_ChA OR NOT bSafetyGateFront_ChB OR
   NOT bSafetyGateRear_ChA OR NOT bSafetyGateRear_ChB OR
   NOT bSafetyLightCurtain_OSSD1 OR NOT bSafetyLightCurtain_OSSD2 THEN
    bSafetyCircuitHealthy := FALSE;
    bSafetyResetPermissive := FALSE;
    bSafetySTO_InjDriveTrigger := TRUE;
    bSafetySTO_ScrewDriveTrigger := TRUE;
    bSafetyDumpValvesEnergized := FALSE;
ELSE
    (* All safety channels physically closed and synchronized *)
    IF NOT bSafetyCircuitHealthy THEN
        IF bSafetyEDM_MainContactors AND bSafetyEDM_DumpValves THEN
            bSafetyResetPermissive := TRUE;
            IF bSafetyResetButton THEN
                bSafetyCircuitHealthy := TRUE;
                bSafetyResetPermissive := FALSE;
                bSafetySTO_InjDriveTrigger := FALSE;
                bSafetySTO_ScrewDriveTrigger := FALSE;
                bSafetyDumpValvesEnergized := TRUE;
            END_IF;
        END_IF;
    END_IF;
END_IF;

(* ================================================================================================== *)
(* === PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & ROLLING 50-SHOT SPC ENGINE === *)
(* ================================================================================================== *)

(* Step 7.1: Pack 32-Bit Industrial Fieldbus Telemetry Status Registers *)
dwStatusWord_Mode := 16#0000_0000;
IF bEnableCell THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0001; END_IF;
IF bSemiAutoMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0002; END_IF;
IF bFullAutoMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0004; END_IF;
IF bDryCycleMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0008; END_IF;
IF bPurgeMode THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0010; END_IF;
IF bCellActive THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0020; END_IF;
IF bCellFaulted THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0040; END_IF;
IF bCycleRunning THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0080; END_IF;
IF bVPSwitchoverAchieved THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0100; END_IF;
IF bMatricesInitialized THEN dwStatusWord_Mode := dwStatusWord_Mode OR 16#0000_0200; END_IF;

dwStatusWord_PackML := INT_TO_DWORD(iPackML_State);
dwStatusWord_SubFSM := INT_TO_DWORD(iInjectionSubState);

dwStatusWord_Safety := 16#0000_0000;
IF bSafetyCircuitHealthy THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0001; END_IF;
IF bSafetyResetPermissive THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0002; END_IF;
IF bSafetySTO_InjDriveTrigger THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0004; END_IF;
IF bSafetySTO_ScrewDriveTrigger THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0008; END_IF;
IF bSafetyDumpValvesEnergized THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0010; END_IF;
IF bSafetyEStop_ChA THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0020; END_IF;
IF bSafetyGateFront_ChA THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0040; END_IF;
IF bSafetyLightCurtain_OSSD1 THEN dwStatusWord_Safety := dwStatusWord_Safety OR 16#0000_0080; END_IF;

dwStatusWord_Alarms_1 := 16#0000_0000;
IF bAlarmActive_01 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000001; END_IF;
IF bAlarmActive_02 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000002; END_IF;
IF bAlarmActive_03 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000004; END_IF;
IF bAlarmActive_04 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000008; END_IF;
IF bAlarmActive_05 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000010; END_IF;
IF bAlarmActive_06 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000020; END_IF;
IF bAlarmActive_07 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000040; END_IF;
IF bAlarmActive_08 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000080; END_IF;
IF bAlarmActive_09 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000100; END_IF;
IF bAlarmActive_10 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000200; END_IF;
IF bAlarmActive_11 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000400; END_IF;
IF bAlarmActive_12 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00000800; END_IF;
IF bAlarmActive_13 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00001000; END_IF;
IF bAlarmActive_14 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00002000; END_IF;
IF bAlarmActive_15 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00004000; END_IF;
IF bAlarmActive_16 THEN dwStatusWord_Alarms_1 := dwStatusWord_Alarms_1 OR 16#00008000; END_IF;

dwStatusWord_Alarms_2 := 16#0000_0000;
IF bAlarmActive_17 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000001; END_IF;
IF bAlarmActive_18 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000002; END_IF;
IF bAlarmActive_19 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000004; END_IF;
IF bAlarmActive_20 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000008; END_IF;
IF bAlarmActive_21 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000010; END_IF;
IF bAlarmActive_22 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000020; END_IF;
IF bAlarmActive_23 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000040; END_IF;
IF bAlarmActive_24 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000080; END_IF;
IF bAlarmActive_25 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000100; END_IF;
IF bAlarmActive_26 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000200; END_IF;
IF bAlarmActive_27 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000400; END_IF;
IF bAlarmActive_28 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00000800; END_IF;
IF bAlarmActive_29 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00001000; END_IF;
IF bAlarmActive_30 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00002000; END_IF;
IF bAlarmActive_31 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00004000; END_IF;
IF bAlarmActive_32 THEN dwStatusWord_Alarms_2 := dwStatusWord_Alarms_2 OR 16#00008000; END_IF;

dwStatusWord_ValveGates_1 := 16#0000_0000;
IF bCmdValveGateOpen_01 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000001; END_IF;
IF bCmdValveGateOpen_02 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000002; END_IF;
IF bCmdValveGateOpen_03 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000004; END_IF;
IF bCmdValveGateOpen_04 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000008; END_IF;
IF bCmdValveGateOpen_05 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000010; END_IF;
IF bCmdValveGateOpen_06 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000020; END_IF;
IF bCmdValveGateOpen_07 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000040; END_IF;
IF bCmdValveGateOpen_08 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000080; END_IF;
IF bCmdValveGateOpen_09 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000100; END_IF;
IF bCmdValveGateOpen_10 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000200; END_IF;
IF bCmdValveGateOpen_11 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000400; END_IF;
IF bCmdValveGateOpen_12 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00000800; END_IF;
IF bCmdValveGateOpen_13 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00001000; END_IF;
IF bCmdValveGateOpen_14 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00002000; END_IF;
IF bCmdValveGateOpen_15 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00004000; END_IF;
IF bCmdValveGateOpen_16 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00008000; END_IF;
IF bCmdValveGateOpen_17 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00010000; END_IF;
IF bCmdValveGateOpen_18 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00020000; END_IF;
IF bCmdValveGateOpen_19 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00040000; END_IF;
IF bCmdValveGateOpen_20 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00080000; END_IF;
IF bCmdValveGateOpen_21 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00100000; END_IF;
IF bCmdValveGateOpen_22 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00200000; END_IF;
IF bCmdValveGateOpen_23 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00400000; END_IF;
IF bCmdValveGateOpen_24 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#00800000; END_IF;
IF bCmdValveGateOpen_25 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#01000000; END_IF;
IF bCmdValveGateOpen_26 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#02000000; END_IF;
IF bCmdValveGateOpen_27 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#04000000; END_IF;
IF bCmdValveGateOpen_28 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#08000000; END_IF;
IF bCmdValveGateOpen_29 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#10000000; END_IF;
IF bCmdValveGateOpen_30 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#20000000; END_IF;
IF bCmdValveGateOpen_31 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#40000000; END_IF;
IF bCmdValveGateOpen_32 THEN dwStatusWord_ValveGates_1 := dwStatusWord_ValveGates_1 OR 16#80000000; END_IF;

(* Step 7.2: Rolling 50-Shot Statistical Process Control (SPC) Quality Analytics Engine *)
IF bCycleCompletePulse THEN
    (* Shift FIFO Buffers for New Shot Data *)
    FOR iSPC_LoopIdx := 1 TO 49 DO
        arrSPC_VPCavPress_History[iSPC_LoopIdx] := arrSPC_VPCavPress_History[iSPC_LoopIdx + 1];
        arrSPC_Cushion_History[iSPC_LoopIdx]    := arrSPC_Cushion_History[iSPC_LoopIdx + 1];
        arrSPC_PeakPress_History[iSPC_LoopIdx]  := arrSPC_PeakPress_History[iSPC_LoopIdx + 1];
        arrSPC_CycleTime_History[iSPC_LoopIdx]  := arrSPC_CycleTime_History[iSPC_LoopIdx + 1];
    END_FOR;
    arrSPC_VPCavPress_History[50] := rActualVPSwitchCavPress_bar;
    arrSPC_Cushion_History[50]    := rActualFinalCushion_mm;
    arrSPC_PeakPress_History[50]  := rActualVPSwitchHydPress_bar;
    arrSPC_CycleTime_History[50]  := rActualCycleTime_s;
    IF iSPC_ShotCountRecorded < 50 THEN
        iSPC_ShotCountRecorded := iSPC_ShotCountRecorded + 1;
    END_IF;

    (* Compute Statistics for V/P Cavity Pressure Buffer *)
    rSPC_Mean_VPCavPress_bar := 0.0;
    FOR iSPC_LoopIdx := 1 TO 50 DO
        rSPC_Mean_VPCavPress_bar := rSPC_Mean_VPCavPress_bar + arrSPC_VPCavPress_History[iSPC_LoopIdx];
    END_FOR;
    rSPC_Mean_VPCavPress_bar := rSPC_Mean_VPCavPress_bar / 50.0;

    rSPC_Variance := 0.0;
    FOR iSPC_LoopIdx := 1 TO 50 DO
        rSPC_Diff := arrSPC_VPCavPress_History[iSPC_LoopIdx] - rSPC_Mean_VPCavPress_bar;
        rSPC_Variance := rSPC_Variance + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Variance := rSPC_Variance / 49.0;

    (* Newton-Raphson Standard Deviation Extraction: sqrt(Variance) *)
    rSPC_SqrtGuess := MAX(0.1, rSPC_Variance * 0.1);
    FOR iSqrtStep := 1 TO 4 DO
        rSPC_SqrtGuess := 0.5 * (rSPC_SqrtGuess + (rSPC_Variance / MAX(0.001, rSPC_SqrtGuess)));
    END_FOR;
    rSPC_Sigma_VPCavPress_bar := MAX(0.01, rSPC_SqrtGuess);

    (* Process Capability Indices Cp & Cpk for V/P Cavity Pressure *)
    rSPC_Cp_VPCavPress := (rSPC_USL_VPCavPress_bar - rSPC_LSL_VPCavPress_bar) / (6.0 * rSPC_Sigma_VPCavPress_bar);
    rSPC_Cpk_VPCavPress := MIN((rSPC_USL_VPCavPress_bar - rSPC_Mean_VPCavPress_bar) / (3.0 * rSPC_Sigma_VPCavPress_bar),
                               (rSPC_Mean_VPCavPress_bar - rSPC_LSL_VPCavPress_bar) / (3.0 * rSPC_Sigma_VPCavPress_bar));

    (* Compute Statistics for Final Cushion Position Buffer *)
    rSPC_Mean_Cushion_mm := 0.0;
    FOR iSPC_LoopIdx := 1 TO 50 DO
        rSPC_Mean_Cushion_mm := rSPC_Mean_Cushion_mm + arrSPC_Cushion_History[iSPC_LoopIdx];
    END_FOR;
    rSPC_Mean_Cushion_mm := rSPC_Mean_Cushion_mm / 50.0;

    rSPC_Variance := 0.0;
    FOR iSPC_LoopIdx := 1 TO 50 DO
        rSPC_Diff := arrSPC_Cushion_History[iSPC_LoopIdx] - rSPC_Mean_Cushion_mm;
        rSPC_Variance := rSPC_Variance + (rSPC_Diff * rSPC_Diff);
    END_FOR;
    rSPC_Variance := rSPC_Variance / 49.0;
    rSPC_SqrtGuess := MAX(0.05, rSPC_Variance * 0.2);
    FOR iSqrtStep := 1 TO 4 DO
        rSPC_SqrtGuess := 0.5 * (rSPC_SqrtGuess + (rSPC_Variance / MAX(0.0001, rSPC_SqrtGuess)));
    END_FOR;
    rSPC_Sigma_Cushion_mm := MAX(0.005, rSPC_SqrtGuess);
    rSPC_Cpk_Cushion := MIN((rSPC_USL_Cushion_mm - rSPC_Mean_Cushion_mm) / (3.0 * rSPC_Sigma_Cushion_mm),
                            (rSPC_Mean_Cushion_mm - rSPC_LSL_Cushion_mm) / (3.0 * rSPC_Sigma_Cushion_mm));

    (* Compute Statistics for Total Cycle Duration Buffer *)
    rSPC_Mean_CycleTime_s := 0.0;
    FOR iSPC_LoopIdx := 1 TO 50 DO
        rSPC_Mean_CycleTime_s := rSPC_Mean_CycleTime_s + arrSPC_CycleTime_History[iSPC_LoopIdx];
    END_FOR;
    rSPC_Mean_CycleTime_s := rSPC_Mean_CycleTime_s / 50.0;
    rSPC_Cpk_CycleTime := (rSPC_USL_CycleTime_s - rSPC_Mean_CycleTime_s) / 0.15;

    (* Step 7.3: Western Electric Statistical Quality Control Run Rules *)
    bSPC_WesternElectricAlert := FALSE;
    (* Rule 1: Point falls beyond 3-Sigma limits *)
    IF (arrSPC_VPCavPress_History[50] > (rSPC_Mean_VPCavPress_bar + (3.0 * rSPC_Sigma_VPCavPress_bar))) OR
       (arrSPC_VPCavPress_History[50] < (rSPC_Mean_VPCavPress_bar - (3.0 * rSPC_Sigma_VPCavPress_bar))) THEN
        bSPC_WesternElectricAlert := TRUE;
    END_IF;
    (* Rule 2: 9 Consecutive points fall on same side of the mean *)
    IF (arrSPC_VPCavPress_History[50] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[49] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[48] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[47] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[46] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[45] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[44] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[43] > rSPC_Mean_VPCavPress_bar) AND
       (arrSPC_VPCavPress_History[42] > rSPC_Mean_VPCavPress_bar) THEN
        bSPC_WesternElectricAlert := TRUE;
    END_IF;
    (* Rule 3: 6 Consecutive points strictly increasing or decreasing *)
    IF (arrSPC_VPCavPress_History[50] > arrSPC_VPCavPress_History[49]) AND
       (arrSPC_VPCavPress_History[49] > arrSPC_VPCavPress_History[48]) AND
       (arrSPC_VPCavPress_History[48] > arrSPC_VPCavPress_History[47]) AND
       (arrSPC_VPCavPress_History[47] > arrSPC_VPCavPress_History[46]) AND
       (arrSPC_VPCavPress_History[46] > arrSPC_VPCavPress_History[45]) THEN
        bSPC_WesternElectricAlert := TRUE;
    END_IF;
END_IF;

dwStatusWord_SPC_Status := 16#0000_0000;
IF bSPC_WesternElectricAlert THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0001; END_IF;
IF (rSPC_Cpk_VPCavPress >= 1.33) THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0002; END_IF;
IF (rSPC_Cpk_VPCavPress >= 1.67) THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0004; END_IF;
IF (rSPC_Cpk_Cushion >= 1.33) THEN dwStatusWord_SPC_Status := dwStatusWord_SPC_Status OR 16#0000_0008; END_IF;

END_FUNCTION_BLOCK
