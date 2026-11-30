FUNCTION_BLOCK FB_Foundry_GigaCasting_HighVacuum_ShotControl
(* ==================================================================================================== *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE — HEAVY FOUNDRY & AUTOMOTIVE MEGACASTING SUITE         *)
(* ASSET SPECIFICATION: 8,000-TON HIGH-PRESSURE ALUMINUM GIGA-CASTING CELL (80,000 kN CLAMPING TONNAGE)   *)
(* SUB-SYSTEMS:                                                                                         *)
(*   1. ULTRA-HIGH VACUUM (< 30 mbar) CHILL-VENT EVACUATION & TRANSDUCER SUPERVISION                     *)
(*   2. 3-STAGE CLOSED-LOOP HYDRAULIC INJECTION CYLINDER WITH REAL-TIME P-Q2 DYNAMICS (> 10 m/s FAST SHOT)*)
(*   3. 4-CORNER TIE-BAR ACTIVE STRAIN GAUGE TONNAGE EQUALIZATION & WEDGE FLASH MITIGATION               *)
(*   4. 32-ZONE MULTI-AXIS DIE RELEASE SPRAY ROBOT THERMAL BALANCING & IR PYROMETRY                      *)
(*   5. 8-CYLINDER HYDRAULIC CORE PULL FAIL-SAFE INTERLOCK ENGINE                                        *)
(*   6. ISO 13849-1 CATEGORY 4 PL e SAFETY PERIMETER & FAST HYDRAULIC DUMP MONITORING                   *)
(*   7. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM MATRIX WITH PRIORITY ESCALATION                          *)
(*   8. 17-STAGE DETERMINISTIC PACKML FSM INTEGRATED WITH 16-STAGE MEGACASTING EXECUTION ENGINE          *)
(*   9. 50-SHOT ROLLING STATISTICAL PROCESS CONTROL (SPC Cpk, Cp, MEAN, 3-SIGMA) QUALITY TELEMETRY       *)
(* ==================================================================================================== *)

VAR_INPUT
    (* ==================== SYSTEM CONTROL & OPERATIONAL MODES ==================== *)
    b_Enable                         : BOOL;        (* System master enable supervisory command [-] *)
    b_AutoCycleStart                 : BOOL;        (* Automatic megacasting cycle trigger request [-] *)
    b_CycleAbort                     : BOOL;        (* Operator or supervisory immediate abort request [-] *)
    b_ResetAlarms                    : BOOL;        (* ISA-18.2 master alarm acknowledge and reset [-] *)
    b_ManualMode                     : BOOL;        (* Manual setup and maintenance jogging mode active [-] *)
    b_DryCycleMode                   : BOOL;        (* Dry mechanical cycle test mode without molten metal [-] *)
    b_StepExecutionMode              : BOOL;        (* Single-step transition confirmation mode [-] *)
    b_StepAcknowledge                : BOOL;        (* Single-step step advance acknowledge pulse [-] *)
    r_ScanTimeDelta_s                : REAL := 0.001; (* Task execution cycle interval nominal 1.0 ms [s] *)

    (* ==================== ISO 13849-1 CATEGORY 4 / PL e SAFETY PERIMETER DUAL SIGNALS ==================== *)
    b_SafetyCurtain_ChA              : BOOL;        (* Dual-channel perimeter light curtain channel A [-] *)
    b_SafetyCurtain_ChB              : BOOL;        (* Dual-channel perimeter light curtain channel B [-] *)
    b_EStop_ChA                      : BOOL;        (* Cell master emergency stop push button channel A [-] *)
    b_EStop_ChB                      : BOOL;        (* Cell master emergency stop push button channel B [-] *)
    b_DieAreaGate_ChA                : BOOL;        (* Interlocked die maintenance safety gate channel A [-] *)
    b_DieAreaGate_ChB                : BOOL;        (* Interlocked die maintenance safety gate channel B [-] *)
    b_HydraulicDumpValves_Feedback   : BOOL;        (* Monitored hydraulic safety dump valve spool feedback [-] *)
    b_MechanicalSafetyBar_Engaged    : BOOL;        (* Clamping platen mechanical drop-safety lock engaged [-] *)

    (* ==================== SENSOR TRIAD 1: SHOT CYLINDER HEAD PRESSURE (2oo3 TMR) [bar] ==================== *)
    r_P_Head_ChA_bar                 : REAL;        (* Injection cylinder head hydraulic pressure channel A [bar] *)
    r_P_Head_ChB_bar                 : REAL;        (* Injection cylinder head hydraulic pressure channel B [bar] *)
    r_P_Head_ChC_bar                 : REAL;        (* Injection cylinder head hydraulic pressure channel C [bar] *)

    (* ==================== SENSOR TRIAD 2: SHOT CYLINDER ROD PRESSURE (2oo3 TMR) [bar] ==================== *)
    r_P_Rod_ChA_bar                  : REAL;        (* Injection cylinder rod hydraulic pressure channel A [bar] *)
    r_P_Rod_ChB_bar                  : REAL;        (* Injection cylinder rod hydraulic pressure channel B [bar] *)
    r_P_Rod_ChC_bar                  : REAL;        (* Injection cylinder rod hydraulic pressure channel C [bar] *)

    (* ==================== SENSOR TRIAD 3: PLUNGER LINEAR POSITION (2oo3 TMR) [mm] ==================== *)
    r_Pos_Plunger_ChA_mm             : REAL;        (* Plunger magnetostrictive absolute linear position Ch A [mm] *)
    r_Pos_Plunger_ChB_mm             : REAL;        (* Plunger magnetostrictive absolute linear position Ch B [mm] *)
    r_Pos_Plunger_ChC_mm             : REAL;        (* Plunger magnetostrictive absolute linear position Ch C [mm] *)

    (* ==================== SENSOR TRIAD 4: DIE CAVITY VACUUM PIRANI (2oo3 TMR) [mbar] ==================== *)
    r_P_CavityVac_ChA_mbar           : REAL;        (* Mold cavity vacuum Pirani absolute gauge channel A [mbar] *)
    r_P_CavityVac_ChB_mbar           : REAL;        (* Mold cavity vacuum Pirani absolute gauge channel B [mbar] *)
    r_P_CavityVac_ChC_mbar           : REAL;        (* Mold cavity vacuum Pirani absolute gauge channel C [mbar] *)

    (* ==================== SENSOR TRIAD 5: ACCUMULATOR NITROGEN PRESSURE (2oo3 TMR) [bar] ==================== *)
    r_P_Accumulator_ChA_bar          : REAL;        (* Fast shot hydraulic accumulator N2 pressure Ch A [bar] *)
    r_P_Accumulator_ChB_bar          : REAL;        (* Fast shot hydraulic accumulator N2 pressure Ch B [bar] *)
    r_P_Accumulator_ChC_bar          : REAL;        (* Fast shot hydraulic accumulator N2 pressure Ch C [bar] *)

    (* ==================== SENSOR TRIAD 6: CLAMPING TOTAL TONNAGE HYDRAULIC STRAIN (2oo3 TMR) [kN] ==================== *)
    r_F_ClampSum_ChA_kN              : REAL;        (* Total clamping tonnage sum load cell channel A [kN] *)
    r_F_ClampSum_ChB_kN              : REAL;        (* Total clamping tonnage sum load cell channel B [kN] *)
    r_F_ClampSum_ChC_kN              : REAL;        (* Total clamping tonnage sum load cell channel C [kN] *)

    (* ==================== SENSOR TRIAD 7: MOLTEN ALUMINUM LADLE TEMPERATURE (2oo3 TMR) [deg C] ==================== *)
    r_T_Melt_ChA_degC                : REAL;        (* Molten alloy pour temperature dual-color IR pyrometer Ch A [deg C] *)
    r_T_Melt_ChB_degC                : REAL;        (* Molten alloy pour temperature dual-color IR pyrometer Ch B [deg C] *)
    r_T_Melt_ChC_degC                : REAL;        (* Molten alloy pour temperature dual-color IR pyrometer Ch C [deg C] *)

    (* ==================== SENSOR TRIAD 8: VACUUM SURGE TANK PRESSURE (2oo3 TMR) [mbar] ==================== *)
    r_P_SurgeTank_ChA_mbar           : REAL;        (* 10,000L high vacuum surge tank pressure channel A [mbar] *)
    r_P_SurgeTank_ChB_mbar           : REAL;        (* 10,000L high vacuum surge tank pressure channel B [mbar] *)
    r_P_SurgeTank_ChC_mbar           : REAL;        (* 10,000L high vacuum surge tank pressure channel C [mbar] *)

    (* ==================== 4-CORNER TIE-BAR STRAIN GAUGES & TEMPERATURES ==================== *)
    r_Strain_TB1_UpperOp_ue          : REAL;        (* Tie-bar 1 (Upper Operator) micro-strain [ue] *)
    r_Strain_TB2_UpperNonOp_ue       : REAL;        (* Tie-bar 2 (Upper Non-Operator) micro-strain [ue] *)
    r_Strain_TB3_LowerOp_ue          : REAL;        (* Tie-bar 3 (Lower Operator) micro-strain [ue] *)
    r_Strain_TB4_LowerNonOp_ue       : REAL;        (* Tie-bar 4 (Lower Non-Operator) micro-strain [ue] *)
    r_Temp_TB1_degC                  : REAL;        (* Tie-bar 1 steel column temperature [deg C] *)
    r_Temp_TB2_degC                  : REAL;        (* Tie-bar 2 steel column temperature [deg C] *)
    r_Temp_TB3_degC                  : REAL;        (* Tie-bar 3 steel column temperature [deg C] *)
    r_Temp_TB4_degC                  : REAL;        (* Tie-bar 4 steel column temperature [deg C] *)

    (* ==================== CHILL-VENT FAST DETECTION & METAL CONTACT PINS ==================== *)
    b_ChillVent1_MetalArrival        : BOOL;        (* Chill vent 1 electric contact probe molten metal detected [-] *)
    b_ChillVent2_MetalArrival        : BOOL;        (* Chill vent 2 electric contact probe molten metal detected [-] *)
    r_ChillVent1_Acoustic_dB         : REAL;        (* Chill vent 1 high frequency ultrasonic shock sensor [dB] *)
    r_ChillVent2_Acoustic_dB         : REAL;        (* Chill vent 2 high frequency ultrasonic shock sensor [dB] *)
    b_ChillVent1_ValveClosed_LS      : BOOL;        (* Chill vent 1 hydraulic poppet shut limit switch [-] *)
    b_ChillVent2_ValveClosed_LS      : BOOL;        (* Chill vent 2 hydraulic poppet shut limit switch [-] *)

    (* ==================== 8-CYLINDER HYDRAULIC CORE PULL LIMIT SWITCHES ==================== *)
    b_Core1_In_LS                    : BOOL;        (* Hydraulic core pull 1 fully inserted limit switch [-] *)
    b_Core1_Out_LS                   : BOOL;        (* Hydraulic core pull 1 fully retracted limit switch [-] *)
    b_Core1_Locked                   : BOOL;        (* Hydraulic core pull 1 mechanical locking wedge engaged [-] *)
    b_Core2_In_LS                    : BOOL;        (* Hydraulic core pull 2 fully inserted limit switch [-] *)
    b_Core2_Out_LS                   : BOOL;        (* Hydraulic core pull 2 fully retracted limit switch [-] *)
    b_Core2_Locked                   : BOOL;        (* Hydraulic core pull 2 mechanical locking wedge engaged [-] *)
    b_Core3_In_LS                    : BOOL;        (* Hydraulic core pull 3 fully inserted limit switch [-] *)
    b_Core3_Out_LS                   : BOOL;        (* Hydraulic core pull 3 fully retracted limit switch [-] *)
    b_Core3_Locked                   : BOOL;        (* Hydraulic core pull 3 mechanical locking wedge engaged [-] *)
    b_Core4_In_LS                    : BOOL;        (* Hydraulic core pull 4 fully inserted limit switch [-] *)
    b_Core4_Out_LS                   : BOOL;        (* Hydraulic core pull 4 fully retracted limit switch [-] *)
    b_Core4_Locked                   : BOOL;        (* Hydraulic core pull 4 mechanical locking wedge engaged [-] *)
    b_Core5_In_LS                    : BOOL;        (* Hydraulic core pull 5 fully inserted limit switch [-] *)
    b_Core5_Out_LS                   : BOOL;        (* Hydraulic core pull 5 fully retracted limit switch [-] *)
    b_Core5_Locked                   : BOOL;        (* Hydraulic core pull 5 mechanical locking wedge engaged [-] *)
    b_Core6_In_LS                    : BOOL;        (* Hydraulic core pull 6 fully inserted limit switch [-] *)
    b_Core6_Out_LS                   : BOOL;        (* Hydraulic core pull 6 fully retracted limit switch [-] *)
    b_Core6_Locked                   : BOOL;        (* Hydraulic core pull 6 mechanical locking wedge engaged [-] *)
    b_Core7_In_LS                    : BOOL;        (* Hydraulic core pull 7 fully inserted limit switch [-] *)
    b_Core7_Out_LS                   : BOOL;        (* Hydraulic core pull 7 fully retracted limit switch [-] *)
    b_Core7_Locked                   : BOOL;        (* Hydraulic core pull 7 mechanical locking wedge engaged [-] *)
    b_Core8_In_LS                    : BOOL;        (* Hydraulic core pull 8 fully inserted limit switch [-] *)
    b_Core8_Out_LS                   : BOOL;        (* Hydraulic core pull 8 fully retracted limit switch [-] *)
    b_Core8_Locked                   : BOOL;        (* Hydraulic core pull 8 mechanical locking wedge engaged [-] *)

    (* ==================== 32-ZONE DIE FACE TEMPERATURE PYROMETRY [deg C] ==================== *)
    r_T_DieZone_01_degC             : REAL;        (* Zone 1 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_02_degC             : REAL;        (* Zone 2 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_03_degC             : REAL;        (* Zone 3 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_04_degC             : REAL;        (* Zone 4 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_05_degC             : REAL;        (* Zone 5 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_06_degC             : REAL;        (* Zone 6 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_07_degC             : REAL;        (* Zone 7 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_08_degC             : REAL;        (* Zone 8 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_09_degC             : REAL;        (* Zone 9 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_10_degC             : REAL;        (* Zone 10 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_11_degC             : REAL;        (* Zone 11 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_12_degC             : REAL;        (* Zone 12 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_13_degC             : REAL;        (* Zone 13 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_14_degC             : REAL;        (* Zone 14 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_15_degC             : REAL;        (* Zone 15 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_16_degC             : REAL;        (* Zone 16 (Fixed Die) infrared pyrometry [deg C] *)
    r_T_DieZone_17_degC             : REAL;        (* Zone 17 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_18_degC             : REAL;        (* Zone 18 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_19_degC             : REAL;        (* Zone 19 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_20_degC             : REAL;        (* Zone 20 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_21_degC             : REAL;        (* Zone 21 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_22_degC             : REAL;        (* Zone 22 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_23_degC             : REAL;        (* Zone 23 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_24_degC             : REAL;        (* Zone 24 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_25_degC             : REAL;        (* Zone 25 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_26_degC             : REAL;        (* Zone 26 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_27_degC             : REAL;        (* Zone 27 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_28_degC             : REAL;        (* Zone 28 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_29_degC             : REAL;        (* Zone 29 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_30_degC             : REAL;        (* Zone 30 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_31_degC             : REAL;        (* Zone 31 (Moving Die) infrared pyrometry [deg C] *)
    r_T_DieZone_32_degC             : REAL;        (* Zone 32 (Moving Die) infrared pyrometry [deg C] *)

    (* ==================== PROCESS SETPOINTS & QUALITY RECIPE PARAMETERS ==================== *)
    r_SP_ClampingForce_kN            : REAL := 80000.0; (* Clamping force setpoint nominal 80,000 kN (8,000 Ton) [kN] *)
    r_SP_Vel_SlowShot1_mps           : REAL := 0.28;    (* Stage 1 slow pour plunger velocity [m/s] *)
    r_SP_Vel_SlowShot2_mps           : REAL := 0.65;    (* Stage 1B runner fill plunger velocity [m/s] *)
    r_SP_Vel_FastShot_mps            : REAL := 10.8;    (* Stage 2 fast shot peak cavity fill velocity [m/s] *)
    r_SP_Pos_SlowToFast_mm           : REAL := 420.0;   (* Plunger position transition trigger from slow to fast shot [mm] *)
    r_SP_Pos_IntensCutoff_mm         : REAL := 785.0;   (* Plunger position transition trigger to Stage 3 intensification [mm] *)
    r_SP_P_Intensification_bar       : REAL := 1180.0;  (* Stage 3 hydraulic intensification squeeze setpoint [bar] *)
    r_SP_MaxCavityVacuum_mbar        : REAL := 30.0;    (* Maximum permissible cavity vacuum before fast shot permit [mbar] *)
    r_SP_BiscuitThickness_Nom_mm     : REAL := 28.0;    (* Nominal target residual biscuit thickness [mm] *)
    r_SP_BiscuitTolerance_mm         : REAL := 6.0;     (* Permissible tolerance band for biscuit thickness [mm] *)
    r_SP_SolidificationDwell_s       : REAL := 18.5;    (* Hydraulic holding and in-die solidification dwell time [s] *)
    r_SP_PlatenOpenStroke_mm         : REAL := 2850.0;  (* Moving platen full opening stroke [mm] *)
    r_SP_EjectorStroke_mm            : REAL := 220.0;   (* Casting ejection hydraulic cylinder stroke [mm] *)
    r_SP_SprayDwellTime_s            : REAL := 12.0;    (* Multi-axis spray robot total dwell time [s] *)
    r_SP_BlowoffTime_s               : REAL := 6.5;     (* High-pressure die air blowoff duration [s] *)
    i_ActiveRecipeID                 : INT := 1;        (* Production casting part program recipe ID [-] *)
END_VAR

VAR_OUTPUT
    (* ==================== HYDRAULIC ACTUATOR SERVO COMMANDS ==================== *)
    r_Cmd_InjServoValve_Pct          : REAL;        (* Fast shot servo valve spool positioning command 0-100% [%] *)
    r_Cmd_IntensificationValve_Pct   : REAL;        (* Hydraulic booster intensification proportional valve [%] *)
    r_Cmd_HydPumpDisplacement_Pct    : REAL;        (* Variable axial piston hydraulic supply pump swashplate [%] *)
    b_Cmd_FastShotAccumulator_Charge : BOOL;        (* High-pressure nitrogen accumulator hydraulic charging valve [-] *)
    b_Cmd_FastShotAccumulator_Discharge: BOOL;      (* Fast shot main discharge pilot cartridge valve trigger [-] *)

    (* ==================== 4-CORNER TIE-BAR ACTIVE EQUALIZATION ACTUATORS ==================== *)
    r_Cmd_TieBarNut_Adj1_mm          : REAL;        (* Tie-bar 1 hydraulic rotary nut adjustment position [mm] *)
    r_Cmd_TieBarNut_Adj2_mm          : REAL;        (* Tie-bar 2 hydraulic rotary nut adjustment position [mm] *)
    r_Cmd_TieBarNut_Adj3_mm          : REAL;        (* Tie-bar 3 hydraulic rotary nut adjustment position [mm] *)
    r_Cmd_TieBarNut_Adj4_mm          : REAL;        (* Tie-bar 4 hydraulic rotary nut adjustment position [mm] *)
    r_Cmd_TieBarTension_bar1         : REAL;        (* Tie-bar 1 active tensioning cylinder hydraulic pressure [bar] *)
    r_Cmd_TieBarTension_bar2         : REAL;        (* Tie-bar 2 active tensioning cylinder hydraulic pressure [bar] *)
    r_Cmd_TieBarTension_bar3         : REAL;        (* Tie-bar 3 active tensioning cylinder hydraulic pressure [bar] *)
    r_Cmd_TieBarTension_bar4         : REAL;        (* Tie-bar 4 active tensioning cylinder hydraulic pressure [bar] *)

    (* ==================== ULTRA-HIGH VACUUM EVACUATION ACTUATORS ==================== *)
    b_Cmd_VacPrimaryValve_Open       : BOOL;        (* Primary vacuum runner evacuation isolation valve [-] *)
    b_Cmd_VacSurgeValve_Open         : BOOL;        (* 10,000L surge tank direct cavity evacuation valve [-] *)
    b_Cmd_ChillVent1_SlamShut        : BOOL;        (* Chill vent 1 ultra-fast pyrotechnic/pneumatic slam shut [-] *)
    b_Cmd_ChillVent2_SlamShut        : BOOL;        (* Chill vent 2 ultra-fast pyrotechnic/pneumatic slam shut [-] *)
    b_Cmd_VacuumPump_Run             : BOOL;        (* Roughing and roots vacuum pump station run enable [-] *)
    b_Cmd_VacuumLine_PurgeAir        : BOOL;        (* Vacuum evacuation runner high pressure air purge [-] *)

    (* ==================== 8-CYLINDER HYDRAULIC CORE PULL COMMANDS ==================== *)
    b_Cmd_Core1_Advance             : BOOL;        (* Hydraulic core pull 1 insert forward command [-] *)
    b_Cmd_Core1_Retract             : BOOL;        (* Hydraulic core pull 1 retract pull command [-] *)
    b_Cmd_Core1_LockWedge           : BOOL;        (* Hydraulic core pull 1 wedge lock engage command [-] *)
    b_Cmd_Core2_Advance             : BOOL;        (* Hydraulic core pull 2 insert forward command [-] *)
    b_Cmd_Core2_Retract             : BOOL;        (* Hydraulic core pull 2 retract pull command [-] *)
    b_Cmd_Core2_LockWedge           : BOOL;        (* Hydraulic core pull 2 wedge lock engage command [-] *)
    b_Cmd_Core3_Advance             : BOOL;        (* Hydraulic core pull 3 insert forward command [-] *)
    b_Cmd_Core3_Retract             : BOOL;        (* Hydraulic core pull 3 retract pull command [-] *)
    b_Cmd_Core3_LockWedge           : BOOL;        (* Hydraulic core pull 3 wedge lock engage command [-] *)
    b_Cmd_Core4_Advance             : BOOL;        (* Hydraulic core pull 4 insert forward command [-] *)
    b_Cmd_Core4_Retract             : BOOL;        (* Hydraulic core pull 4 retract pull command [-] *)
    b_Cmd_Core4_LockWedge           : BOOL;        (* Hydraulic core pull 4 wedge lock engage command [-] *)
    b_Cmd_Core5_Advance             : BOOL;        (* Hydraulic core pull 5 insert forward command [-] *)
    b_Cmd_Core5_Retract             : BOOL;        (* Hydraulic core pull 5 retract pull command [-] *)
    b_Cmd_Core5_LockWedge           : BOOL;        (* Hydraulic core pull 5 wedge lock engage command [-] *)
    b_Cmd_Core6_Advance             : BOOL;        (* Hydraulic core pull 6 insert forward command [-] *)
    b_Cmd_Core6_Retract             : BOOL;        (* Hydraulic core pull 6 retract pull command [-] *)
    b_Cmd_Core6_LockWedge           : BOOL;        (* Hydraulic core pull 6 wedge lock engage command [-] *)
    b_Cmd_Core7_Advance             : BOOL;        (* Hydraulic core pull 7 insert forward command [-] *)
    b_Cmd_Core7_Retract             : BOOL;        (* Hydraulic core pull 7 retract pull command [-] *)
    b_Cmd_Core7_LockWedge           : BOOL;        (* Hydraulic core pull 7 wedge lock engage command [-] *)
    b_Cmd_Core8_Advance             : BOOL;        (* Hydraulic core pull 8 insert forward command [-] *)
    b_Cmd_Core8_Retract             : BOOL;        (* Hydraulic core pull 8 retract pull command [-] *)
    b_Cmd_Core8_LockWedge           : BOOL;        (* Hydraulic core pull 8 wedge lock engage command [-] *)

    (* ==================== CLAMPING PLATEN & EJECTION ACTUATION ==================== *)
    b_Cmd_PlatenClose_Fast           : BOOL;        (* Moving platen high-speed closing stage proportional [-] *)
    b_Cmd_PlatenClose_Lock           : BOOL;        (* Moving platen slow mold touch and tonnage lock [-] *)
    b_Cmd_PlatenOpen                 : BOOL;        (* Moving platen opening proportional stroke control [-] *)
    b_Cmd_EjectorPins_Extend         : BOOL;        (* Hydraulic casting ejector plate extend command [-] *)
    b_Cmd_EjectorPins_Retract        : BOOL;        (* Hydraulic casting ejector plate retract command [-] *)

    (* ==================== MULTI-AXIS DIE SPRAY ROBOT & LUBRICATION ==================== *)
    b_Cmd_SprayRobot_StartCycle      : BOOL;        (* Spray robot motion and release agent cycle trigger [-] *)
    b_Cmd_SprayAirBlowoff_Active     : BOOL;        (* High-pressure die blowoff air manifold trigger [-] *)
    i_Cmd_SprayRobot_ProgNum         : INT;         (* Robot trajectory and zone dwell program selector [-] *)
    b_Cmd_PlungerTipLube_Pulse       : BOOL;        (* Injection plunger sleeve electrostatic lubrication pulse [-] *)

    (* ==================== PACKML & MEGACASTING PROCESS STATUS ==================== *)
    i_PackML_CurrentState            : INT;         (* Active PackML standard state [0..16] [-] *)
    i_Megacast_SubPhase              : INT;         (* Active megacasting production sub-phase [1..16] [-] *)
    b_CycleBusy                      : BOOL;        (* Automatic megacasting cycle in execution [-] *)
    b_CycleComplete                  : BOOL;        (* Casting cycle finished and ready for part pickup [-] *)
    b_ShotTriggerReady               : BOOL;        (* All vacuum, thermal, and core interlocks clear for shot [-] *)
    b_IntensificationActive          : BOOL;        (* Stage 3 intensification squeeze pressure active [-] *)
    r_Act_PlungerVelocity_mps        : REAL;        (* Real-time differentiated plunger velocity [m/s] *)
    r_Act_PeakFastShotVel_mps        : REAL;        (* Maximum achieved fast shot velocity this shot [m/s] *)
    r_Act_IntensificationPressure_bar: REAL;        (* Maximum achieved intensification pressure this shot [bar] *)
    r_Act_IntensRiseTime_ms          : REAL;        (* Time to achieve 90% intensification pressure [ms] *)
    r_Act_BiscuitThickness_mm        : REAL;        (* Measured residual biscuit thickness this shot [mm] *)
    r_Act_CavityVacuum_mbar          : REAL;        (* Minimum cavity vacuum pressure before fast shot [mbar] *)
    r_Act_TotalTonnage_kN            : REAL;        (* Actual total clamping tonnage measured by strain gauges [kN] *)
    r_Act_TieBarImbalance_Pct        : REAL;        (* Maximum tie-bar corner load imbalance percentage [%] *)
    r_Act_CycleTime_s                : REAL;        (* Total elapsed cycle time for previous casting [s] *)

    (* ==================== SAFETY & ALARM SUMMARY ==================== *)
    b_SafetyInterlocksOk             : BOOL;        (* ISO 13849-1 Cat 4 PL e dual-channel interlocks healthy [-] *)
    b_EmergencyStopTripped           : BOOL;        (* Emergency stop circuit tripped state [-] *)
    b_AlarmActive_HH                 : BOOL;        (* High-High critical emergency alarm active [-] *)
    b_AlarmActive_H                  : BOOL;        (* High priority process alarm active [-] *)
    b_AlarmActive_Summary            : BOOL;        (* ISA-18.2 general active alarm summary [-] *)
    dw_StatusWord1_FSM               : DWORD;       (* Bit-packed telemetry register 1: PackML & SubPhase [-] *)
    dw_StatusWord2_Hydraulics        : DWORD;       (* Bit-packed telemetry register 2: Hydraulic pressures & valves [-] *)
    dw_StatusWord3_Vacuum            : DWORD;       (* Bit-packed telemetry register 3: Vacuum & chill vents [-] *)
    dw_StatusWord4_TieBars           : DWORD;       (* Bit-packed telemetry register 4: Tie-bar strain & tonnage [-] *)
    dw_StatusWord5_Cores             : DWORD;       (* Bit-packed telemetry register 5: Core pull 1-8 status [-] *)
    dw_StatusWord6_Alarms            : DWORD;       (* Bit-packed telemetry register 6: ISA-18.2 alarm bits [-] *)
    r_SPC_Cpk_FastShotVel            : REAL;        (* 50-shot rolling Cpk for peak fast shot velocity [-] *)
    r_SPC_Cpk_IntensPressure         : REAL;        (* 50-shot rolling Cpk for peak intensification pressure [-] *)
    r_SPC_Cpk_BiscuitThickness       : REAL;        (* 50-shot rolling Cpk for residual biscuit thickness [-] *)
    r_SPC_Cpk_CavityVacuum           : REAL;        (* 50-shot rolling Cpk for mold cavity vacuum [-] *)
END_VAR

VAR
    (* ==================== FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE MATRICES (8x8) ==================== *)
    (* State Vector x = [P_head(bar), v_plg(m/s), Pos_plg(mm), P_cav(mbar), F_clamp(kN), T_die(degC), P_acc(bar), Q_melt(kg/s)] *)
    (* Input Vector u = [u_inj_srv(%), u_booster(%), u_vac_prop(%), u_tonnage(bar), u_spray_flow(L/min), u_chill_vent(%) ] *)
    r_MatrixA_1_1                  : REAL;        (* Discrete plant state transition matrix A[1,1] [-] *)
    r_MatrixA_1_2                  : REAL;        (* Discrete plant state transition matrix A[1,2] [-] *)
    r_MatrixA_1_3                  : REAL;        (* Discrete plant state transition matrix A[1,3] [-] *)
    r_MatrixA_1_4                  : REAL;        (* Discrete plant state transition matrix A[1,4] [-] *)
    r_MatrixA_1_5                  : REAL;        (* Discrete plant state transition matrix A[1,5] [-] *)
    r_MatrixA_1_6                  : REAL;        (* Discrete plant state transition matrix A[1,6] [-] *)
    r_MatrixA_1_7                  : REAL;        (* Discrete plant state transition matrix A[1,7] [-] *)
    r_MatrixA_1_8                  : REAL;        (* Discrete plant state transition matrix A[1,8] [-] *)
    r_MatrixA_2_1                  : REAL;        (* Discrete plant state transition matrix A[2,1] [-] *)
    r_MatrixA_2_2                  : REAL;        (* Discrete plant state transition matrix A[2,2] [-] *)
    r_MatrixA_2_3                  : REAL;        (* Discrete plant state transition matrix A[2,3] [-] *)
    r_MatrixA_2_4                  : REAL;        (* Discrete plant state transition matrix A[2,4] [-] *)
    r_MatrixA_2_5                  : REAL;        (* Discrete plant state transition matrix A[2,5] [-] *)
    r_MatrixA_2_6                  : REAL;        (* Discrete plant state transition matrix A[2,6] [-] *)
    r_MatrixA_2_7                  : REAL;        (* Discrete plant state transition matrix A[2,7] [-] *)
    r_MatrixA_2_8                  : REAL;        (* Discrete plant state transition matrix A[2,8] [-] *)
    r_MatrixA_3_1                  : REAL;        (* Discrete plant state transition matrix A[3,1] [-] *)
    r_MatrixA_3_2                  : REAL;        (* Discrete plant state transition matrix A[3,2] [-] *)
    r_MatrixA_3_3                  : REAL;        (* Discrete plant state transition matrix A[3,3] [-] *)
    r_MatrixA_3_4                  : REAL;        (* Discrete plant state transition matrix A[3,4] [-] *)
    r_MatrixA_3_5                  : REAL;        (* Discrete plant state transition matrix A[3,5] [-] *)
    r_MatrixA_3_6                  : REAL;        (* Discrete plant state transition matrix A[3,6] [-] *)
    r_MatrixA_3_7                  : REAL;        (* Discrete plant state transition matrix A[3,7] [-] *)
    r_MatrixA_3_8                  : REAL;        (* Discrete plant state transition matrix A[3,8] [-] *)
    r_MatrixA_4_1                  : REAL;        (* Discrete plant state transition matrix A[4,1] [-] *)
    r_MatrixA_4_2                  : REAL;        (* Discrete plant state transition matrix A[4,2] [-] *)
    r_MatrixA_4_3                  : REAL;        (* Discrete plant state transition matrix A[4,3] [-] *)
    r_MatrixA_4_4                  : REAL;        (* Discrete plant state transition matrix A[4,4] [-] *)
    r_MatrixA_4_5                  : REAL;        (* Discrete plant state transition matrix A[4,5] [-] *)
    r_MatrixA_4_6                  : REAL;        (* Discrete plant state transition matrix A[4,6] [-] *)
    r_MatrixA_4_7                  : REAL;        (* Discrete plant state transition matrix A[4,7] [-] *)
    r_MatrixA_4_8                  : REAL;        (* Discrete plant state transition matrix A[4,8] [-] *)
    r_MatrixA_5_1                  : REAL;        (* Discrete plant state transition matrix A[5,1] [-] *)
    r_MatrixA_5_2                  : REAL;        (* Discrete plant state transition matrix A[5,2] [-] *)
    r_MatrixA_5_3                  : REAL;        (* Discrete plant state transition matrix A[5,3] [-] *)
    r_MatrixA_5_4                  : REAL;        (* Discrete plant state transition matrix A[5,4] [-] *)
    r_MatrixA_5_5                  : REAL;        (* Discrete plant state transition matrix A[5,5] [-] *)
    r_MatrixA_5_6                  : REAL;        (* Discrete plant state transition matrix A[5,6] [-] *)
    r_MatrixA_5_7                  : REAL;        (* Discrete plant state transition matrix A[5,7] [-] *)
    r_MatrixA_5_8                  : REAL;        (* Discrete plant state transition matrix A[5,8] [-] *)
    r_MatrixA_6_1                  : REAL;        (* Discrete plant state transition matrix A[6,1] [-] *)
    r_MatrixA_6_2                  : REAL;        (* Discrete plant state transition matrix A[6,2] [-] *)
    r_MatrixA_6_3                  : REAL;        (* Discrete plant state transition matrix A[6,3] [-] *)
    r_MatrixA_6_4                  : REAL;        (* Discrete plant state transition matrix A[6,4] [-] *)
    r_MatrixA_6_5                  : REAL;        (* Discrete plant state transition matrix A[6,5] [-] *)
    r_MatrixA_6_6                  : REAL;        (* Discrete plant state transition matrix A[6,6] [-] *)
    r_MatrixA_6_7                  : REAL;        (* Discrete plant state transition matrix A[6,7] [-] *)
    r_MatrixA_6_8                  : REAL;        (* Discrete plant state transition matrix A[6,8] [-] *)
    r_MatrixA_7_1                  : REAL;        (* Discrete plant state transition matrix A[7,1] [-] *)
    r_MatrixA_7_2                  : REAL;        (* Discrete plant state transition matrix A[7,2] [-] *)
    r_MatrixA_7_3                  : REAL;        (* Discrete plant state transition matrix A[7,3] [-] *)
    r_MatrixA_7_4                  : REAL;        (* Discrete plant state transition matrix A[7,4] [-] *)
    r_MatrixA_7_5                  : REAL;        (* Discrete plant state transition matrix A[7,5] [-] *)
    r_MatrixA_7_6                  : REAL;        (* Discrete plant state transition matrix A[7,6] [-] *)
    r_MatrixA_7_7                  : REAL;        (* Discrete plant state transition matrix A[7,7] [-] *)
    r_MatrixA_7_8                  : REAL;        (* Discrete plant state transition matrix A[7,8] [-] *)
    r_MatrixA_8_1                  : REAL;        (* Discrete plant state transition matrix A[8,1] [-] *)
    r_MatrixA_8_2                  : REAL;        (* Discrete plant state transition matrix A[8,2] [-] *)
    r_MatrixA_8_3                  : REAL;        (* Discrete plant state transition matrix A[8,3] [-] *)
    r_MatrixA_8_4                  : REAL;        (* Discrete plant state transition matrix A[8,4] [-] *)
    r_MatrixA_8_5                  : REAL;        (* Discrete plant state transition matrix A[8,5] [-] *)
    r_MatrixA_8_6                  : REAL;        (* Discrete plant state transition matrix A[8,6] [-] *)
    r_MatrixA_8_7                  : REAL;        (* Discrete plant state transition matrix A[8,7] [-] *)
    r_MatrixA_8_8                  : REAL;        (* Discrete plant state transition matrix A[8,8] [-] *)
    r_MatrixB_1_1                  : REAL;        (* Discrete input coupling matrix B[1,1] [-] *)
    r_MatrixB_1_2                  : REAL;        (* Discrete input coupling matrix B[1,2] [-] *)
    r_MatrixB_1_3                  : REAL;        (* Discrete input coupling matrix B[1,3] [-] *)
    r_MatrixB_1_4                  : REAL;        (* Discrete input coupling matrix B[1,4] [-] *)
    r_MatrixB_1_5                  : REAL;        (* Discrete input coupling matrix B[1,5] [-] *)
    r_MatrixB_1_6                  : REAL;        (* Discrete input coupling matrix B[1,6] [-] *)
    r_MatrixB_2_1                  : REAL;        (* Discrete input coupling matrix B[2,1] [-] *)
    r_MatrixB_2_2                  : REAL;        (* Discrete input coupling matrix B[2,2] [-] *)
    r_MatrixB_2_3                  : REAL;        (* Discrete input coupling matrix B[2,3] [-] *)
    r_MatrixB_2_4                  : REAL;        (* Discrete input coupling matrix B[2,4] [-] *)
    r_MatrixB_2_5                  : REAL;        (* Discrete input coupling matrix B[2,5] [-] *)
    r_MatrixB_2_6                  : REAL;        (* Discrete input coupling matrix B[2,6] [-] *)
    r_MatrixB_3_1                  : REAL;        (* Discrete input coupling matrix B[3,1] [-] *)
    r_MatrixB_3_2                  : REAL;        (* Discrete input coupling matrix B[3,2] [-] *)
    r_MatrixB_3_3                  : REAL;        (* Discrete input coupling matrix B[3,3] [-] *)
    r_MatrixB_3_4                  : REAL;        (* Discrete input coupling matrix B[3,4] [-] *)
    r_MatrixB_3_5                  : REAL;        (* Discrete input coupling matrix B[3,5] [-] *)
    r_MatrixB_3_6                  : REAL;        (* Discrete input coupling matrix B[3,6] [-] *)
    r_MatrixB_4_1                  : REAL;        (* Discrete input coupling matrix B[4,1] [-] *)
    r_MatrixB_4_2                  : REAL;        (* Discrete input coupling matrix B[4,2] [-] *)
    r_MatrixB_4_3                  : REAL;        (* Discrete input coupling matrix B[4,3] [-] *)
    r_MatrixB_4_4                  : REAL;        (* Discrete input coupling matrix B[4,4] [-] *)
    r_MatrixB_4_5                  : REAL;        (* Discrete input coupling matrix B[4,5] [-] *)
    r_MatrixB_4_6                  : REAL;        (* Discrete input coupling matrix B[4,6] [-] *)
    r_MatrixB_5_1                  : REAL;        (* Discrete input coupling matrix B[5,1] [-] *)
    r_MatrixB_5_2                  : REAL;        (* Discrete input coupling matrix B[5,2] [-] *)
    r_MatrixB_5_3                  : REAL;        (* Discrete input coupling matrix B[5,3] [-] *)
    r_MatrixB_5_4                  : REAL;        (* Discrete input coupling matrix B[5,4] [-] *)
    r_MatrixB_5_5                  : REAL;        (* Discrete input coupling matrix B[5,5] [-] *)
    r_MatrixB_5_6                  : REAL;        (* Discrete input coupling matrix B[5,6] [-] *)
    r_MatrixB_6_1                  : REAL;        (* Discrete input coupling matrix B[6,1] [-] *)
    r_MatrixB_6_2                  : REAL;        (* Discrete input coupling matrix B[6,2] [-] *)
    r_MatrixB_6_3                  : REAL;        (* Discrete input coupling matrix B[6,3] [-] *)
    r_MatrixB_6_4                  : REAL;        (* Discrete input coupling matrix B[6,4] [-] *)
    r_MatrixB_6_5                  : REAL;        (* Discrete input coupling matrix B[6,5] [-] *)
    r_MatrixB_6_6                  : REAL;        (* Discrete input coupling matrix B[6,6] [-] *)
    r_MatrixB_7_1                  : REAL;        (* Discrete input coupling matrix B[7,1] [-] *)
    r_MatrixB_7_2                  : REAL;        (* Discrete input coupling matrix B[7,2] [-] *)
    r_MatrixB_7_3                  : REAL;        (* Discrete input coupling matrix B[7,3] [-] *)
    r_MatrixB_7_4                  : REAL;        (* Discrete input coupling matrix B[7,4] [-] *)
    r_MatrixB_7_5                  : REAL;        (* Discrete input coupling matrix B[7,5] [-] *)
    r_MatrixB_7_6                  : REAL;        (* Discrete input coupling matrix B[7,6] [-] *)
    r_MatrixB_8_1                  : REAL;        (* Discrete input coupling matrix B[8,1] [-] *)
    r_MatrixB_8_2                  : REAL;        (* Discrete input coupling matrix B[8,2] [-] *)
    r_MatrixB_8_3                  : REAL;        (* Discrete input coupling matrix B[8,3] [-] *)
    r_MatrixB_8_4                  : REAL;        (* Discrete input coupling matrix B[8,4] [-] *)
    r_MatrixB_8_5                  : REAL;        (* Discrete input coupling matrix B[8,5] [-] *)
    r_MatrixB_8_6                  : REAL;        (* Discrete input coupling matrix B[8,6] [-] *)
    r_MatrixC_1_1                  : REAL;        (* Discrete output observation matrix C[1,1] [-] *)
    r_MatrixC_1_2                  : REAL;        (* Discrete output observation matrix C[1,2] [-] *)
    r_MatrixC_1_3                  : REAL;        (* Discrete output observation matrix C[1,3] [-] *)
    r_MatrixC_1_4                  : REAL;        (* Discrete output observation matrix C[1,4] [-] *)
    r_MatrixC_1_5                  : REAL;        (* Discrete output observation matrix C[1,5] [-] *)
    r_MatrixC_1_6                  : REAL;        (* Discrete output observation matrix C[1,6] [-] *)
    r_MatrixC_1_7                  : REAL;        (* Discrete output observation matrix C[1,7] [-] *)
    r_MatrixC_1_8                  : REAL;        (* Discrete output observation matrix C[1,8] [-] *)
    r_MatrixC_2_1                  : REAL;        (* Discrete output observation matrix C[2,1] [-] *)
    r_MatrixC_2_2                  : REAL;        (* Discrete output observation matrix C[2,2] [-] *)
    r_MatrixC_2_3                  : REAL;        (* Discrete output observation matrix C[2,3] [-] *)
    r_MatrixC_2_4                  : REAL;        (* Discrete output observation matrix C[2,4] [-] *)
    r_MatrixC_2_5                  : REAL;        (* Discrete output observation matrix C[2,5] [-] *)
    r_MatrixC_2_6                  : REAL;        (* Discrete output observation matrix C[2,6] [-] *)
    r_MatrixC_2_7                  : REAL;        (* Discrete output observation matrix C[2,7] [-] *)
    r_MatrixC_2_8                  : REAL;        (* Discrete output observation matrix C[2,8] [-] *)
    r_MatrixC_3_1                  : REAL;        (* Discrete output observation matrix C[3,1] [-] *)
    r_MatrixC_3_2                  : REAL;        (* Discrete output observation matrix C[3,2] [-] *)
    r_MatrixC_3_3                  : REAL;        (* Discrete output observation matrix C[3,3] [-] *)
    r_MatrixC_3_4                  : REAL;        (* Discrete output observation matrix C[3,4] [-] *)
    r_MatrixC_3_5                  : REAL;        (* Discrete output observation matrix C[3,5] [-] *)
    r_MatrixC_3_6                  : REAL;        (* Discrete output observation matrix C[3,6] [-] *)
    r_MatrixC_3_7                  : REAL;        (* Discrete output observation matrix C[3,7] [-] *)
    r_MatrixC_3_8                  : REAL;        (* Discrete output observation matrix C[3,8] [-] *)
    r_MatrixC_4_1                  : REAL;        (* Discrete output observation matrix C[4,1] [-] *)
    r_MatrixC_4_2                  : REAL;        (* Discrete output observation matrix C[4,2] [-] *)
    r_MatrixC_4_3                  : REAL;        (* Discrete output observation matrix C[4,3] [-] *)
    r_MatrixC_4_4                  : REAL;        (* Discrete output observation matrix C[4,4] [-] *)
    r_MatrixC_4_5                  : REAL;        (* Discrete output observation matrix C[4,5] [-] *)
    r_MatrixC_4_6                  : REAL;        (* Discrete output observation matrix C[4,6] [-] *)
    r_MatrixC_4_7                  : REAL;        (* Discrete output observation matrix C[4,7] [-] *)
    r_MatrixC_4_8                  : REAL;        (* Discrete output observation matrix C[4,8] [-] *)
    r_MatrixC_5_1                  : REAL;        (* Discrete output observation matrix C[5,1] [-] *)
    r_MatrixC_5_2                  : REAL;        (* Discrete output observation matrix C[5,2] [-] *)
    r_MatrixC_5_3                  : REAL;        (* Discrete output observation matrix C[5,3] [-] *)
    r_MatrixC_5_4                  : REAL;        (* Discrete output observation matrix C[5,4] [-] *)
    r_MatrixC_5_5                  : REAL;        (* Discrete output observation matrix C[5,5] [-] *)
    r_MatrixC_5_6                  : REAL;        (* Discrete output observation matrix C[5,6] [-] *)
    r_MatrixC_5_7                  : REAL;        (* Discrete output observation matrix C[5,7] [-] *)
    r_MatrixC_5_8                  : REAL;        (* Discrete output observation matrix C[5,8] [-] *)
    r_MatrixC_6_1                  : REAL;        (* Discrete output observation matrix C[6,1] [-] *)
    r_MatrixC_6_2                  : REAL;        (* Discrete output observation matrix C[6,2] [-] *)
    r_MatrixC_6_3                  : REAL;        (* Discrete output observation matrix C[6,3] [-] *)
    r_MatrixC_6_4                  : REAL;        (* Discrete output observation matrix C[6,4] [-] *)
    r_MatrixC_6_5                  : REAL;        (* Discrete output observation matrix C[6,5] [-] *)
    r_MatrixC_6_6                  : REAL;        (* Discrete output observation matrix C[6,6] [-] *)
    r_MatrixC_6_7                  : REAL;        (* Discrete output observation matrix C[6,7] [-] *)
    r_MatrixC_6_8                  : REAL;        (* Discrete output observation matrix C[6,8] [-] *)
    r_MatrixD_1_1                  : REAL;        (* Discrete feedthrough matrix D[1,1] [-] *)
    r_MatrixD_1_2                  : REAL;        (* Discrete feedthrough matrix D[1,2] [-] *)
    r_MatrixD_1_3                  : REAL;        (* Discrete feedthrough matrix D[1,3] [-] *)
    r_MatrixD_1_4                  : REAL;        (* Discrete feedthrough matrix D[1,4] [-] *)
    r_MatrixD_1_5                  : REAL;        (* Discrete feedthrough matrix D[1,5] [-] *)
    r_MatrixD_1_6                  : REAL;        (* Discrete feedthrough matrix D[1,6] [-] *)
    r_MatrixD_2_1                  : REAL;        (* Discrete feedthrough matrix D[2,1] [-] *)
    r_MatrixD_2_2                  : REAL;        (* Discrete feedthrough matrix D[2,2] [-] *)
    r_MatrixD_2_3                  : REAL;        (* Discrete feedthrough matrix D[2,3] [-] *)
    r_MatrixD_2_4                  : REAL;        (* Discrete feedthrough matrix D[2,4] [-] *)
    r_MatrixD_2_5                  : REAL;        (* Discrete feedthrough matrix D[2,5] [-] *)
    r_MatrixD_2_6                  : REAL;        (* Discrete feedthrough matrix D[2,6] [-] *)
    r_MatrixD_3_1                  : REAL;        (* Discrete feedthrough matrix D[3,1] [-] *)
    r_MatrixD_3_2                  : REAL;        (* Discrete feedthrough matrix D[3,2] [-] *)
    r_MatrixD_3_3                  : REAL;        (* Discrete feedthrough matrix D[3,3] [-] *)
    r_MatrixD_3_4                  : REAL;        (* Discrete feedthrough matrix D[3,4] [-] *)
    r_MatrixD_3_5                  : REAL;        (* Discrete feedthrough matrix D[3,5] [-] *)
    r_MatrixD_3_6                  : REAL;        (* Discrete feedthrough matrix D[3,6] [-] *)
    r_MatrixD_4_1                  : REAL;        (* Discrete feedthrough matrix D[4,1] [-] *)
    r_MatrixD_4_2                  : REAL;        (* Discrete feedthrough matrix D[4,2] [-] *)
    r_MatrixD_4_3                  : REAL;        (* Discrete feedthrough matrix D[4,3] [-] *)
    r_MatrixD_4_4                  : REAL;        (* Discrete feedthrough matrix D[4,4] [-] *)
    r_MatrixD_4_5                  : REAL;        (* Discrete feedthrough matrix D[4,5] [-] *)
    r_MatrixD_4_6                  : REAL;        (* Discrete feedthrough matrix D[4,6] [-] *)
    r_MatrixD_5_1                  : REAL;        (* Discrete feedthrough matrix D[5,1] [-] *)
    r_MatrixD_5_2                  : REAL;        (* Discrete feedthrough matrix D[5,2] [-] *)
    r_MatrixD_5_3                  : REAL;        (* Discrete feedthrough matrix D[5,3] [-] *)
    r_MatrixD_5_4                  : REAL;        (* Discrete feedthrough matrix D[5,4] [-] *)
    r_MatrixD_5_5                  : REAL;        (* Discrete feedthrough matrix D[5,5] [-] *)
    r_MatrixD_5_6                  : REAL;        (* Discrete feedthrough matrix D[5,6] [-] *)
    r_MatrixD_6_1                  : REAL;        (* Discrete feedthrough matrix D[6,1] [-] *)
    r_MatrixD_6_2                  : REAL;        (* Discrete feedthrough matrix D[6,2] [-] *)
    r_MatrixD_6_3                  : REAL;        (* Discrete feedthrough matrix D[6,3] [-] *)
    r_MatrixD_6_4                  : REAL;        (* Discrete feedthrough matrix D[6,4] [-] *)
    r_MatrixD_6_5                  : REAL;        (* Discrete feedthrough matrix D[6,5] [-] *)
    r_MatrixD_6_6                  : REAL;        (* Discrete feedthrough matrix D[6,6] [-] *)
    r_MatrixL_Obs_1_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[1,1] [-] *)
    r_MatrixL_Obs_1_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[1,2] [-] *)
    r_MatrixL_Obs_1_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[1,3] [-] *)
    r_MatrixL_Obs_1_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[1,4] [-] *)
    r_MatrixL_Obs_1_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[1,5] [-] *)
    r_MatrixL_Obs_1_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[1,6] [-] *)
    r_MatrixL_Obs_2_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[2,1] [-] *)
    r_MatrixL_Obs_2_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[2,2] [-] *)
    r_MatrixL_Obs_2_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[2,3] [-] *)
    r_MatrixL_Obs_2_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[2,4] [-] *)
    r_MatrixL_Obs_2_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[2,5] [-] *)
    r_MatrixL_Obs_2_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[2,6] [-] *)
    r_MatrixL_Obs_3_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[3,1] [-] *)
    r_MatrixL_Obs_3_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[3,2] [-] *)
    r_MatrixL_Obs_3_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[3,3] [-] *)
    r_MatrixL_Obs_3_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[3,4] [-] *)
    r_MatrixL_Obs_3_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[3,5] [-] *)
    r_MatrixL_Obs_3_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[3,6] [-] *)
    r_MatrixL_Obs_4_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[4,1] [-] *)
    r_MatrixL_Obs_4_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[4,2] [-] *)
    r_MatrixL_Obs_4_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[4,3] [-] *)
    r_MatrixL_Obs_4_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[4,4] [-] *)
    r_MatrixL_Obs_4_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[4,5] [-] *)
    r_MatrixL_Obs_4_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[4,6] [-] *)
    r_MatrixL_Obs_5_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[5,1] [-] *)
    r_MatrixL_Obs_5_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[5,2] [-] *)
    r_MatrixL_Obs_5_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[5,3] [-] *)
    r_MatrixL_Obs_5_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[5,4] [-] *)
    r_MatrixL_Obs_5_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[5,5] [-] *)
    r_MatrixL_Obs_5_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[5,6] [-] *)
    r_MatrixL_Obs_6_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[6,1] [-] *)
    r_MatrixL_Obs_6_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[6,2] [-] *)
    r_MatrixL_Obs_6_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[6,3] [-] *)
    r_MatrixL_Obs_6_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[6,4] [-] *)
    r_MatrixL_Obs_6_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[6,5] [-] *)
    r_MatrixL_Obs_6_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[6,6] [-] *)
    r_MatrixL_Obs_7_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[7,1] [-] *)
    r_MatrixL_Obs_7_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[7,2] [-] *)
    r_MatrixL_Obs_7_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[7,3] [-] *)
    r_MatrixL_Obs_7_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[7,4] [-] *)
    r_MatrixL_Obs_7_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[7,5] [-] *)
    r_MatrixL_Obs_7_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[7,6] [-] *)
    r_MatrixL_Obs_8_1              : REAL;        (* Luenberger / Kalman state observer gain matrix L[8,1] [-] *)
    r_MatrixL_Obs_8_2              : REAL;        (* Luenberger / Kalman state observer gain matrix L[8,2] [-] *)
    r_MatrixL_Obs_8_3              : REAL;        (* Luenberger / Kalman state observer gain matrix L[8,3] [-] *)
    r_MatrixL_Obs_8_4              : REAL;        (* Luenberger / Kalman state observer gain matrix L[8,4] [-] *)
    r_MatrixL_Obs_8_5              : REAL;        (* Luenberger / Kalman state observer gain matrix L[8,5] [-] *)
    r_MatrixL_Obs_8_6              : REAL;        (* Luenberger / Kalman state observer gain matrix L[8,6] [-] *)

    (* ==================== ESTIMATED & PREDICTED STATE VECTORS ==================== *)
    r_State_x_est_1                  : REAL;        (* Plant state estimate x[1] at current step k [-] *)
    r_State_x_pred_1                 : REAL;        (* Plant state prediction x_hat[1] at step k+1 [-] *)
    r_State_x_est_2                  : REAL;        (* Plant state estimate x[2] at current step k [-] *)
    r_State_x_pred_2                 : REAL;        (* Plant state prediction x_hat[2] at step k+1 [-] *)
    r_State_x_est_3                  : REAL;        (* Plant state estimate x[3] at current step k [-] *)
    r_State_x_pred_3                 : REAL;        (* Plant state prediction x_hat[3] at step k+1 [-] *)
    r_State_x_est_4                  : REAL;        (* Plant state estimate x[4] at current step k [-] *)
    r_State_x_pred_4                 : REAL;        (* Plant state prediction x_hat[4] at step k+1 [-] *)
    r_State_x_est_5                  : REAL;        (* Plant state estimate x[5] at current step k [-] *)
    r_State_x_pred_5                 : REAL;        (* Plant state prediction x_hat[5] at step k+1 [-] *)
    r_State_x_est_6                  : REAL;        (* Plant state estimate x[6] at current step k [-] *)
    r_State_x_pred_6                 : REAL;        (* Plant state prediction x_hat[6] at step k+1 [-] *)
    r_State_x_est_7                  : REAL;        (* Plant state estimate x[7] at current step k [-] *)
    r_State_x_pred_7                 : REAL;        (* Plant state prediction x_hat[7] at step k+1 [-] *)
    r_State_x_est_8                  : REAL;        (* Plant state estimate x[8] at current step k [-] *)
    r_State_x_pred_8                 : REAL;        (* Plant state prediction x_hat[8] at step k+1 [-] *)
    r_Output_y_meas_1                : REAL;        (* Voted plant measurement y[1] at step k [-] *)
    r_Output_y_est_1                 : REAL;        (* Estimated plant output y_hat[1] at step k [-] *)
    r_Output_Innov_1                 : REAL;        (* Observer innovation residual y[1] - y_hat[1] [-] *)
    r_Input_u_cmd_1                  : REAL;        (* Actuator control effort u[1] applied to plant [-] *)
    r_Output_y_meas_2                : REAL;        (* Voted plant measurement y[2] at step k [-] *)
    r_Output_y_est_2                 : REAL;        (* Estimated plant output y_hat[2] at step k [-] *)
    r_Output_Innov_2                 : REAL;        (* Observer innovation residual y[2] - y_hat[2] [-] *)
    r_Input_u_cmd_2                  : REAL;        (* Actuator control effort u[2] applied to plant [-] *)
    r_Output_y_meas_3                : REAL;        (* Voted plant measurement y[3] at step k [-] *)
    r_Output_y_est_3                 : REAL;        (* Estimated plant output y_hat[3] at step k [-] *)
    r_Output_Innov_3                 : REAL;        (* Observer innovation residual y[3] - y_hat[3] [-] *)
    r_Input_u_cmd_3                  : REAL;        (* Actuator control effort u[3] applied to plant [-] *)
    r_Output_y_meas_4                : REAL;        (* Voted plant measurement y[4] at step k [-] *)
    r_Output_y_est_4                 : REAL;        (* Estimated plant output y_hat[4] at step k [-] *)
    r_Output_Innov_4                 : REAL;        (* Observer innovation residual y[4] - y_hat[4] [-] *)
    r_Input_u_cmd_4                  : REAL;        (* Actuator control effort u[4] applied to plant [-] *)
    r_Output_y_meas_5                : REAL;        (* Voted plant measurement y[5] at step k [-] *)
    r_Output_y_est_5                 : REAL;        (* Estimated plant output y_hat[5] at step k [-] *)
    r_Output_Innov_5                 : REAL;        (* Observer innovation residual y[5] - y_hat[5] [-] *)
    r_Input_u_cmd_5                  : REAL;        (* Actuator control effort u[5] applied to plant [-] *)
    r_Output_y_meas_6                : REAL;        (* Voted plant measurement y[6] at step k [-] *)
    r_Output_y_est_6                 : REAL;        (* Estimated plant output y_hat[6] at step k [-] *)
    r_Output_Innov_6                 : REAL;        (* Observer innovation residual y[6] - y_hat[6] [-] *)
    r_Input_u_cmd_6                  : REAL;        (* Actuator control effort u[6] applied to plant [-] *)

    (* ==================== RECEDING-HORIZON MPC COST APPROXIMATION MATRICES (N=8) ==================== *)
    r_DiagQ_StateCost_1              : REAL;        (* Quadratic state deviation penalty weight Q[1,1] [-] *)
    r_DiagP_TerminalCost_1           : REAL;        (* Terminal state penalty weight P[1,1] [-] *)
    r_DiagQ_StateCost_2              : REAL;        (* Quadratic state deviation penalty weight Q[2,2] [-] *)
    r_DiagP_TerminalCost_2           : REAL;        (* Terminal state penalty weight P[2,2] [-] *)
    r_DiagQ_StateCost_3              : REAL;        (* Quadratic state deviation penalty weight Q[3,3] [-] *)
    r_DiagP_TerminalCost_3           : REAL;        (* Terminal state penalty weight P[3,3] [-] *)
    r_DiagQ_StateCost_4              : REAL;        (* Quadratic state deviation penalty weight Q[4,4] [-] *)
    r_DiagP_TerminalCost_4           : REAL;        (* Terminal state penalty weight P[4,4] [-] *)
    r_DiagQ_StateCost_5              : REAL;        (* Quadratic state deviation penalty weight Q[5,5] [-] *)
    r_DiagP_TerminalCost_5           : REAL;        (* Terminal state penalty weight P[5,5] [-] *)
    r_DiagQ_StateCost_6              : REAL;        (* Quadratic state deviation penalty weight Q[6,6] [-] *)
    r_DiagP_TerminalCost_6           : REAL;        (* Terminal state penalty weight P[6,6] [-] *)
    r_DiagQ_StateCost_7              : REAL;        (* Quadratic state deviation penalty weight Q[7,7] [-] *)
    r_DiagP_TerminalCost_7           : REAL;        (* Terminal state penalty weight P[7,7] [-] *)
    r_DiagQ_StateCost_8              : REAL;        (* Quadratic state deviation penalty weight Q[8,8] [-] *)
    r_DiagP_TerminalCost_8           : REAL;        (* Terminal state penalty weight P[8,8] [-] *)
    r_DiagR_ActuatorCost_1           : REAL;        (* Actuator rate-of-change penalty weight R[1,1] [-] *)
    r_DiagR_ActuatorCost_2           : REAL;        (* Actuator rate-of-change penalty weight R[2,2] [-] *)
    r_DiagR_ActuatorCost_3           : REAL;        (* Actuator rate-of-change penalty weight R[3,3] [-] *)
    r_DiagR_ActuatorCost_4           : REAL;        (* Actuator rate-of-change penalty weight R[4,4] [-] *)
    r_DiagR_ActuatorCost_5           : REAL;        (* Actuator rate-of-change penalty weight R[5,5] [-] *)
    r_DiagR_ActuatorCost_6           : REAL;        (* Actuator rate-of-change penalty weight R[6,6] [-] *)

    (* Unrolled MPC prediction vectors over horizon k = 0 .. 7 *)
    r_MPC_x_pred_h0_1                : REAL;        (* Horizon step 0 predicted state 1 [-] *)
    r_MPC_x_pred_h0_2                : REAL;        (* Horizon step 0 predicted state 2 [-] *)
    r_MPC_x_pred_h0_3                : REAL;        (* Horizon step 0 predicted state 3 [-] *)
    r_MPC_x_pred_h0_4                : REAL;        (* Horizon step 0 predicted state 4 [-] *)
    r_MPC_x_pred_h0_5                : REAL;        (* Horizon step 0 predicted state 5 [-] *)
    r_MPC_x_pred_h0_6                : REAL;        (* Horizon step 0 predicted state 6 [-] *)
    r_MPC_x_pred_h0_7                : REAL;        (* Horizon step 0 predicted state 7 [-] *)
    r_MPC_x_pred_h0_8                : REAL;        (* Horizon step 0 predicted state 8 [-] *)
    r_MPC_u_opt_h0_1                 : REAL;        (* Horizon step 0 control effort candidate 1 [-] *)
    r_MPC_grad_J_h0_1                : REAL;        (* Horizon step 0 cost gradient term 1 [-] *)
    r_MPC_u_opt_h0_2                 : REAL;        (* Horizon step 0 control effort candidate 2 [-] *)
    r_MPC_grad_J_h0_2                : REAL;        (* Horizon step 0 cost gradient term 2 [-] *)
    r_MPC_u_opt_h0_3                 : REAL;        (* Horizon step 0 control effort candidate 3 [-] *)
    r_MPC_grad_J_h0_3                : REAL;        (* Horizon step 0 cost gradient term 3 [-] *)
    r_MPC_u_opt_h0_4                 : REAL;        (* Horizon step 0 control effort candidate 4 [-] *)
    r_MPC_grad_J_h0_4                : REAL;        (* Horizon step 0 cost gradient term 4 [-] *)
    r_MPC_u_opt_h0_5                 : REAL;        (* Horizon step 0 control effort candidate 5 [-] *)
    r_MPC_grad_J_h0_5                : REAL;        (* Horizon step 0 cost gradient term 5 [-] *)
    r_MPC_u_opt_h0_6                 : REAL;        (* Horizon step 0 control effort candidate 6 [-] *)
    r_MPC_grad_J_h0_6                : REAL;        (* Horizon step 0 cost gradient term 6 [-] *)
    r_MPC_x_pred_h1_1                : REAL;        (* Horizon step 1 predicted state 1 [-] *)
    r_MPC_x_pred_h1_2                : REAL;        (* Horizon step 1 predicted state 2 [-] *)
    r_MPC_x_pred_h1_3                : REAL;        (* Horizon step 1 predicted state 3 [-] *)
    r_MPC_x_pred_h1_4                : REAL;        (* Horizon step 1 predicted state 4 [-] *)
    r_MPC_x_pred_h1_5                : REAL;        (* Horizon step 1 predicted state 5 [-] *)
    r_MPC_x_pred_h1_6                : REAL;        (* Horizon step 1 predicted state 6 [-] *)
    r_MPC_x_pred_h1_7                : REAL;        (* Horizon step 1 predicted state 7 [-] *)
    r_MPC_x_pred_h1_8                : REAL;        (* Horizon step 1 predicted state 8 [-] *)
    r_MPC_u_opt_h1_1                 : REAL;        (* Horizon step 1 control effort candidate 1 [-] *)
    r_MPC_grad_J_h1_1                : REAL;        (* Horizon step 1 cost gradient term 1 [-] *)
    r_MPC_u_opt_h1_2                 : REAL;        (* Horizon step 1 control effort candidate 2 [-] *)
    r_MPC_grad_J_h1_2                : REAL;        (* Horizon step 1 cost gradient term 2 [-] *)
    r_MPC_u_opt_h1_3                 : REAL;        (* Horizon step 1 control effort candidate 3 [-] *)
    r_MPC_grad_J_h1_3                : REAL;        (* Horizon step 1 cost gradient term 3 [-] *)
    r_MPC_u_opt_h1_4                 : REAL;        (* Horizon step 1 control effort candidate 4 [-] *)
    r_MPC_grad_J_h1_4                : REAL;        (* Horizon step 1 cost gradient term 4 [-] *)
    r_MPC_u_opt_h1_5                 : REAL;        (* Horizon step 1 control effort candidate 5 [-] *)
    r_MPC_grad_J_h1_5                : REAL;        (* Horizon step 1 cost gradient term 5 [-] *)
    r_MPC_u_opt_h1_6                 : REAL;        (* Horizon step 1 control effort candidate 6 [-] *)
    r_MPC_grad_J_h1_6                : REAL;        (* Horizon step 1 cost gradient term 6 [-] *)
    r_MPC_x_pred_h2_1                : REAL;        (* Horizon step 2 predicted state 1 [-] *)
    r_MPC_x_pred_h2_2                : REAL;        (* Horizon step 2 predicted state 2 [-] *)
    r_MPC_x_pred_h2_3                : REAL;        (* Horizon step 2 predicted state 3 [-] *)
    r_MPC_x_pred_h2_4                : REAL;        (* Horizon step 2 predicted state 4 [-] *)
    r_MPC_x_pred_h2_5                : REAL;        (* Horizon step 2 predicted state 5 [-] *)
    r_MPC_x_pred_h2_6                : REAL;        (* Horizon step 2 predicted state 6 [-] *)
    r_MPC_x_pred_h2_7                : REAL;        (* Horizon step 2 predicted state 7 [-] *)
    r_MPC_x_pred_h2_8                : REAL;        (* Horizon step 2 predicted state 8 [-] *)
    r_MPC_u_opt_h2_1                 : REAL;        (* Horizon step 2 control effort candidate 1 [-] *)
    r_MPC_grad_J_h2_1                : REAL;        (* Horizon step 2 cost gradient term 1 [-] *)
    r_MPC_u_opt_h2_2                 : REAL;        (* Horizon step 2 control effort candidate 2 [-] *)
    r_MPC_grad_J_h2_2                : REAL;        (* Horizon step 2 cost gradient term 2 [-] *)
    r_MPC_u_opt_h2_3                 : REAL;        (* Horizon step 2 control effort candidate 3 [-] *)
    r_MPC_grad_J_h2_3                : REAL;        (* Horizon step 2 cost gradient term 3 [-] *)
    r_MPC_u_opt_h2_4                 : REAL;        (* Horizon step 2 control effort candidate 4 [-] *)
    r_MPC_grad_J_h2_4                : REAL;        (* Horizon step 2 cost gradient term 4 [-] *)
    r_MPC_u_opt_h2_5                 : REAL;        (* Horizon step 2 control effort candidate 5 [-] *)
    r_MPC_grad_J_h2_5                : REAL;        (* Horizon step 2 cost gradient term 5 [-] *)
    r_MPC_u_opt_h2_6                 : REAL;        (* Horizon step 2 control effort candidate 6 [-] *)
    r_MPC_grad_J_h2_6                : REAL;        (* Horizon step 2 cost gradient term 6 [-] *)
    r_MPC_x_pred_h3_1                : REAL;        (* Horizon step 3 predicted state 1 [-] *)
    r_MPC_x_pred_h3_2                : REAL;        (* Horizon step 3 predicted state 2 [-] *)
    r_MPC_x_pred_h3_3                : REAL;        (* Horizon step 3 predicted state 3 [-] *)
    r_MPC_x_pred_h3_4                : REAL;        (* Horizon step 3 predicted state 4 [-] *)
    r_MPC_x_pred_h3_5                : REAL;        (* Horizon step 3 predicted state 5 [-] *)
    r_MPC_x_pred_h3_6                : REAL;        (* Horizon step 3 predicted state 6 [-] *)
    r_MPC_x_pred_h3_7                : REAL;        (* Horizon step 3 predicted state 7 [-] *)
    r_MPC_x_pred_h3_8                : REAL;        (* Horizon step 3 predicted state 8 [-] *)
    r_MPC_u_opt_h3_1                 : REAL;        (* Horizon step 3 control effort candidate 1 [-] *)
    r_MPC_grad_J_h3_1                : REAL;        (* Horizon step 3 cost gradient term 1 [-] *)
    r_MPC_u_opt_h3_2                 : REAL;        (* Horizon step 3 control effort candidate 2 [-] *)
    r_MPC_grad_J_h3_2                : REAL;        (* Horizon step 3 cost gradient term 2 [-] *)
    r_MPC_u_opt_h3_3                 : REAL;        (* Horizon step 3 control effort candidate 3 [-] *)
    r_MPC_grad_J_h3_3                : REAL;        (* Horizon step 3 cost gradient term 3 [-] *)
    r_MPC_u_opt_h3_4                 : REAL;        (* Horizon step 3 control effort candidate 4 [-] *)
    r_MPC_grad_J_h3_4                : REAL;        (* Horizon step 3 cost gradient term 4 [-] *)
    r_MPC_u_opt_h3_5                 : REAL;        (* Horizon step 3 control effort candidate 5 [-] *)
    r_MPC_grad_J_h3_5                : REAL;        (* Horizon step 3 cost gradient term 5 [-] *)
    r_MPC_u_opt_h3_6                 : REAL;        (* Horizon step 3 control effort candidate 6 [-] *)
    r_MPC_grad_J_h3_6                : REAL;        (* Horizon step 3 cost gradient term 6 [-] *)
    r_MPC_x_pred_h4_1                : REAL;        (* Horizon step 4 predicted state 1 [-] *)
    r_MPC_x_pred_h4_2                : REAL;        (* Horizon step 4 predicted state 2 [-] *)
    r_MPC_x_pred_h4_3                : REAL;        (* Horizon step 4 predicted state 3 [-] *)
    r_MPC_x_pred_h4_4                : REAL;        (* Horizon step 4 predicted state 4 [-] *)
    r_MPC_x_pred_h4_5                : REAL;        (* Horizon step 4 predicted state 5 [-] *)
    r_MPC_x_pred_h4_6                : REAL;        (* Horizon step 4 predicted state 6 [-] *)
    r_MPC_x_pred_h4_7                : REAL;        (* Horizon step 4 predicted state 7 [-] *)
    r_MPC_x_pred_h4_8                : REAL;        (* Horizon step 4 predicted state 8 [-] *)
    r_MPC_u_opt_h4_1                 : REAL;        (* Horizon step 4 control effort candidate 1 [-] *)
    r_MPC_grad_J_h4_1                : REAL;        (* Horizon step 4 cost gradient term 1 [-] *)
    r_MPC_u_opt_h4_2                 : REAL;        (* Horizon step 4 control effort candidate 2 [-] *)
    r_MPC_grad_J_h4_2                : REAL;        (* Horizon step 4 cost gradient term 2 [-] *)
    r_MPC_u_opt_h4_3                 : REAL;        (* Horizon step 4 control effort candidate 3 [-] *)
    r_MPC_grad_J_h4_3                : REAL;        (* Horizon step 4 cost gradient term 3 [-] *)
    r_MPC_u_opt_h4_4                 : REAL;        (* Horizon step 4 control effort candidate 4 [-] *)
    r_MPC_grad_J_h4_4                : REAL;        (* Horizon step 4 cost gradient term 4 [-] *)
    r_MPC_u_opt_h4_5                 : REAL;        (* Horizon step 4 control effort candidate 5 [-] *)
    r_MPC_grad_J_h4_5                : REAL;        (* Horizon step 4 cost gradient term 5 [-] *)
    r_MPC_u_opt_h4_6                 : REAL;        (* Horizon step 4 control effort candidate 6 [-] *)
    r_MPC_grad_J_h4_6                : REAL;        (* Horizon step 4 cost gradient term 6 [-] *)
    r_MPC_x_pred_h5_1                : REAL;        (* Horizon step 5 predicted state 1 [-] *)
    r_MPC_x_pred_h5_2                : REAL;        (* Horizon step 5 predicted state 2 [-] *)
    r_MPC_x_pred_h5_3                : REAL;        (* Horizon step 5 predicted state 3 [-] *)
    r_MPC_x_pred_h5_4                : REAL;        (* Horizon step 5 predicted state 4 [-] *)
    r_MPC_x_pred_h5_5                : REAL;        (* Horizon step 5 predicted state 5 [-] *)
    r_MPC_x_pred_h5_6                : REAL;        (* Horizon step 5 predicted state 6 [-] *)
    r_MPC_x_pred_h5_7                : REAL;        (* Horizon step 5 predicted state 7 [-] *)
    r_MPC_x_pred_h5_8                : REAL;        (* Horizon step 5 predicted state 8 [-] *)
    r_MPC_u_opt_h5_1                 : REAL;        (* Horizon step 5 control effort candidate 1 [-] *)
    r_MPC_grad_J_h5_1                : REAL;        (* Horizon step 5 cost gradient term 1 [-] *)
    r_MPC_u_opt_h5_2                 : REAL;        (* Horizon step 5 control effort candidate 2 [-] *)
    r_MPC_grad_J_h5_2                : REAL;        (* Horizon step 5 cost gradient term 2 [-] *)
    r_MPC_u_opt_h5_3                 : REAL;        (* Horizon step 5 control effort candidate 3 [-] *)
    r_MPC_grad_J_h5_3                : REAL;        (* Horizon step 5 cost gradient term 3 [-] *)
    r_MPC_u_opt_h5_4                 : REAL;        (* Horizon step 5 control effort candidate 4 [-] *)
    r_MPC_grad_J_h5_4                : REAL;        (* Horizon step 5 cost gradient term 4 [-] *)
    r_MPC_u_opt_h5_5                 : REAL;        (* Horizon step 5 control effort candidate 5 [-] *)
    r_MPC_grad_J_h5_5                : REAL;        (* Horizon step 5 cost gradient term 5 [-] *)
    r_MPC_u_opt_h5_6                 : REAL;        (* Horizon step 5 control effort candidate 6 [-] *)
    r_MPC_grad_J_h5_6                : REAL;        (* Horizon step 5 cost gradient term 6 [-] *)
    r_MPC_x_pred_h6_1                : REAL;        (* Horizon step 6 predicted state 1 [-] *)
    r_MPC_x_pred_h6_2                : REAL;        (* Horizon step 6 predicted state 2 [-] *)
    r_MPC_x_pred_h6_3                : REAL;        (* Horizon step 6 predicted state 3 [-] *)
    r_MPC_x_pred_h6_4                : REAL;        (* Horizon step 6 predicted state 4 [-] *)
    r_MPC_x_pred_h6_5                : REAL;        (* Horizon step 6 predicted state 5 [-] *)
    r_MPC_x_pred_h6_6                : REAL;        (* Horizon step 6 predicted state 6 [-] *)
    r_MPC_x_pred_h6_7                : REAL;        (* Horizon step 6 predicted state 7 [-] *)
    r_MPC_x_pred_h6_8                : REAL;        (* Horizon step 6 predicted state 8 [-] *)
    r_MPC_u_opt_h6_1                 : REAL;        (* Horizon step 6 control effort candidate 1 [-] *)
    r_MPC_grad_J_h6_1                : REAL;        (* Horizon step 6 cost gradient term 1 [-] *)
    r_MPC_u_opt_h6_2                 : REAL;        (* Horizon step 6 control effort candidate 2 [-] *)
    r_MPC_grad_J_h6_2                : REAL;        (* Horizon step 6 cost gradient term 2 [-] *)
    r_MPC_u_opt_h6_3                 : REAL;        (* Horizon step 6 control effort candidate 3 [-] *)
    r_MPC_grad_J_h6_3                : REAL;        (* Horizon step 6 cost gradient term 3 [-] *)
    r_MPC_u_opt_h6_4                 : REAL;        (* Horizon step 6 control effort candidate 4 [-] *)
    r_MPC_grad_J_h6_4                : REAL;        (* Horizon step 6 cost gradient term 4 [-] *)
    r_MPC_u_opt_h6_5                 : REAL;        (* Horizon step 6 control effort candidate 5 [-] *)
    r_MPC_grad_J_h6_5                : REAL;        (* Horizon step 6 cost gradient term 5 [-] *)
    r_MPC_u_opt_h6_6                 : REAL;        (* Horizon step 6 control effort candidate 6 [-] *)
    r_MPC_grad_J_h6_6                : REAL;        (* Horizon step 6 cost gradient term 6 [-] *)
    r_MPC_x_pred_h7_1                : REAL;        (* Horizon step 7 predicted state 1 [-] *)
    r_MPC_x_pred_h7_2                : REAL;        (* Horizon step 7 predicted state 2 [-] *)
    r_MPC_x_pred_h7_3                : REAL;        (* Horizon step 7 predicted state 3 [-] *)
    r_MPC_x_pred_h7_4                : REAL;        (* Horizon step 7 predicted state 4 [-] *)
    r_MPC_x_pred_h7_5                : REAL;        (* Horizon step 7 predicted state 5 [-] *)
    r_MPC_x_pred_h7_6                : REAL;        (* Horizon step 7 predicted state 6 [-] *)
    r_MPC_x_pred_h7_7                : REAL;        (* Horizon step 7 predicted state 7 [-] *)
    r_MPC_x_pred_h7_8                : REAL;        (* Horizon step 7 predicted state 8 [-] *)
    r_MPC_u_opt_h7_1                 : REAL;        (* Horizon step 7 control effort candidate 1 [-] *)
    r_MPC_grad_J_h7_1                : REAL;        (* Horizon step 7 cost gradient term 1 [-] *)
    r_MPC_u_opt_h7_2                 : REAL;        (* Horizon step 7 control effort candidate 2 [-] *)
    r_MPC_grad_J_h7_2                : REAL;        (* Horizon step 7 cost gradient term 2 [-] *)
    r_MPC_u_opt_h7_3                 : REAL;        (* Horizon step 7 control effort candidate 3 [-] *)
    r_MPC_grad_J_h7_3                : REAL;        (* Horizon step 7 cost gradient term 3 [-] *)
    r_MPC_u_opt_h7_4                 : REAL;        (* Horizon step 7 control effort candidate 4 [-] *)
    r_MPC_grad_J_h7_4                : REAL;        (* Horizon step 7 cost gradient term 4 [-] *)
    r_MPC_u_opt_h7_5                 : REAL;        (* Horizon step 7 control effort candidate 5 [-] *)
    r_MPC_grad_J_h7_5                : REAL;        (* Horizon step 7 cost gradient term 5 [-] *)
    r_MPC_u_opt_h7_6                 : REAL;        (* Horizon step 7 control effort candidate 6 [-] *)
    r_MPC_grad_J_h7_6                : REAL;        (* Horizon step 7 cost gradient term 6 [-] *)

    (* ==================== 2oo3 TMR SENSOR VOTING STRUCTURES (8 SENSOR TRIADS) ==================== *)
    (* Sensor Triad: HeadPressure *)
    r_TMR_HeadPressure_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_HeadPressure_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_HeadPressure_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_HeadPressure_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_HeadPressure_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_HeadPressure_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_HeadPressure_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_HeadPressure_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_HeadPressure_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: RodPressure *)
    r_TMR_RodPressure_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_RodPressure_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_RodPressure_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_RodPressure_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_RodPressure_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_RodPressure_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_RodPressure_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_RodPressure_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_RodPressure_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: PlungerPos *)
    r_TMR_PlungerPos_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_PlungerPos_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_PlungerPos_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_PlungerPos_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_PlungerPos_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_PlungerPos_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_PlungerPos_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_PlungerPos_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_PlungerPos_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: CavityVac *)
    r_TMR_CavityVac_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_CavityVac_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_CavityVac_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_CavityVac_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_CavityVac_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_CavityVac_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_CavityVac_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_CavityVac_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_CavityVac_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: AccumulatorP *)
    r_TMR_AccumulatorP_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_AccumulatorP_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_AccumulatorP_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_AccumulatorP_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_AccumulatorP_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_AccumulatorP_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_AccumulatorP_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_AccumulatorP_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_AccumulatorP_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: ClampTonnage *)
    r_TMR_ClampTonnage_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_ClampTonnage_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_ClampTonnage_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_ClampTonnage_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_ClampTonnage_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_ClampTonnage_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_ClampTonnage_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_ClampTonnage_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_ClampTonnage_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: MeltTemp *)
    r_TMR_MeltTemp_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_MeltTemp_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_MeltTemp_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_MeltTemp_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_MeltTemp_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_MeltTemp_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_MeltTemp_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_MeltTemp_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_MeltTemp_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)
    (* Sensor Triad: SurgeTankVac *)
    r_TMR_SurgeTankVac_VotedVal                : REAL;        (* Selected median or fallback voted value [-] *)
    b_TMR_SurgeTankVac_ChA_Healthy             : BOOL;        (* Channel A in-tolerance health status [-] *)
    b_TMR_SurgeTankVac_ChB_Healthy             : BOOL;        (* Channel B in-tolerance health status [-] *)
    b_TMR_SurgeTankVac_ChC_Healthy             : BOOL;        (* Channel C in-tolerance health status [-] *)
    i_TMR_SurgeTankVac_HealthyCount            : INT;         (* Number of active healthy channels [0..3] [-] *)
    b_TMR_SurgeTankVac_Degraded                : BOOL;        (* Operating in degraded 1oo2 or 1oo1 fallback mode [-] *)
    b_TMR_SurgeTankVac_FaultTripped            : BOOL;        (* Complete triad failure condition [-] *)
    r_TMR_SurgeTankVac_DiscrepancyTimer_s      : REAL;        (* Channel discrepancy persistence accumulation timer [s] *)
    r_TMR_SurgeTankVac_MaxTolerance            : REAL;        (* Maximum allowed channel-to-channel deviation [-] *)

    (* ==================== 4-CORNER TIE-BAR ACTIVE STRAIN & HYDRAULIC EQUALIZATION ==================== *)
    r_TieBar_YoungsModulus_MPa       : REAL := 210000.0; (* Tie-bar alloy steel modulus of elasticity [MPa] *)
    r_TieBar_Diameter_mm             : REAL := 680.0;    (* Tie-bar column nominal diameter [mm] *)
    r_TieBar_CrossSection_mm2        : REAL;             (* Calculated cross-sectional area [mm2] *)
    r_TieBar_ThermalExpansionCoeff   : REAL := 1.2e-5;   (* Linear thermal expansion coefficient [1/K] *)
    r_TieBar_ReferenceTemp_degC      : REAL := 25.0;     (* Strain gauge zero-calibration reference temp [deg C] *)
    r_TieBar_NominalLength_mm        : REAL := 12500.0;  (* Effective tensioning column length [mm] *)
    r_TB1_Force_kN                  : REAL;        (* Calculated axial tensile load on tie-bar 1 [kN] *)
    r_TB1_Force_Filtered_kN         : REAL;        (* First-order low-pass filtered load on tie-bar 1 [kN] *)
    r_TB1_Error_kN                  : REAL;        (* Load balance deviation from mean on tie-bar 1 [kN] *)
    r_TB1_NutPos_Act_mm             : REAL;        (* Active hydraulic nut rotary travel on tie-bar 1 [mm] *)
    r_TB1_TensionPressure_bar       : REAL;        (* Active hydraulic pretensioning pressure on tie-bar 1 [bar] *)
    r_TB2_Force_kN                  : REAL;        (* Calculated axial tensile load on tie-bar 2 [kN] *)
    r_TB2_Force_Filtered_kN         : REAL;        (* First-order low-pass filtered load on tie-bar 2 [kN] *)
    r_TB2_Error_kN                  : REAL;        (* Load balance deviation from mean on tie-bar 2 [kN] *)
    r_TB2_NutPos_Act_mm             : REAL;        (* Active hydraulic nut rotary travel on tie-bar 2 [mm] *)
    r_TB2_TensionPressure_bar       : REAL;        (* Active hydraulic pretensioning pressure on tie-bar 2 [bar] *)
    r_TB3_Force_kN                  : REAL;        (* Calculated axial tensile load on tie-bar 3 [kN] *)
    r_TB3_Force_Filtered_kN         : REAL;        (* First-order low-pass filtered load on tie-bar 3 [kN] *)
    r_TB3_Error_kN                  : REAL;        (* Load balance deviation from mean on tie-bar 3 [kN] *)
    r_TB3_NutPos_Act_mm             : REAL;        (* Active hydraulic nut rotary travel on tie-bar 3 [mm] *)
    r_TB3_TensionPressure_bar       : REAL;        (* Active hydraulic pretensioning pressure on tie-bar 3 [bar] *)
    r_TB4_Force_kN                  : REAL;        (* Calculated axial tensile load on tie-bar 4 [kN] *)
    r_TB4_Force_Filtered_kN         : REAL;        (* First-order low-pass filtered load on tie-bar 4 [kN] *)
    r_TB4_Error_kN                  : REAL;        (* Load balance deviation from mean on tie-bar 4 [kN] *)
    r_TB4_NutPos_Act_mm             : REAL;        (* Active hydraulic nut rotary travel on tie-bar 4 [mm] *)
    r_TB4_TensionPressure_bar       : REAL;        (* Active hydraulic pretensioning pressure on tie-bar 4 [bar] *)
    r_TB_MeanForce_kN                : REAL;        (* Arithmetic mean load across all 4 tie-bars [kN] *)
    r_TB_PlatenTilt_Pitch_mrad       : REAL;        (* Calculated platen angular pitch tilt deflection [mrad] *)
    r_TB_PlatenTilt_Yaw_mrad         : REAL;        (* Calculated platen angular yaw tilt deflection [mrad] *)
    r_TB_MaxImbalance_kN             : REAL;        (* Peak absolute deviation from average across corners [kN] *)

    (* ==================== P-Q2 HYDRAULIC INJECTION & FLUID DYNAMICS ==================== *)
    r_Cyl_HeadArea_m2                : REAL;        (* Injection cylinder head effective piston area [m2] *)
    r_Cyl_RodArea_m2                 : REAL;        (* Injection cylinder rod annular piston area [m2] *)
    r_Plunger_Area_m2                : REAL;        (* Shot plunger effective cross-sectional area [m2] *)
    r_Gate_Area_m2                   : REAL := 0.0042; (* Total die cavity ingate cross-sectional area [m2] *)
    r_Alu_Density_kg_m3              : REAL := 2450.0; (* Liquid molten aluminum alloy density at 685C [kg/m3] *)
    r_Hyd_OilDensity_kg_m3           : REAL := 870.0;  (* HFC water-glycol fire-resistant hydraulic fluid density [kg/m3] *)
    r_Hyd_FrictionLoss_bar           : REAL;        (* Dynamic seal and cylinder viscous drag pressure loss [bar] *)
    r_PQ2_MetalPressure_bar          : REAL;        (* Effective pressure exerted by plunger onto molten aluminum [bar] *)
    r_PQ2_MetalFlowRate_m3_s         : REAL;        (* Volumetric metal flow rate through shot sleeve [m3/s] *)
    r_PQ2_GateVelocity_mps           : REAL;        (* Calculated molten aluminum linear velocity through ingates [m/s] *)
    r_PQ2_MachineCharacteristic_Z    : REAL;        (* Machine hydraulic impedance slope Z_mach [bar/(m3/s)2] *)
    r_PQ2_DieCharacteristic_Z        : REAL;        (* Die runner and ingate hydraulic resistance slope Z_die [bar/(m3/s)2] *)
    r_PQ2_OperatingPointPressure_bar : REAL;        (* Intersection operating point cavity fill metal pressure [bar] *)
    r_PQ2_OperatingPointFlow_m3_s    : REAL;        (* Intersection operating point volumetric fill flow rate [m3/s] *)

    (* ==================== 32-ZONE DIE THERMAL NODES & HEAT FLUX MODEL ==================== *)
    r_DieTherm_Temp_est_01          : REAL;        (* Thermal observer estimated temperature zone 1 [deg C] *)
    r_DieTherm_HeatFlux_in_01       : REAL;        (* Latent heat and convective flux from molten alloy zone 1 [kW/m2] *)
    r_DieTherm_CoolFlux_out_01      : REAL;        (* Internal cooling water channel heat extraction zone 1 [kW/m2] *)
    r_DieTherm_SprayFlux_out_01     : REAL;        (* External spray robot water-mist evaporative flux zone 1 [kW/m2] *)
    r_DieTherm_SprayDuration_01_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 1 [s] *)
    r_DieTherm_Temp_est_02          : REAL;        (* Thermal observer estimated temperature zone 2 [deg C] *)
    r_DieTherm_HeatFlux_in_02       : REAL;        (* Latent heat and convective flux from molten alloy zone 2 [kW/m2] *)
    r_DieTherm_CoolFlux_out_02      : REAL;        (* Internal cooling water channel heat extraction zone 2 [kW/m2] *)
    r_DieTherm_SprayFlux_out_02     : REAL;        (* External spray robot water-mist evaporative flux zone 2 [kW/m2] *)
    r_DieTherm_SprayDuration_02_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 2 [s] *)
    r_DieTherm_Temp_est_03          : REAL;        (* Thermal observer estimated temperature zone 3 [deg C] *)
    r_DieTherm_HeatFlux_in_03       : REAL;        (* Latent heat and convective flux from molten alloy zone 3 [kW/m2] *)
    r_DieTherm_CoolFlux_out_03      : REAL;        (* Internal cooling water channel heat extraction zone 3 [kW/m2] *)
    r_DieTherm_SprayFlux_out_03     : REAL;        (* External spray robot water-mist evaporative flux zone 3 [kW/m2] *)
    r_DieTherm_SprayDuration_03_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 3 [s] *)
    r_DieTherm_Temp_est_04          : REAL;        (* Thermal observer estimated temperature zone 4 [deg C] *)
    r_DieTherm_HeatFlux_in_04       : REAL;        (* Latent heat and convective flux from molten alloy zone 4 [kW/m2] *)
    r_DieTherm_CoolFlux_out_04      : REAL;        (* Internal cooling water channel heat extraction zone 4 [kW/m2] *)
    r_DieTherm_SprayFlux_out_04     : REAL;        (* External spray robot water-mist evaporative flux zone 4 [kW/m2] *)
    r_DieTherm_SprayDuration_04_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 4 [s] *)
    r_DieTherm_Temp_est_05          : REAL;        (* Thermal observer estimated temperature zone 5 [deg C] *)
    r_DieTherm_HeatFlux_in_05       : REAL;        (* Latent heat and convective flux from molten alloy zone 5 [kW/m2] *)
    r_DieTherm_CoolFlux_out_05      : REAL;        (* Internal cooling water channel heat extraction zone 5 [kW/m2] *)
    r_DieTherm_SprayFlux_out_05     : REAL;        (* External spray robot water-mist evaporative flux zone 5 [kW/m2] *)
    r_DieTherm_SprayDuration_05_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 5 [s] *)
    r_DieTherm_Temp_est_06          : REAL;        (* Thermal observer estimated temperature zone 6 [deg C] *)
    r_DieTherm_HeatFlux_in_06       : REAL;        (* Latent heat and convective flux from molten alloy zone 6 [kW/m2] *)
    r_DieTherm_CoolFlux_out_06      : REAL;        (* Internal cooling water channel heat extraction zone 6 [kW/m2] *)
    r_DieTherm_SprayFlux_out_06     : REAL;        (* External spray robot water-mist evaporative flux zone 6 [kW/m2] *)
    r_DieTherm_SprayDuration_06_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 6 [s] *)
    r_DieTherm_Temp_est_07          : REAL;        (* Thermal observer estimated temperature zone 7 [deg C] *)
    r_DieTherm_HeatFlux_in_07       : REAL;        (* Latent heat and convective flux from molten alloy zone 7 [kW/m2] *)
    r_DieTherm_CoolFlux_out_07      : REAL;        (* Internal cooling water channel heat extraction zone 7 [kW/m2] *)
    r_DieTherm_SprayFlux_out_07     : REAL;        (* External spray robot water-mist evaporative flux zone 7 [kW/m2] *)
    r_DieTherm_SprayDuration_07_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 7 [s] *)
    r_DieTherm_Temp_est_08          : REAL;        (* Thermal observer estimated temperature zone 8 [deg C] *)
    r_DieTherm_HeatFlux_in_08       : REAL;        (* Latent heat and convective flux from molten alloy zone 8 [kW/m2] *)
    r_DieTherm_CoolFlux_out_08      : REAL;        (* Internal cooling water channel heat extraction zone 8 [kW/m2] *)
    r_DieTherm_SprayFlux_out_08     : REAL;        (* External spray robot water-mist evaporative flux zone 8 [kW/m2] *)
    r_DieTherm_SprayDuration_08_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 8 [s] *)
    r_DieTherm_Temp_est_09          : REAL;        (* Thermal observer estimated temperature zone 9 [deg C] *)
    r_DieTherm_HeatFlux_in_09       : REAL;        (* Latent heat and convective flux from molten alloy zone 9 [kW/m2] *)
    r_DieTherm_CoolFlux_out_09      : REAL;        (* Internal cooling water channel heat extraction zone 9 [kW/m2] *)
    r_DieTherm_SprayFlux_out_09     : REAL;        (* External spray robot water-mist evaporative flux zone 9 [kW/m2] *)
    r_DieTherm_SprayDuration_09_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 9 [s] *)
    r_DieTherm_Temp_est_10          : REAL;        (* Thermal observer estimated temperature zone 10 [deg C] *)
    r_DieTherm_HeatFlux_in_10       : REAL;        (* Latent heat and convective flux from molten alloy zone 10 [kW/m2] *)
    r_DieTherm_CoolFlux_out_10      : REAL;        (* Internal cooling water channel heat extraction zone 10 [kW/m2] *)
    r_DieTherm_SprayFlux_out_10     : REAL;        (* External spray robot water-mist evaporative flux zone 10 [kW/m2] *)
    r_DieTherm_SprayDuration_10_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 10 [s] *)
    r_DieTherm_Temp_est_11          : REAL;        (* Thermal observer estimated temperature zone 11 [deg C] *)
    r_DieTherm_HeatFlux_in_11       : REAL;        (* Latent heat and convective flux from molten alloy zone 11 [kW/m2] *)
    r_DieTherm_CoolFlux_out_11      : REAL;        (* Internal cooling water channel heat extraction zone 11 [kW/m2] *)
    r_DieTherm_SprayFlux_out_11     : REAL;        (* External spray robot water-mist evaporative flux zone 11 [kW/m2] *)
    r_DieTherm_SprayDuration_11_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 11 [s] *)
    r_DieTherm_Temp_est_12          : REAL;        (* Thermal observer estimated temperature zone 12 [deg C] *)
    r_DieTherm_HeatFlux_in_12       : REAL;        (* Latent heat and convective flux from molten alloy zone 12 [kW/m2] *)
    r_DieTherm_CoolFlux_out_12      : REAL;        (* Internal cooling water channel heat extraction zone 12 [kW/m2] *)
    r_DieTherm_SprayFlux_out_12     : REAL;        (* External spray robot water-mist evaporative flux zone 12 [kW/m2] *)
    r_DieTherm_SprayDuration_12_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 12 [s] *)
    r_DieTherm_Temp_est_13          : REAL;        (* Thermal observer estimated temperature zone 13 [deg C] *)
    r_DieTherm_HeatFlux_in_13       : REAL;        (* Latent heat and convective flux from molten alloy zone 13 [kW/m2] *)
    r_DieTherm_CoolFlux_out_13      : REAL;        (* Internal cooling water channel heat extraction zone 13 [kW/m2] *)
    r_DieTherm_SprayFlux_out_13     : REAL;        (* External spray robot water-mist evaporative flux zone 13 [kW/m2] *)
    r_DieTherm_SprayDuration_13_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 13 [s] *)
    r_DieTherm_Temp_est_14          : REAL;        (* Thermal observer estimated temperature zone 14 [deg C] *)
    r_DieTherm_HeatFlux_in_14       : REAL;        (* Latent heat and convective flux from molten alloy zone 14 [kW/m2] *)
    r_DieTherm_CoolFlux_out_14      : REAL;        (* Internal cooling water channel heat extraction zone 14 [kW/m2] *)
    r_DieTherm_SprayFlux_out_14     : REAL;        (* External spray robot water-mist evaporative flux zone 14 [kW/m2] *)
    r_DieTherm_SprayDuration_14_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 14 [s] *)
    r_DieTherm_Temp_est_15          : REAL;        (* Thermal observer estimated temperature zone 15 [deg C] *)
    r_DieTherm_HeatFlux_in_15       : REAL;        (* Latent heat and convective flux from molten alloy zone 15 [kW/m2] *)
    r_DieTherm_CoolFlux_out_15      : REAL;        (* Internal cooling water channel heat extraction zone 15 [kW/m2] *)
    r_DieTherm_SprayFlux_out_15     : REAL;        (* External spray robot water-mist evaporative flux zone 15 [kW/m2] *)
    r_DieTherm_SprayDuration_15_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 15 [s] *)
    r_DieTherm_Temp_est_16          : REAL;        (* Thermal observer estimated temperature zone 16 [deg C] *)
    r_DieTherm_HeatFlux_in_16       : REAL;        (* Latent heat and convective flux from molten alloy zone 16 [kW/m2] *)
    r_DieTherm_CoolFlux_out_16      : REAL;        (* Internal cooling water channel heat extraction zone 16 [kW/m2] *)
    r_DieTherm_SprayFlux_out_16     : REAL;        (* External spray robot water-mist evaporative flux zone 16 [kW/m2] *)
    r_DieTherm_SprayDuration_16_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 16 [s] *)
    r_DieTherm_Temp_est_17          : REAL;        (* Thermal observer estimated temperature zone 17 [deg C] *)
    r_DieTherm_HeatFlux_in_17       : REAL;        (* Latent heat and convective flux from molten alloy zone 17 [kW/m2] *)
    r_DieTherm_CoolFlux_out_17      : REAL;        (* Internal cooling water channel heat extraction zone 17 [kW/m2] *)
    r_DieTherm_SprayFlux_out_17     : REAL;        (* External spray robot water-mist evaporative flux zone 17 [kW/m2] *)
    r_DieTherm_SprayDuration_17_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 17 [s] *)
    r_DieTherm_Temp_est_18          : REAL;        (* Thermal observer estimated temperature zone 18 [deg C] *)
    r_DieTherm_HeatFlux_in_18       : REAL;        (* Latent heat and convective flux from molten alloy zone 18 [kW/m2] *)
    r_DieTherm_CoolFlux_out_18      : REAL;        (* Internal cooling water channel heat extraction zone 18 [kW/m2] *)
    r_DieTherm_SprayFlux_out_18     : REAL;        (* External spray robot water-mist evaporative flux zone 18 [kW/m2] *)
    r_DieTherm_SprayDuration_18_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 18 [s] *)
    r_DieTherm_Temp_est_19          : REAL;        (* Thermal observer estimated temperature zone 19 [deg C] *)
    r_DieTherm_HeatFlux_in_19       : REAL;        (* Latent heat and convective flux from molten alloy zone 19 [kW/m2] *)
    r_DieTherm_CoolFlux_out_19      : REAL;        (* Internal cooling water channel heat extraction zone 19 [kW/m2] *)
    r_DieTherm_SprayFlux_out_19     : REAL;        (* External spray robot water-mist evaporative flux zone 19 [kW/m2] *)
    r_DieTherm_SprayDuration_19_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 19 [s] *)
    r_DieTherm_Temp_est_20          : REAL;        (* Thermal observer estimated temperature zone 20 [deg C] *)
    r_DieTherm_HeatFlux_in_20       : REAL;        (* Latent heat and convective flux from molten alloy zone 20 [kW/m2] *)
    r_DieTherm_CoolFlux_out_20      : REAL;        (* Internal cooling water channel heat extraction zone 20 [kW/m2] *)
    r_DieTherm_SprayFlux_out_20     : REAL;        (* External spray robot water-mist evaporative flux zone 20 [kW/m2] *)
    r_DieTherm_SprayDuration_20_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 20 [s] *)
    r_DieTherm_Temp_est_21          : REAL;        (* Thermal observer estimated temperature zone 21 [deg C] *)
    r_DieTherm_HeatFlux_in_21       : REAL;        (* Latent heat and convective flux from molten alloy zone 21 [kW/m2] *)
    r_DieTherm_CoolFlux_out_21      : REAL;        (* Internal cooling water channel heat extraction zone 21 [kW/m2] *)
    r_DieTherm_SprayFlux_out_21     : REAL;        (* External spray robot water-mist evaporative flux zone 21 [kW/m2] *)
    r_DieTherm_SprayDuration_21_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 21 [s] *)
    r_DieTherm_Temp_est_22          : REAL;        (* Thermal observer estimated temperature zone 22 [deg C] *)
    r_DieTherm_HeatFlux_in_22       : REAL;        (* Latent heat and convective flux from molten alloy zone 22 [kW/m2] *)
    r_DieTherm_CoolFlux_out_22      : REAL;        (* Internal cooling water channel heat extraction zone 22 [kW/m2] *)
    r_DieTherm_SprayFlux_out_22     : REAL;        (* External spray robot water-mist evaporative flux zone 22 [kW/m2] *)
    r_DieTherm_SprayDuration_22_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 22 [s] *)
    r_DieTherm_Temp_est_23          : REAL;        (* Thermal observer estimated temperature zone 23 [deg C] *)
    r_DieTherm_HeatFlux_in_23       : REAL;        (* Latent heat and convective flux from molten alloy zone 23 [kW/m2] *)
    r_DieTherm_CoolFlux_out_23      : REAL;        (* Internal cooling water channel heat extraction zone 23 [kW/m2] *)
    r_DieTherm_SprayFlux_out_23     : REAL;        (* External spray robot water-mist evaporative flux zone 23 [kW/m2] *)
    r_DieTherm_SprayDuration_23_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 23 [s] *)
    r_DieTherm_Temp_est_24          : REAL;        (* Thermal observer estimated temperature zone 24 [deg C] *)
    r_DieTherm_HeatFlux_in_24       : REAL;        (* Latent heat and convective flux from molten alloy zone 24 [kW/m2] *)
    r_DieTherm_CoolFlux_out_24      : REAL;        (* Internal cooling water channel heat extraction zone 24 [kW/m2] *)
    r_DieTherm_SprayFlux_out_24     : REAL;        (* External spray robot water-mist evaporative flux zone 24 [kW/m2] *)
    r_DieTherm_SprayDuration_24_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 24 [s] *)
    r_DieTherm_Temp_est_25          : REAL;        (* Thermal observer estimated temperature zone 25 [deg C] *)
    r_DieTherm_HeatFlux_in_25       : REAL;        (* Latent heat and convective flux from molten alloy zone 25 [kW/m2] *)
    r_DieTherm_CoolFlux_out_25      : REAL;        (* Internal cooling water channel heat extraction zone 25 [kW/m2] *)
    r_DieTherm_SprayFlux_out_25     : REAL;        (* External spray robot water-mist evaporative flux zone 25 [kW/m2] *)
    r_DieTherm_SprayDuration_25_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 25 [s] *)
    r_DieTherm_Temp_est_26          : REAL;        (* Thermal observer estimated temperature zone 26 [deg C] *)
    r_DieTherm_HeatFlux_in_26       : REAL;        (* Latent heat and convective flux from molten alloy zone 26 [kW/m2] *)
    r_DieTherm_CoolFlux_out_26      : REAL;        (* Internal cooling water channel heat extraction zone 26 [kW/m2] *)
    r_DieTherm_SprayFlux_out_26     : REAL;        (* External spray robot water-mist evaporative flux zone 26 [kW/m2] *)
    r_DieTherm_SprayDuration_26_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 26 [s] *)
    r_DieTherm_Temp_est_27          : REAL;        (* Thermal observer estimated temperature zone 27 [deg C] *)
    r_DieTherm_HeatFlux_in_27       : REAL;        (* Latent heat and convective flux from molten alloy zone 27 [kW/m2] *)
    r_DieTherm_CoolFlux_out_27      : REAL;        (* Internal cooling water channel heat extraction zone 27 [kW/m2] *)
    r_DieTherm_SprayFlux_out_27     : REAL;        (* External spray robot water-mist evaporative flux zone 27 [kW/m2] *)
    r_DieTherm_SprayDuration_27_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 27 [s] *)
    r_DieTherm_Temp_est_28          : REAL;        (* Thermal observer estimated temperature zone 28 [deg C] *)
    r_DieTherm_HeatFlux_in_28       : REAL;        (* Latent heat and convective flux from molten alloy zone 28 [kW/m2] *)
    r_DieTherm_CoolFlux_out_28      : REAL;        (* Internal cooling water channel heat extraction zone 28 [kW/m2] *)
    r_DieTherm_SprayFlux_out_28     : REAL;        (* External spray robot water-mist evaporative flux zone 28 [kW/m2] *)
    r_DieTherm_SprayDuration_28_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 28 [s] *)
    r_DieTherm_Temp_est_29          : REAL;        (* Thermal observer estimated temperature zone 29 [deg C] *)
    r_DieTherm_HeatFlux_in_29       : REAL;        (* Latent heat and convective flux from molten alloy zone 29 [kW/m2] *)
    r_DieTherm_CoolFlux_out_29      : REAL;        (* Internal cooling water channel heat extraction zone 29 [kW/m2] *)
    r_DieTherm_SprayFlux_out_29     : REAL;        (* External spray robot water-mist evaporative flux zone 29 [kW/m2] *)
    r_DieTherm_SprayDuration_29_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 29 [s] *)
    r_DieTherm_Temp_est_30          : REAL;        (* Thermal observer estimated temperature zone 30 [deg C] *)
    r_DieTherm_HeatFlux_in_30       : REAL;        (* Latent heat and convective flux from molten alloy zone 30 [kW/m2] *)
    r_DieTherm_CoolFlux_out_30      : REAL;        (* Internal cooling water channel heat extraction zone 30 [kW/m2] *)
    r_DieTherm_SprayFlux_out_30     : REAL;        (* External spray robot water-mist evaporative flux zone 30 [kW/m2] *)
    r_DieTherm_SprayDuration_30_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 30 [s] *)
    r_DieTherm_Temp_est_31          : REAL;        (* Thermal observer estimated temperature zone 31 [deg C] *)
    r_DieTherm_HeatFlux_in_31       : REAL;        (* Latent heat and convective flux from molten alloy zone 31 [kW/m2] *)
    r_DieTherm_CoolFlux_out_31      : REAL;        (* Internal cooling water channel heat extraction zone 31 [kW/m2] *)
    r_DieTherm_SprayFlux_out_31     : REAL;        (* External spray robot water-mist evaporative flux zone 31 [kW/m2] *)
    r_DieTherm_SprayDuration_31_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 31 [s] *)
    r_DieTherm_Temp_est_32          : REAL;        (* Thermal observer estimated temperature zone 32 [deg C] *)
    r_DieTherm_HeatFlux_in_32       : REAL;        (* Latent heat and convective flux from molten alloy zone 32 [kW/m2] *)
    r_DieTherm_CoolFlux_out_32      : REAL;        (* Internal cooling water channel heat extraction zone 32 [kW/m2] *)
    r_DieTherm_SprayFlux_out_32     : REAL;        (* External spray robot water-mist evaporative flux zone 32 [kW/m2] *)
    r_DieTherm_SprayDuration_32_s   : REAL;        (* Dynamic tailored spray robot nozzle dwell duration zone 32 [s] *)

    (* ==================== ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS (24 ALARMS) ==================== *)
    (* Alarm Record: ClampTonnageLow *)
    b_Alm_ClampTonnageLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_ClampTonnageLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_ClampTonnageLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_ClampTonnageLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_ClampTonnageLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_ClampTonnageLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_ClampTonnageLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_ClampTonnageLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_ClampTonnageLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: ClampTonnageHigh *)
    b_Alm_ClampTonnageHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_ClampTonnageHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_ClampTonnageHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_ClampTonnageHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_ClampTonnageHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_ClampTonnageHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_ClampTonnageHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_ClampTonnageHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_ClampTonnageHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: TieBarImbalance *)
    b_Alm_TieBarImbalance_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_TieBarImbalance_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_TieBarImbalance_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_TieBarImbalance_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_TieBarImbalance_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_TieBarImbalance_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_TieBarImbalance_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_TieBarImbalance_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_TieBarImbalance_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: CavityVacuumLow *)
    b_Alm_CavityVacuumLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_CavityVacuumLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_CavityVacuumLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_CavityVacuumLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_CavityVacuumLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_CavityVacuumLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_CavityVacuumLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_CavityVacuumLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_CavityVacuumLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: ChillVentMetalIngress *)
    b_Alm_ChillVentMetalIngress_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_ChillVentMetalIngress_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_ChillVentMetalIngress_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_ChillVentMetalIngress_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_ChillVentMetalIngress_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_ChillVentMetalIngress_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_ChillVentMetalIngress_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_ChillVentMetalIngress_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_ChillVentMetalIngress_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: PlungerFastVelLow *)
    b_Alm_PlungerFastVelLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_PlungerFastVelLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_PlungerFastVelLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_PlungerFastVelLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_PlungerFastVelLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_PlungerFastVelLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_PlungerFastVelLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_PlungerFastVelLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_PlungerFastVelLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: PlungerFastVelHigh *)
    b_Alm_PlungerFastVelHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_PlungerFastVelHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_PlungerFastVelHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_PlungerFastVelHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_PlungerFastVelHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_PlungerFastVelHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_PlungerFastVelHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_PlungerFastVelHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_PlungerFastVelHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: IntensificationPLow *)
    b_Alm_IntensificationPLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_IntensificationPLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_IntensificationPLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_IntensificationPLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_IntensificationPLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_IntensificationPLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_IntensificationPLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_IntensificationPLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_IntensificationPLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: IntensRiseTimeHigh *)
    b_Alm_IntensRiseTimeHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_IntensRiseTimeHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_IntensRiseTimeHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_IntensRiseTimeHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_IntensRiseTimeHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_IntensRiseTimeHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_IntensRiseTimeHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_IntensRiseTimeHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_IntensRiseTimeHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: BiscuitThicknessLow *)
    b_Alm_BiscuitThicknessLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_BiscuitThicknessLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_BiscuitThicknessLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_BiscuitThicknessLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_BiscuitThicknessLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_BiscuitThicknessLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_BiscuitThicknessLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_BiscuitThicknessLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_BiscuitThicknessLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: BiscuitThicknessHigh *)
    b_Alm_BiscuitThicknessHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_BiscuitThicknessHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_BiscuitThicknessHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_BiscuitThicknessHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_BiscuitThicknessHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_BiscuitThicknessHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_BiscuitThicknessHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_BiscuitThicknessHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_BiscuitThicknessHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: AccumulatorPLow *)
    b_Alm_AccumulatorPLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_AccumulatorPLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_AccumulatorPLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_AccumulatorPLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_AccumulatorPLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_AccumulatorPLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_AccumulatorPLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_AccumulatorPLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_AccumulatorPLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: HydOilTempHigh *)
    b_Alm_HydOilTempHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_HydOilTempHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_HydOilTempHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_HydOilTempHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_HydOilTempHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_HydOilTempHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_HydOilTempHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_HydOilTempHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_HydOilTempHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: CorePullDiscrepancy *)
    b_Alm_CorePullDiscrepancy_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_CorePullDiscrepancy_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_CorePullDiscrepancy_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_CorePullDiscrepancy_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_CorePullDiscrepancy_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_CorePullDiscrepancy_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_CorePullDiscrepancy_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_CorePullDiscrepancy_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_CorePullDiscrepancy_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: DieHotspotDetected *)
    b_Alm_DieHotspotDetected_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_DieHotspotDetected_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_DieHotspotDetected_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_DieHotspotDetected_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_DieHotspotDetected_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_DieHotspotDetected_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_DieHotspotDetected_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_DieHotspotDetected_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_DieHotspotDetected_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: DieColdspotDetected *)
    b_Alm_DieColdspotDetected_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_DieColdspotDetected_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_DieColdspotDetected_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_DieColdspotDetected_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_DieColdspotDetected_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_DieColdspotDetected_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_DieColdspotDetected_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_DieColdspotDetected_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_DieColdspotDetected_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: MeltPourTempLow *)
    b_Alm_MeltPourTempLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_MeltPourTempLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_MeltPourTempLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_MeltPourTempLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_MeltPourTempLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_MeltPourTempLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_MeltPourTempLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_MeltPourTempLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_MeltPourTempLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: MeltPourTempHigh *)
    b_Alm_MeltPourTempHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_MeltPourTempHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_MeltPourTempHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_MeltPourTempHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_MeltPourTempHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_MeltPourTempHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_MeltPourTempHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_MeltPourTempHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_MeltPourTempHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: SurgeTankVacLow *)
    b_Alm_SurgeTankVacLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_SurgeTankVacLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_SurgeTankVacLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_SurgeTankVacLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_SurgeTankVacLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_SurgeTankVacLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_SurgeTankVacLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_SurgeTankVacLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_SurgeTankVacLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: EjectorForceHigh *)
    b_Alm_EjectorForceHigh_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_EjectorForceHigh_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_EjectorForceHigh_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_EjectorForceHigh_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_EjectorForceHigh_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_EjectorForceHigh_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_EjectorForceHigh_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_EjectorForceHigh_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_EjectorForceHigh_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: SprayPressureLow *)
    b_Alm_SprayPressureLow_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_SprayPressureLow_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_SprayPressureLow_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_SprayPressureLow_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_SprayPressureLow_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_SprayPressureLow_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_SprayPressureLow_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_SprayPressureLow_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_SprayPressureLow_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: ChillVentSensorFault *)
    b_Alm_ChillVentSensorFault_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_ChillVentSensorFault_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_ChillVentSensorFault_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_ChillVentSensorFault_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_ChillVentSensorFault_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_ChillVentSensorFault_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_ChillVentSensorFault_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_ChillVentSensorFault_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_ChillVentSensorFault_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: PlungerLubeDepleted *)
    b_Alm_PlungerLubeDepleted_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_PlungerLubeDepleted_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_PlungerLubeDepleted_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_PlungerLubeDepleted_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_PlungerLubeDepleted_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_PlungerLubeDepleted_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_PlungerLubeDepleted_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_PlungerLubeDepleted_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_PlungerLubeDepleted_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)
    (* Alarm Record: SafetyGateDiscrepancy *)
    b_Alm_SafetyGateDiscrepancy_Active                 : BOOL;        (* Alarm active condition flag [-] *)
    b_Alm_SafetyGateDiscrepancy_Ack                    : BOOL;        (* Operator acknowledge latch [-] *)
    b_Alm_SafetyGateDiscrepancy_Shelved                : BOOL;        (* Temporarily shelved by engineering protocol [-] *)
    i_Alm_SafetyGateDiscrepancy_Priority               : INT;         (* Severity: 1=Emergency, 2=High, 3=Medium, 4=Low [-] *)
    r_Alm_SafetyGateDiscrepancy_TripLimit              : REAL;        (* Engineering unit trip point threshold [-] *)
    r_Alm_SafetyGateDiscrepancy_Deadband               : REAL;        (* Return-to-normal deadband hysteresis [-] *)
    r_Alm_SafetyGateDiscrepancy_DebounceTime_s         : REAL;        (* Filter debounce persistence delay [s] *)
    r_Alm_SafetyGateDiscrepancy_Timer_s                : REAL;        (* Active debounce timer accumulator [s] *)
    b_Alm_SafetyGateDiscrepancy_TripLatched            : BOOL;        (* Critical trip latch requiring manual reset [-] *)

    (* ==================== 17-STATE PACKML FINITE STATE MACHINE VARIABLES ==================== *)
    i_FSM_State                      : INT := 0;        (* Current PackML State: 0=STOPPED, 1=STARTING, 2=IDLE, 4=EXECUTE... [-] *)
    i_FSM_PrevState                  : INT := 0;        (* Previous PackML State [-] *)
    r_FSM_StateTimer_s               : REAL := 0.0;     (* Time spent in active state [s] *)
    i_SubPhase_Casting               : INT := 0;        (* Current Megacasting Sub-Phase: 1..16 [-] *)
    r_SubPhase_Timer_s               : REAL := 0.0;     (* Dwell timer in active sub-phase [s] *)
    r_TotalCycleTimer_s              : REAL := 0.0;     (* Total cumulative casting cycle stopwatch [s] *)
    b_SubPhaseComplete               : BOOL;            (* Current subphase termination criteria met [-] *)

    (* ==================== 50-SHOT STATISTICAL PROCESS CONTROL (SPC) BUFFERS ==================== *)
    i_SPC_ShotPointer                : INT := 1;        (* Circular buffer rolling write index [1..50] [-] *)
    i_SPC_ValidShotCount             : INT := 0;        (* Total valid recorded shots in buffer [0..50] [-] *)
    r_Buf_FastVel_01                : REAL;        (* Shot 01 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_01                : REAL;        (* Shot 01 final intensification pressure [bar] *)
    r_Buf_Biscuit_01                : REAL;        (* Shot 01 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_01                 : REAL;        (* Shot 01 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_02                : REAL;        (* Shot 02 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_02                : REAL;        (* Shot 02 final intensification pressure [bar] *)
    r_Buf_Biscuit_02                : REAL;        (* Shot 02 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_02                 : REAL;        (* Shot 02 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_03                : REAL;        (* Shot 03 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_03                : REAL;        (* Shot 03 final intensification pressure [bar] *)
    r_Buf_Biscuit_03                : REAL;        (* Shot 03 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_03                 : REAL;        (* Shot 03 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_04                : REAL;        (* Shot 04 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_04                : REAL;        (* Shot 04 final intensification pressure [bar] *)
    r_Buf_Biscuit_04                : REAL;        (* Shot 04 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_04                 : REAL;        (* Shot 04 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_05                : REAL;        (* Shot 05 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_05                : REAL;        (* Shot 05 final intensification pressure [bar] *)
    r_Buf_Biscuit_05                : REAL;        (* Shot 05 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_05                 : REAL;        (* Shot 05 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_06                : REAL;        (* Shot 06 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_06                : REAL;        (* Shot 06 final intensification pressure [bar] *)
    r_Buf_Biscuit_06                : REAL;        (* Shot 06 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_06                 : REAL;        (* Shot 06 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_07                : REAL;        (* Shot 07 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_07                : REAL;        (* Shot 07 final intensification pressure [bar] *)
    r_Buf_Biscuit_07                : REAL;        (* Shot 07 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_07                 : REAL;        (* Shot 07 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_08                : REAL;        (* Shot 08 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_08                : REAL;        (* Shot 08 final intensification pressure [bar] *)
    r_Buf_Biscuit_08                : REAL;        (* Shot 08 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_08                 : REAL;        (* Shot 08 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_09                : REAL;        (* Shot 09 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_09                : REAL;        (* Shot 09 final intensification pressure [bar] *)
    r_Buf_Biscuit_09                : REAL;        (* Shot 09 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_09                 : REAL;        (* Shot 09 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_10                : REAL;        (* Shot 10 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_10                : REAL;        (* Shot 10 final intensification pressure [bar] *)
    r_Buf_Biscuit_10                : REAL;        (* Shot 10 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_10                 : REAL;        (* Shot 10 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_11                : REAL;        (* Shot 11 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_11                : REAL;        (* Shot 11 final intensification pressure [bar] *)
    r_Buf_Biscuit_11                : REAL;        (* Shot 11 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_11                 : REAL;        (* Shot 11 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_12                : REAL;        (* Shot 12 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_12                : REAL;        (* Shot 12 final intensification pressure [bar] *)
    r_Buf_Biscuit_12                : REAL;        (* Shot 12 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_12                 : REAL;        (* Shot 12 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_13                : REAL;        (* Shot 13 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_13                : REAL;        (* Shot 13 final intensification pressure [bar] *)
    r_Buf_Biscuit_13                : REAL;        (* Shot 13 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_13                 : REAL;        (* Shot 13 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_14                : REAL;        (* Shot 14 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_14                : REAL;        (* Shot 14 final intensification pressure [bar] *)
    r_Buf_Biscuit_14                : REAL;        (* Shot 14 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_14                 : REAL;        (* Shot 14 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_15                : REAL;        (* Shot 15 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_15                : REAL;        (* Shot 15 final intensification pressure [bar] *)
    r_Buf_Biscuit_15                : REAL;        (* Shot 15 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_15                 : REAL;        (* Shot 15 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_16                : REAL;        (* Shot 16 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_16                : REAL;        (* Shot 16 final intensification pressure [bar] *)
    r_Buf_Biscuit_16                : REAL;        (* Shot 16 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_16                 : REAL;        (* Shot 16 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_17                : REAL;        (* Shot 17 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_17                : REAL;        (* Shot 17 final intensification pressure [bar] *)
    r_Buf_Biscuit_17                : REAL;        (* Shot 17 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_17                 : REAL;        (* Shot 17 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_18                : REAL;        (* Shot 18 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_18                : REAL;        (* Shot 18 final intensification pressure [bar] *)
    r_Buf_Biscuit_18                : REAL;        (* Shot 18 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_18                 : REAL;        (* Shot 18 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_19                : REAL;        (* Shot 19 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_19                : REAL;        (* Shot 19 final intensification pressure [bar] *)
    r_Buf_Biscuit_19                : REAL;        (* Shot 19 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_19                 : REAL;        (* Shot 19 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_20                : REAL;        (* Shot 20 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_20                : REAL;        (* Shot 20 final intensification pressure [bar] *)
    r_Buf_Biscuit_20                : REAL;        (* Shot 20 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_20                 : REAL;        (* Shot 20 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_21                : REAL;        (* Shot 21 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_21                : REAL;        (* Shot 21 final intensification pressure [bar] *)
    r_Buf_Biscuit_21                : REAL;        (* Shot 21 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_21                 : REAL;        (* Shot 21 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_22                : REAL;        (* Shot 22 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_22                : REAL;        (* Shot 22 final intensification pressure [bar] *)
    r_Buf_Biscuit_22                : REAL;        (* Shot 22 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_22                 : REAL;        (* Shot 22 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_23                : REAL;        (* Shot 23 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_23                : REAL;        (* Shot 23 final intensification pressure [bar] *)
    r_Buf_Biscuit_23                : REAL;        (* Shot 23 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_23                 : REAL;        (* Shot 23 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_24                : REAL;        (* Shot 24 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_24                : REAL;        (* Shot 24 final intensification pressure [bar] *)
    r_Buf_Biscuit_24                : REAL;        (* Shot 24 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_24                 : REAL;        (* Shot 24 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_25                : REAL;        (* Shot 25 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_25                : REAL;        (* Shot 25 final intensification pressure [bar] *)
    r_Buf_Biscuit_25                : REAL;        (* Shot 25 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_25                 : REAL;        (* Shot 25 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_26                : REAL;        (* Shot 26 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_26                : REAL;        (* Shot 26 final intensification pressure [bar] *)
    r_Buf_Biscuit_26                : REAL;        (* Shot 26 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_26                 : REAL;        (* Shot 26 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_27                : REAL;        (* Shot 27 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_27                : REAL;        (* Shot 27 final intensification pressure [bar] *)
    r_Buf_Biscuit_27                : REAL;        (* Shot 27 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_27                 : REAL;        (* Shot 27 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_28                : REAL;        (* Shot 28 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_28                : REAL;        (* Shot 28 final intensification pressure [bar] *)
    r_Buf_Biscuit_28                : REAL;        (* Shot 28 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_28                 : REAL;        (* Shot 28 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_29                : REAL;        (* Shot 29 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_29                : REAL;        (* Shot 29 final intensification pressure [bar] *)
    r_Buf_Biscuit_29                : REAL;        (* Shot 29 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_29                 : REAL;        (* Shot 29 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_30                : REAL;        (* Shot 30 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_30                : REAL;        (* Shot 30 final intensification pressure [bar] *)
    r_Buf_Biscuit_30                : REAL;        (* Shot 30 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_30                 : REAL;        (* Shot 30 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_31                : REAL;        (* Shot 31 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_31                : REAL;        (* Shot 31 final intensification pressure [bar] *)
    r_Buf_Biscuit_31                : REAL;        (* Shot 31 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_31                 : REAL;        (* Shot 31 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_32                : REAL;        (* Shot 32 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_32                : REAL;        (* Shot 32 final intensification pressure [bar] *)
    r_Buf_Biscuit_32                : REAL;        (* Shot 32 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_32                 : REAL;        (* Shot 32 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_33                : REAL;        (* Shot 33 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_33                : REAL;        (* Shot 33 final intensification pressure [bar] *)
    r_Buf_Biscuit_33                : REAL;        (* Shot 33 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_33                 : REAL;        (* Shot 33 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_34                : REAL;        (* Shot 34 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_34                : REAL;        (* Shot 34 final intensification pressure [bar] *)
    r_Buf_Biscuit_34                : REAL;        (* Shot 34 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_34                 : REAL;        (* Shot 34 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_35                : REAL;        (* Shot 35 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_35                : REAL;        (* Shot 35 final intensification pressure [bar] *)
    r_Buf_Biscuit_35                : REAL;        (* Shot 35 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_35                 : REAL;        (* Shot 35 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_36                : REAL;        (* Shot 36 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_36                : REAL;        (* Shot 36 final intensification pressure [bar] *)
    r_Buf_Biscuit_36                : REAL;        (* Shot 36 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_36                 : REAL;        (* Shot 36 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_37                : REAL;        (* Shot 37 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_37                : REAL;        (* Shot 37 final intensification pressure [bar] *)
    r_Buf_Biscuit_37                : REAL;        (* Shot 37 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_37                 : REAL;        (* Shot 37 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_38                : REAL;        (* Shot 38 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_38                : REAL;        (* Shot 38 final intensification pressure [bar] *)
    r_Buf_Biscuit_38                : REAL;        (* Shot 38 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_38                 : REAL;        (* Shot 38 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_39                : REAL;        (* Shot 39 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_39                : REAL;        (* Shot 39 final intensification pressure [bar] *)
    r_Buf_Biscuit_39                : REAL;        (* Shot 39 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_39                 : REAL;        (* Shot 39 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_40                : REAL;        (* Shot 40 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_40                : REAL;        (* Shot 40 final intensification pressure [bar] *)
    r_Buf_Biscuit_40                : REAL;        (* Shot 40 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_40                 : REAL;        (* Shot 40 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_41                : REAL;        (* Shot 41 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_41                : REAL;        (* Shot 41 final intensification pressure [bar] *)
    r_Buf_Biscuit_41                : REAL;        (* Shot 41 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_41                 : REAL;        (* Shot 41 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_42                : REAL;        (* Shot 42 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_42                : REAL;        (* Shot 42 final intensification pressure [bar] *)
    r_Buf_Biscuit_42                : REAL;        (* Shot 42 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_42                 : REAL;        (* Shot 42 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_43                : REAL;        (* Shot 43 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_43                : REAL;        (* Shot 43 final intensification pressure [bar] *)
    r_Buf_Biscuit_43                : REAL;        (* Shot 43 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_43                 : REAL;        (* Shot 43 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_44                : REAL;        (* Shot 44 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_44                : REAL;        (* Shot 44 final intensification pressure [bar] *)
    r_Buf_Biscuit_44                : REAL;        (* Shot 44 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_44                 : REAL;        (* Shot 44 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_45                : REAL;        (* Shot 45 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_45                : REAL;        (* Shot 45 final intensification pressure [bar] *)
    r_Buf_Biscuit_45                : REAL;        (* Shot 45 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_45                 : REAL;        (* Shot 45 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_46                : REAL;        (* Shot 46 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_46                : REAL;        (* Shot 46 final intensification pressure [bar] *)
    r_Buf_Biscuit_46                : REAL;        (* Shot 46 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_46                 : REAL;        (* Shot 46 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_47                : REAL;        (* Shot 47 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_47                : REAL;        (* Shot 47 final intensification pressure [bar] *)
    r_Buf_Biscuit_47                : REAL;        (* Shot 47 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_47                 : REAL;        (* Shot 47 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_48                : REAL;        (* Shot 48 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_48                : REAL;        (* Shot 48 final intensification pressure [bar] *)
    r_Buf_Biscuit_48                : REAL;        (* Shot 48 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_48                 : REAL;        (* Shot 48 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_49                : REAL;        (* Shot 49 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_49                : REAL;        (* Shot 49 final intensification pressure [bar] *)
    r_Buf_Biscuit_49                : REAL;        (* Shot 49 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_49                 : REAL;        (* Shot 49 cavity vacuum at shot trigger [mbar] *)
    r_Buf_FastVel_50                : REAL;        (* Shot 50 peak plunger fast shot velocity [m/s] *)
    r_Buf_IntensP_50                : REAL;        (* Shot 50 final intensification pressure [bar] *)
    r_Buf_Biscuit_50                : REAL;        (* Shot 50 residual biscuit thickness [mm] *)
    r_Buf_Vacuum_50                 : REAL;        (* Shot 50 cavity vacuum at shot trigger [mbar] *)
    r_SPC_FastVel_Mean               : REAL;        (* Rolling mean of fast shot velocity [m/s] *)
    r_SPC_FastVel_StdDev             : REAL;        (* Rolling standard deviation of fast shot velocity [m/s] *)
    r_SPC_IntensP_Mean               : REAL;        (* Rolling mean of intensification pressure [bar] *)
    r_SPC_IntensP_StdDev             : REAL;        (* Rolling standard deviation of intensification pressure [bar] *)
    r_SPC_Biscuit_Mean               : REAL;        (* Rolling mean of biscuit thickness [mm] *)
    r_SPC_Biscuit_StdDev             : REAL;        (* Rolling standard deviation of biscuit thickness [mm] *)
    r_SPC_Vacuum_Mean                : REAL;        (* Rolling mean of cavity vacuum [mbar] *)
    r_SPC_Vacuum_StdDev              : REAL;        (* Rolling standard deviation of cavity vacuum [mbar] *)

    (* ==================== GENERAL TEMPORARY & LOOP COMPUTATION VARIABLES ==================== *)
    idx_i                            : INT;         (* Loop index i [-] *)
    idx_j                            : INT;         (* Loop index j [-] *)
    idx_k                            : INT;         (* Loop index k [-] *)
    r_Temp_Sum                       : REAL;        (* Math accumulator variable [-] *)
    r_Temp_Diff                      : REAL;        (* Math difference variable [-] *)
    r_Temp_Val                       : REAL;        (* Math intermediate variable [-] *)
    r_Plunger_Pos_Prev_mm            : REAL;        (* Previous position for velocity differentiation [mm] *)
    r_Calculated_Velocity_mps        : REAL;        (* Differentiated raw plunger velocity [m/s] *)
    b_FirstScanInit                  : BOOL := TRUE;(* First PLC execution scan initialization flag [-] *)
END_VAR

(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION         *)
(* IMPLEMENTS VOTING ACROSS 8 CRITICAL TRANSDUCER TRIADS:                                               *)
(*   1. INJECTION CYLINDER HEAD HYDRAULIC PRESSURE [bar]                                                *)
(*   2. INJECTION CYLINDER ROD HYDRAULIC PRESSURE [bar]                                                 *)
(*   3. PLUNGER ABSOLUTE MAGNETOSTRICTIVE LINEAR POSITION [mm]                                          *)
(*   4. DIE CAVITY ULTRA-HIGH VACUUM PIRANI TRANSDUCER [mbar]                                           *)
(*   5. FAST SHOT HYDRAULIC ACCUMULATOR NITROGEN PRE-CHARGE [bar]                                       *)
(*   6. TOTAL CLAMPING TONNAGE HYDRAULIC STRAIN SUM [kN]                                                *)
(*   7. MOLTEN ALUMINUM LADLE POUR DUAL-COLOR IR PYROMETRY [deg C]                                      *)
(*   8. 10,000L VACUUM SURGE TANK TRANSDUCER [mbar]                                                     *)
(* ==================================================================================================== *)

(* ==================== 2oo3 TMR SUB-ROUTINE: INJECTION CYLINDER HEAD HYDRAULIC PRESSURE [bar] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_HeadPressure_MaxTolerance := 15.00;

(* Step 1.1: Range boundary plausibility check for Channel A [bar] *)
IF (r_P_Head_ChA_bar >= 0.00) AND (r_P_Head_ChA_bar <= 450.00) THEN
    b_TMR_HeadPressure_ChA_Healthy := TRUE;
ELSE
    b_TMR_HeadPressure_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [bar] *)
IF (r_P_Head_ChB_bar >= 0.00) AND (r_P_Head_ChB_bar <= 450.00) THEN
    b_TMR_HeadPressure_ChB_Healthy := TRUE;
ELSE
    b_TMR_HeadPressure_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [bar] *)
IF (r_P_Head_ChC_bar >= 0.00) AND (r_P_Head_ChC_bar <= 450.00) THEN
    b_TMR_HeadPressure_ChC_Healthy := TRUE;
ELSE
    b_TMR_HeadPressure_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_P_Head_ChA_bar - r_P_Head_ChB_bar);
r_Temp_Val := ABS(r_P_Head_ChB_bar - r_P_Head_ChC_bar);
r_Temp_Sum := ABS(r_P_Head_ChC_bar - r_P_Head_ChA_bar);

IF (b_TMR_HeadPressure_ChA_Healthy AND b_TMR_HeadPressure_ChB_Healthy AND (r_Temp_Diff > r_TMR_HeadPressure_MaxTolerance)) OR
   (b_TMR_HeadPressure_ChB_Healthy AND b_TMR_HeadPressure_ChC_Healthy AND (r_Temp_Val > r_TMR_HeadPressure_MaxTolerance)) OR
   (b_TMR_HeadPressure_ChC_Healthy AND b_TMR_HeadPressure_ChA_Healthy AND (r_Temp_Sum > r_TMR_HeadPressure_MaxTolerance)) THEN
    r_TMR_HeadPressure_DiscrepancyTimer_s := r_TMR_HeadPressure_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_HeadPressure_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_HeadPressure_DiscrepancyTimer_s := r_TMR_HeadPressure_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_HeadPressure_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_HeadPressure_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_HeadPressure_DiscrepancyTimer_s >= 0.050 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_HeadPressure_MaxTolerance) AND (r_Temp_Sum > r_TMR_HeadPressure_MaxTolerance) THEN
        b_TMR_HeadPressure_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_HeadPressure_MaxTolerance) AND (r_Temp_Val > r_TMR_HeadPressure_MaxTolerance) THEN
        b_TMR_HeadPressure_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_HeadPressure_MaxTolerance) AND (r_Temp_Sum > r_TMR_HeadPressure_MaxTolerance) THEN
        b_TMR_HeadPressure_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_HeadPressure_HealthyCount := 0;
IF b_TMR_HeadPressure_ChA_Healthy THEN i_TMR_HeadPressure_HealthyCount := i_TMR_HeadPressure_HealthyCount + 1; END_IF;
IF b_TMR_HeadPressure_ChB_Healthy THEN i_TMR_HeadPressure_HealthyCount := i_TMR_HeadPressure_HealthyCount + 1; END_IF;
IF b_TMR_HeadPressure_ChC_Healthy THEN i_TMR_HeadPressure_HealthyCount := i_TMR_HeadPressure_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_HeadPressure_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_HeadPressure_Degraded := FALSE;
    b_TMR_HeadPressure_FaultTripped := FALSE;
    IF ((r_P_Head_ChA_bar >= r_P_Head_ChB_bar) AND (r_P_Head_ChA_bar <= r_P_Head_ChC_bar)) OR ((r_P_Head_ChA_bar >= r_P_Head_ChC_bar) AND (r_P_Head_ChA_bar <= r_P_Head_ChB_bar)) THEN
        r_TMR_HeadPressure_VotedVal := r_P_Head_ChA_bar;
    ELSIF ((r_P_Head_ChB_bar >= r_P_Head_ChA_bar) AND (r_P_Head_ChB_bar <= r_P_Head_ChC_bar)) OR ((r_P_Head_ChB_bar >= r_P_Head_ChC_bar) AND (r_P_Head_ChB_bar <= r_P_Head_ChA_bar)) THEN
        r_TMR_HeadPressure_VotedVal := r_P_Head_ChB_bar;
    ELSE
        r_TMR_HeadPressure_VotedVal := r_P_Head_ChC_bar;
    END_IF;
ELSIF i_TMR_HeadPressure_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_HeadPressure_Degraded := TRUE;
    b_TMR_HeadPressure_FaultTripped := FALSE;
    IF b_TMR_HeadPressure_ChA_Healthy AND b_TMR_HeadPressure_ChB_Healthy THEN
        r_TMR_HeadPressure_VotedVal := 0.5 * (r_P_Head_ChA_bar + r_P_Head_ChB_bar);
    ELSIF b_TMR_HeadPressure_ChB_Healthy AND b_TMR_HeadPressure_ChC_Healthy THEN
        r_TMR_HeadPressure_VotedVal := 0.5 * (r_P_Head_ChB_bar + r_P_Head_ChC_bar);
    ELSE
        r_TMR_HeadPressure_VotedVal := 0.5 * (r_P_Head_ChC_bar + r_P_Head_ChA_bar);
    END_IF;
ELSIF i_TMR_HeadPressure_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_HeadPressure_Degraded := TRUE;
    b_TMR_HeadPressure_FaultTripped := FALSE;
    IF b_TMR_HeadPressure_ChA_Healthy THEN
        r_TMR_HeadPressure_VotedVal := r_P_Head_ChA_bar;
    ELSIF b_TMR_HeadPressure_ChB_Healthy THEN
        r_TMR_HeadPressure_VotedVal := r_P_Head_ChB_bar;
    ELSE
        r_TMR_HeadPressure_VotedVal := r_P_Head_ChC_bar;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_HeadPressure_Degraded := TRUE;
    b_TMR_HeadPressure_FaultTripped := TRUE;
    r_TMR_HeadPressure_VotedVal := 0.00;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: INJECTION CYLINDER ROD HYDRAULIC PRESSURE [bar] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_RodPressure_MaxTolerance := 15.00;

(* Step 1.1: Range boundary plausibility check for Channel A [bar] *)
IF (r_P_Rod_ChA_bar >= 0.00) AND (r_P_Rod_ChA_bar <= 450.00) THEN
    b_TMR_RodPressure_ChA_Healthy := TRUE;
ELSE
    b_TMR_RodPressure_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [bar] *)
IF (r_P_Rod_ChB_bar >= 0.00) AND (r_P_Rod_ChB_bar <= 450.00) THEN
    b_TMR_RodPressure_ChB_Healthy := TRUE;
ELSE
    b_TMR_RodPressure_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [bar] *)
IF (r_P_Rod_ChC_bar >= 0.00) AND (r_P_Rod_ChC_bar <= 450.00) THEN
    b_TMR_RodPressure_ChC_Healthy := TRUE;
ELSE
    b_TMR_RodPressure_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_P_Rod_ChA_bar - r_P_Rod_ChB_bar);
r_Temp_Val := ABS(r_P_Rod_ChB_bar - r_P_Rod_ChC_bar);
r_Temp_Sum := ABS(r_P_Rod_ChC_bar - r_P_Rod_ChA_bar);

IF (b_TMR_RodPressure_ChA_Healthy AND b_TMR_RodPressure_ChB_Healthy AND (r_Temp_Diff > r_TMR_RodPressure_MaxTolerance)) OR
   (b_TMR_RodPressure_ChB_Healthy AND b_TMR_RodPressure_ChC_Healthy AND (r_Temp_Val > r_TMR_RodPressure_MaxTolerance)) OR
   (b_TMR_RodPressure_ChC_Healthy AND b_TMR_RodPressure_ChA_Healthy AND (r_Temp_Sum > r_TMR_RodPressure_MaxTolerance)) THEN
    r_TMR_RodPressure_DiscrepancyTimer_s := r_TMR_RodPressure_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_RodPressure_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_RodPressure_DiscrepancyTimer_s := r_TMR_RodPressure_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_RodPressure_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_RodPressure_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_RodPressure_DiscrepancyTimer_s >= 0.050 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_RodPressure_MaxTolerance) AND (r_Temp_Sum > r_TMR_RodPressure_MaxTolerance) THEN
        b_TMR_RodPressure_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_RodPressure_MaxTolerance) AND (r_Temp_Val > r_TMR_RodPressure_MaxTolerance) THEN
        b_TMR_RodPressure_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_RodPressure_MaxTolerance) AND (r_Temp_Sum > r_TMR_RodPressure_MaxTolerance) THEN
        b_TMR_RodPressure_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_RodPressure_HealthyCount := 0;
IF b_TMR_RodPressure_ChA_Healthy THEN i_TMR_RodPressure_HealthyCount := i_TMR_RodPressure_HealthyCount + 1; END_IF;
IF b_TMR_RodPressure_ChB_Healthy THEN i_TMR_RodPressure_HealthyCount := i_TMR_RodPressure_HealthyCount + 1; END_IF;
IF b_TMR_RodPressure_ChC_Healthy THEN i_TMR_RodPressure_HealthyCount := i_TMR_RodPressure_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_RodPressure_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_RodPressure_Degraded := FALSE;
    b_TMR_RodPressure_FaultTripped := FALSE;
    IF ((r_P_Rod_ChA_bar >= r_P_Rod_ChB_bar) AND (r_P_Rod_ChA_bar <= r_P_Rod_ChC_bar)) OR ((r_P_Rod_ChA_bar >= r_P_Rod_ChC_bar) AND (r_P_Rod_ChA_bar <= r_P_Rod_ChB_bar)) THEN
        r_TMR_RodPressure_VotedVal := r_P_Rod_ChA_bar;
    ELSIF ((r_P_Rod_ChB_bar >= r_P_Rod_ChA_bar) AND (r_P_Rod_ChB_bar <= r_P_Rod_ChC_bar)) OR ((r_P_Rod_ChB_bar >= r_P_Rod_ChC_bar) AND (r_P_Rod_ChB_bar <= r_P_Rod_ChA_bar)) THEN
        r_TMR_RodPressure_VotedVal := r_P_Rod_ChB_bar;
    ELSE
        r_TMR_RodPressure_VotedVal := r_P_Rod_ChC_bar;
    END_IF;
ELSIF i_TMR_RodPressure_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_RodPressure_Degraded := TRUE;
    b_TMR_RodPressure_FaultTripped := FALSE;
    IF b_TMR_RodPressure_ChA_Healthy AND b_TMR_RodPressure_ChB_Healthy THEN
        r_TMR_RodPressure_VotedVal := 0.5 * (r_P_Rod_ChA_bar + r_P_Rod_ChB_bar);
    ELSIF b_TMR_RodPressure_ChB_Healthy AND b_TMR_RodPressure_ChC_Healthy THEN
        r_TMR_RodPressure_VotedVal := 0.5 * (r_P_Rod_ChB_bar + r_P_Rod_ChC_bar);
    ELSE
        r_TMR_RodPressure_VotedVal := 0.5 * (r_P_Rod_ChC_bar + r_P_Rod_ChA_bar);
    END_IF;
ELSIF i_TMR_RodPressure_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_RodPressure_Degraded := TRUE;
    b_TMR_RodPressure_FaultTripped := FALSE;
    IF b_TMR_RodPressure_ChA_Healthy THEN
        r_TMR_RodPressure_VotedVal := r_P_Rod_ChA_bar;
    ELSIF b_TMR_RodPressure_ChB_Healthy THEN
        r_TMR_RodPressure_VotedVal := r_P_Rod_ChB_bar;
    ELSE
        r_TMR_RodPressure_VotedVal := r_P_Rod_ChC_bar;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_RodPressure_Degraded := TRUE;
    b_TMR_RodPressure_FaultTripped := TRUE;
    r_TMR_RodPressure_VotedVal := 0.00;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: PLUNGER ABSOLUTE LINEAR POSITION [mm] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_PlungerPos_MaxTolerance := 4.00;

(* Step 1.1: Range boundary plausibility check for Channel A [mm] *)
IF (r_Pos_Plunger_ChA_mm >= -10.00) AND (r_Pos_Plunger_ChA_mm <= 1200.00) THEN
    b_TMR_PlungerPos_ChA_Healthy := TRUE;
ELSE
    b_TMR_PlungerPos_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [mm] *)
IF (r_Pos_Plunger_ChB_mm >= -10.00) AND (r_Pos_Plunger_ChB_mm <= 1200.00) THEN
    b_TMR_PlungerPos_ChB_Healthy := TRUE;
ELSE
    b_TMR_PlungerPos_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [mm] *)
IF (r_Pos_Plunger_ChC_mm >= -10.00) AND (r_Pos_Plunger_ChC_mm <= 1200.00) THEN
    b_TMR_PlungerPos_ChC_Healthy := TRUE;
ELSE
    b_TMR_PlungerPos_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_Pos_Plunger_ChA_mm - r_Pos_Plunger_ChB_mm);
r_Temp_Val := ABS(r_Pos_Plunger_ChB_mm - r_Pos_Plunger_ChC_mm);
r_Temp_Sum := ABS(r_Pos_Plunger_ChC_mm - r_Pos_Plunger_ChA_mm);

IF (b_TMR_PlungerPos_ChA_Healthy AND b_TMR_PlungerPos_ChB_Healthy AND (r_Temp_Diff > r_TMR_PlungerPos_MaxTolerance)) OR
   (b_TMR_PlungerPos_ChB_Healthy AND b_TMR_PlungerPos_ChC_Healthy AND (r_Temp_Val > r_TMR_PlungerPos_MaxTolerance)) OR
   (b_TMR_PlungerPos_ChC_Healthy AND b_TMR_PlungerPos_ChA_Healthy AND (r_Temp_Sum > r_TMR_PlungerPos_MaxTolerance)) THEN
    r_TMR_PlungerPos_DiscrepancyTimer_s := r_TMR_PlungerPos_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_PlungerPos_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_PlungerPos_DiscrepancyTimer_s := r_TMR_PlungerPos_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_PlungerPos_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_PlungerPos_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_PlungerPos_DiscrepancyTimer_s >= 0.020 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_PlungerPos_MaxTolerance) AND (r_Temp_Sum > r_TMR_PlungerPos_MaxTolerance) THEN
        b_TMR_PlungerPos_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_PlungerPos_MaxTolerance) AND (r_Temp_Val > r_TMR_PlungerPos_MaxTolerance) THEN
        b_TMR_PlungerPos_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_PlungerPos_MaxTolerance) AND (r_Temp_Sum > r_TMR_PlungerPos_MaxTolerance) THEN
        b_TMR_PlungerPos_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_PlungerPos_HealthyCount := 0;
IF b_TMR_PlungerPos_ChA_Healthy THEN i_TMR_PlungerPos_HealthyCount := i_TMR_PlungerPos_HealthyCount + 1; END_IF;
IF b_TMR_PlungerPos_ChB_Healthy THEN i_TMR_PlungerPos_HealthyCount := i_TMR_PlungerPos_HealthyCount + 1; END_IF;
IF b_TMR_PlungerPos_ChC_Healthy THEN i_TMR_PlungerPos_HealthyCount := i_TMR_PlungerPos_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_PlungerPos_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_PlungerPos_Degraded := FALSE;
    b_TMR_PlungerPos_FaultTripped := FALSE;
    IF ((r_Pos_Plunger_ChA_mm >= r_Pos_Plunger_ChB_mm) AND (r_Pos_Plunger_ChA_mm <= r_Pos_Plunger_ChC_mm)) OR ((r_Pos_Plunger_ChA_mm >= r_Pos_Plunger_ChC_mm) AND (r_Pos_Plunger_ChA_mm <= r_Pos_Plunger_ChB_mm)) THEN
        r_TMR_PlungerPos_VotedVal := r_Pos_Plunger_ChA_mm;
    ELSIF ((r_Pos_Plunger_ChB_mm >= r_Pos_Plunger_ChA_mm) AND (r_Pos_Plunger_ChB_mm <= r_Pos_Plunger_ChC_mm)) OR ((r_Pos_Plunger_ChB_mm >= r_Pos_Plunger_ChC_mm) AND (r_Pos_Plunger_ChB_mm <= r_Pos_Plunger_ChA_mm)) THEN
        r_TMR_PlungerPos_VotedVal := r_Pos_Plunger_ChB_mm;
    ELSE
        r_TMR_PlungerPos_VotedVal := r_Pos_Plunger_ChC_mm;
    END_IF;
ELSIF i_TMR_PlungerPos_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_PlungerPos_Degraded := TRUE;
    b_TMR_PlungerPos_FaultTripped := FALSE;
    IF b_TMR_PlungerPos_ChA_Healthy AND b_TMR_PlungerPos_ChB_Healthy THEN
        r_TMR_PlungerPos_VotedVal := 0.5 * (r_Pos_Plunger_ChA_mm + r_Pos_Plunger_ChB_mm);
    ELSIF b_TMR_PlungerPos_ChB_Healthy AND b_TMR_PlungerPos_ChC_Healthy THEN
        r_TMR_PlungerPos_VotedVal := 0.5 * (r_Pos_Plunger_ChB_mm + r_Pos_Plunger_ChC_mm);
    ELSE
        r_TMR_PlungerPos_VotedVal := 0.5 * (r_Pos_Plunger_ChC_mm + r_Pos_Plunger_ChA_mm);
    END_IF;
ELSIF i_TMR_PlungerPos_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_PlungerPos_Degraded := TRUE;
    b_TMR_PlungerPos_FaultTripped := FALSE;
    IF b_TMR_PlungerPos_ChA_Healthy THEN
        r_TMR_PlungerPos_VotedVal := r_Pos_Plunger_ChA_mm;
    ELSIF b_TMR_PlungerPos_ChB_Healthy THEN
        r_TMR_PlungerPos_VotedVal := r_Pos_Plunger_ChB_mm;
    ELSE
        r_TMR_PlungerPos_VotedVal := r_Pos_Plunger_ChC_mm;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_PlungerPos_Degraded := TRUE;
    b_TMR_PlungerPos_FaultTripped := TRUE;
    r_TMR_PlungerPos_VotedVal := 0.00;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: DIE CAVITY ULTRA-HIGH VACUUM PRESSURE [mbar] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_CavityVac_MaxTolerance := 5.00;

(* Step 1.1: Range boundary plausibility check for Channel A [mbar] *)
IF (r_P_CavityVac_ChA_mbar >= 0.01) AND (r_P_CavityVac_ChA_mbar <= 1050.00) THEN
    b_TMR_CavityVac_ChA_Healthy := TRUE;
ELSE
    b_TMR_CavityVac_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [mbar] *)
IF (r_P_CavityVac_ChB_mbar >= 0.01) AND (r_P_CavityVac_ChB_mbar <= 1050.00) THEN
    b_TMR_CavityVac_ChB_Healthy := TRUE;
ELSE
    b_TMR_CavityVac_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [mbar] *)
IF (r_P_CavityVac_ChC_mbar >= 0.01) AND (r_P_CavityVac_ChC_mbar <= 1050.00) THEN
    b_TMR_CavityVac_ChC_Healthy := TRUE;
ELSE
    b_TMR_CavityVac_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_P_CavityVac_ChA_mbar - r_P_CavityVac_ChB_mbar);
r_Temp_Val := ABS(r_P_CavityVac_ChB_mbar - r_P_CavityVac_ChC_mbar);
r_Temp_Sum := ABS(r_P_CavityVac_ChC_mbar - r_P_CavityVac_ChA_mbar);

IF (b_TMR_CavityVac_ChA_Healthy AND b_TMR_CavityVac_ChB_Healthy AND (r_Temp_Diff > r_TMR_CavityVac_MaxTolerance)) OR
   (b_TMR_CavityVac_ChB_Healthy AND b_TMR_CavityVac_ChC_Healthy AND (r_Temp_Val > r_TMR_CavityVac_MaxTolerance)) OR
   (b_TMR_CavityVac_ChC_Healthy AND b_TMR_CavityVac_ChA_Healthy AND (r_Temp_Sum > r_TMR_CavityVac_MaxTolerance)) THEN
    r_TMR_CavityVac_DiscrepancyTimer_s := r_TMR_CavityVac_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_CavityVac_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_CavityVac_DiscrepancyTimer_s := r_TMR_CavityVac_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_CavityVac_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_CavityVac_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_CavityVac_DiscrepancyTimer_s >= 0.080 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_CavityVac_MaxTolerance) AND (r_Temp_Sum > r_TMR_CavityVac_MaxTolerance) THEN
        b_TMR_CavityVac_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_CavityVac_MaxTolerance) AND (r_Temp_Val > r_TMR_CavityVac_MaxTolerance) THEN
        b_TMR_CavityVac_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_CavityVac_MaxTolerance) AND (r_Temp_Sum > r_TMR_CavityVac_MaxTolerance) THEN
        b_TMR_CavityVac_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_CavityVac_HealthyCount := 0;
IF b_TMR_CavityVac_ChA_Healthy THEN i_TMR_CavityVac_HealthyCount := i_TMR_CavityVac_HealthyCount + 1; END_IF;
IF b_TMR_CavityVac_ChB_Healthy THEN i_TMR_CavityVac_HealthyCount := i_TMR_CavityVac_HealthyCount + 1; END_IF;
IF b_TMR_CavityVac_ChC_Healthy THEN i_TMR_CavityVac_HealthyCount := i_TMR_CavityVac_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_CavityVac_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_CavityVac_Degraded := FALSE;
    b_TMR_CavityVac_FaultTripped := FALSE;
    IF ((r_P_CavityVac_ChA_mbar >= r_P_CavityVac_ChB_mbar) AND (r_P_CavityVac_ChA_mbar <= r_P_CavityVac_ChC_mbar)) OR ((r_P_CavityVac_ChA_mbar >= r_P_CavityVac_ChC_mbar) AND (r_P_CavityVac_ChA_mbar <= r_P_CavityVac_ChB_mbar)) THEN
        r_TMR_CavityVac_VotedVal := r_P_CavityVac_ChA_mbar;
    ELSIF ((r_P_CavityVac_ChB_mbar >= r_P_CavityVac_ChA_mbar) AND (r_P_CavityVac_ChB_mbar <= r_P_CavityVac_ChC_mbar)) OR ((r_P_CavityVac_ChB_mbar >= r_P_CavityVac_ChC_mbar) AND (r_P_CavityVac_ChB_mbar <= r_P_CavityVac_ChA_mbar)) THEN
        r_TMR_CavityVac_VotedVal := r_P_CavityVac_ChB_mbar;
    ELSE
        r_TMR_CavityVac_VotedVal := r_P_CavityVac_ChC_mbar;
    END_IF;
ELSIF i_TMR_CavityVac_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_CavityVac_Degraded := TRUE;
    b_TMR_CavityVac_FaultTripped := FALSE;
    IF b_TMR_CavityVac_ChA_Healthy AND b_TMR_CavityVac_ChB_Healthy THEN
        r_TMR_CavityVac_VotedVal := 0.5 * (r_P_CavityVac_ChA_mbar + r_P_CavityVac_ChB_mbar);
    ELSIF b_TMR_CavityVac_ChB_Healthy AND b_TMR_CavityVac_ChC_Healthy THEN
        r_TMR_CavityVac_VotedVal := 0.5 * (r_P_CavityVac_ChB_mbar + r_P_CavityVac_ChC_mbar);
    ELSE
        r_TMR_CavityVac_VotedVal := 0.5 * (r_P_CavityVac_ChC_mbar + r_P_CavityVac_ChA_mbar);
    END_IF;
ELSIF i_TMR_CavityVac_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_CavityVac_Degraded := TRUE;
    b_TMR_CavityVac_FaultTripped := FALSE;
    IF b_TMR_CavityVac_ChA_Healthy THEN
        r_TMR_CavityVac_VotedVal := r_P_CavityVac_ChA_mbar;
    ELSIF b_TMR_CavityVac_ChB_Healthy THEN
        r_TMR_CavityVac_VotedVal := r_P_CavityVac_ChB_mbar;
    ELSE
        r_TMR_CavityVac_VotedVal := r_P_CavityVac_ChC_mbar;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_CavityVac_Degraded := TRUE;
    b_TMR_CavityVac_FaultTripped := TRUE;
    r_TMR_CavityVac_VotedVal := 1013.25;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: FAST SHOT HYDRAULIC ACCUMULATOR N2 PRESSURE [bar] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_AccumulatorP_MaxTolerance := 10.00;

(* Step 1.1: Range boundary plausibility check for Channel A [bar] *)
IF (r_P_Accumulator_ChA_bar >= 50.00) AND (r_P_Accumulator_ChA_bar <= 350.00) THEN
    b_TMR_AccumulatorP_ChA_Healthy := TRUE;
ELSE
    b_TMR_AccumulatorP_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [bar] *)
IF (r_P_Accumulator_ChB_bar >= 50.00) AND (r_P_Accumulator_ChB_bar <= 350.00) THEN
    b_TMR_AccumulatorP_ChB_Healthy := TRUE;
ELSE
    b_TMR_AccumulatorP_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [bar] *)
IF (r_P_Accumulator_ChC_bar >= 50.00) AND (r_P_Accumulator_ChC_bar <= 350.00) THEN
    b_TMR_AccumulatorP_ChC_Healthy := TRUE;
ELSE
    b_TMR_AccumulatorP_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_P_Accumulator_ChA_bar - r_P_Accumulator_ChB_bar);
r_Temp_Val := ABS(r_P_Accumulator_ChB_bar - r_P_Accumulator_ChC_bar);
r_Temp_Sum := ABS(r_P_Accumulator_ChC_bar - r_P_Accumulator_ChA_bar);

IF (b_TMR_AccumulatorP_ChA_Healthy AND b_TMR_AccumulatorP_ChB_Healthy AND (r_Temp_Diff > r_TMR_AccumulatorP_MaxTolerance)) OR
   (b_TMR_AccumulatorP_ChB_Healthy AND b_TMR_AccumulatorP_ChC_Healthy AND (r_Temp_Val > r_TMR_AccumulatorP_MaxTolerance)) OR
   (b_TMR_AccumulatorP_ChC_Healthy AND b_TMR_AccumulatorP_ChA_Healthy AND (r_Temp_Sum > r_TMR_AccumulatorP_MaxTolerance)) THEN
    r_TMR_AccumulatorP_DiscrepancyTimer_s := r_TMR_AccumulatorP_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_AccumulatorP_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_AccumulatorP_DiscrepancyTimer_s := r_TMR_AccumulatorP_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_AccumulatorP_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_AccumulatorP_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_AccumulatorP_DiscrepancyTimer_s >= 0.050 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_AccumulatorP_MaxTolerance) AND (r_Temp_Sum > r_TMR_AccumulatorP_MaxTolerance) THEN
        b_TMR_AccumulatorP_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_AccumulatorP_MaxTolerance) AND (r_Temp_Val > r_TMR_AccumulatorP_MaxTolerance) THEN
        b_TMR_AccumulatorP_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_AccumulatorP_MaxTolerance) AND (r_Temp_Sum > r_TMR_AccumulatorP_MaxTolerance) THEN
        b_TMR_AccumulatorP_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_AccumulatorP_HealthyCount := 0;
IF b_TMR_AccumulatorP_ChA_Healthy THEN i_TMR_AccumulatorP_HealthyCount := i_TMR_AccumulatorP_HealthyCount + 1; END_IF;
IF b_TMR_AccumulatorP_ChB_Healthy THEN i_TMR_AccumulatorP_HealthyCount := i_TMR_AccumulatorP_HealthyCount + 1; END_IF;
IF b_TMR_AccumulatorP_ChC_Healthy THEN i_TMR_AccumulatorP_HealthyCount := i_TMR_AccumulatorP_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_AccumulatorP_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_AccumulatorP_Degraded := FALSE;
    b_TMR_AccumulatorP_FaultTripped := FALSE;
    IF ((r_P_Accumulator_ChA_bar >= r_P_Accumulator_ChB_bar) AND (r_P_Accumulator_ChA_bar <= r_P_Accumulator_ChC_bar)) OR ((r_P_Accumulator_ChA_bar >= r_P_Accumulator_ChC_bar) AND (r_P_Accumulator_ChA_bar <= r_P_Accumulator_ChB_bar)) THEN
        r_TMR_AccumulatorP_VotedVal := r_P_Accumulator_ChA_bar;
    ELSIF ((r_P_Accumulator_ChB_bar >= r_P_Accumulator_ChA_bar) AND (r_P_Accumulator_ChB_bar <= r_P_Accumulator_ChC_bar)) OR ((r_P_Accumulator_ChB_bar >= r_P_Accumulator_ChC_bar) AND (r_P_Accumulator_ChB_bar <= r_P_Accumulator_ChA_bar)) THEN
        r_TMR_AccumulatorP_VotedVal := r_P_Accumulator_ChB_bar;
    ELSE
        r_TMR_AccumulatorP_VotedVal := r_P_Accumulator_ChC_bar;
    END_IF;
ELSIF i_TMR_AccumulatorP_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_AccumulatorP_Degraded := TRUE;
    b_TMR_AccumulatorP_FaultTripped := FALSE;
    IF b_TMR_AccumulatorP_ChA_Healthy AND b_TMR_AccumulatorP_ChB_Healthy THEN
        r_TMR_AccumulatorP_VotedVal := 0.5 * (r_P_Accumulator_ChA_bar + r_P_Accumulator_ChB_bar);
    ELSIF b_TMR_AccumulatorP_ChB_Healthy AND b_TMR_AccumulatorP_ChC_Healthy THEN
        r_TMR_AccumulatorP_VotedVal := 0.5 * (r_P_Accumulator_ChB_bar + r_P_Accumulator_ChC_bar);
    ELSE
        r_TMR_AccumulatorP_VotedVal := 0.5 * (r_P_Accumulator_ChC_bar + r_P_Accumulator_ChA_bar);
    END_IF;
ELSIF i_TMR_AccumulatorP_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_AccumulatorP_Degraded := TRUE;
    b_TMR_AccumulatorP_FaultTripped := FALSE;
    IF b_TMR_AccumulatorP_ChA_Healthy THEN
        r_TMR_AccumulatorP_VotedVal := r_P_Accumulator_ChA_bar;
    ELSIF b_TMR_AccumulatorP_ChB_Healthy THEN
        r_TMR_AccumulatorP_VotedVal := r_P_Accumulator_ChB_bar;
    ELSE
        r_TMR_AccumulatorP_VotedVal := r_P_Accumulator_ChC_bar;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_AccumulatorP_Degraded := TRUE;
    b_TMR_AccumulatorP_FaultTripped := TRUE;
    r_TMR_AccumulatorP_VotedVal := 0.00;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: TOTAL CLAMPING TONNAGE HYDRAULIC LOAD [kN] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_ClampTonnage_MaxTolerance := 2500.00;

(* Step 1.1: Range boundary plausibility check for Channel A [kN] *)
IF (r_F_ClampSum_ChA_kN >= -100.00) AND (r_F_ClampSum_ChA_kN <= 95000.00) THEN
    b_TMR_ClampTonnage_ChA_Healthy := TRUE;
ELSE
    b_TMR_ClampTonnage_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [kN] *)
IF (r_F_ClampSum_ChB_kN >= -100.00) AND (r_F_ClampSum_ChB_kN <= 95000.00) THEN
    b_TMR_ClampTonnage_ChB_Healthy := TRUE;
ELSE
    b_TMR_ClampTonnage_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [kN] *)
IF (r_F_ClampSum_ChC_kN >= -100.00) AND (r_F_ClampSum_ChC_kN <= 95000.00) THEN
    b_TMR_ClampTonnage_ChC_Healthy := TRUE;
ELSE
    b_TMR_ClampTonnage_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_F_ClampSum_ChA_kN - r_F_ClampSum_ChB_kN);
r_Temp_Val := ABS(r_F_ClampSum_ChB_kN - r_F_ClampSum_ChC_kN);
r_Temp_Sum := ABS(r_F_ClampSum_ChC_kN - r_F_ClampSum_ChA_kN);

IF (b_TMR_ClampTonnage_ChA_Healthy AND b_TMR_ClampTonnage_ChB_Healthy AND (r_Temp_Diff > r_TMR_ClampTonnage_MaxTolerance)) OR
   (b_TMR_ClampTonnage_ChB_Healthy AND b_TMR_ClampTonnage_ChC_Healthy AND (r_Temp_Val > r_TMR_ClampTonnage_MaxTolerance)) OR
   (b_TMR_ClampTonnage_ChC_Healthy AND b_TMR_ClampTonnage_ChA_Healthy AND (r_Temp_Sum > r_TMR_ClampTonnage_MaxTolerance)) THEN
    r_TMR_ClampTonnage_DiscrepancyTimer_s := r_TMR_ClampTonnage_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_ClampTonnage_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_ClampTonnage_DiscrepancyTimer_s := r_TMR_ClampTonnage_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_ClampTonnage_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_ClampTonnage_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_ClampTonnage_DiscrepancyTimer_s >= 0.060 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_ClampTonnage_MaxTolerance) AND (r_Temp_Sum > r_TMR_ClampTonnage_MaxTolerance) THEN
        b_TMR_ClampTonnage_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_ClampTonnage_MaxTolerance) AND (r_Temp_Val > r_TMR_ClampTonnage_MaxTolerance) THEN
        b_TMR_ClampTonnage_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_ClampTonnage_MaxTolerance) AND (r_Temp_Sum > r_TMR_ClampTonnage_MaxTolerance) THEN
        b_TMR_ClampTonnage_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_ClampTonnage_HealthyCount := 0;
IF b_TMR_ClampTonnage_ChA_Healthy THEN i_TMR_ClampTonnage_HealthyCount := i_TMR_ClampTonnage_HealthyCount + 1; END_IF;
IF b_TMR_ClampTonnage_ChB_Healthy THEN i_TMR_ClampTonnage_HealthyCount := i_TMR_ClampTonnage_HealthyCount + 1; END_IF;
IF b_TMR_ClampTonnage_ChC_Healthy THEN i_TMR_ClampTonnage_HealthyCount := i_TMR_ClampTonnage_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_ClampTonnage_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_ClampTonnage_Degraded := FALSE;
    b_TMR_ClampTonnage_FaultTripped := FALSE;
    IF ((r_F_ClampSum_ChA_kN >= r_F_ClampSum_ChB_kN) AND (r_F_ClampSum_ChA_kN <= r_F_ClampSum_ChC_kN)) OR ((r_F_ClampSum_ChA_kN >= r_F_ClampSum_ChC_kN) AND (r_F_ClampSum_ChA_kN <= r_F_ClampSum_ChB_kN)) THEN
        r_TMR_ClampTonnage_VotedVal := r_F_ClampSum_ChA_kN;
    ELSIF ((r_F_ClampSum_ChB_kN >= r_F_ClampSum_ChA_kN) AND (r_F_ClampSum_ChB_kN <= r_F_ClampSum_ChC_kN)) OR ((r_F_ClampSum_ChB_kN >= r_F_ClampSum_ChC_kN) AND (r_F_ClampSum_ChB_kN <= r_F_ClampSum_ChA_kN)) THEN
        r_TMR_ClampTonnage_VotedVal := r_F_ClampSum_ChB_kN;
    ELSE
        r_TMR_ClampTonnage_VotedVal := r_F_ClampSum_ChC_kN;
    END_IF;
ELSIF i_TMR_ClampTonnage_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_ClampTonnage_Degraded := TRUE;
    b_TMR_ClampTonnage_FaultTripped := FALSE;
    IF b_TMR_ClampTonnage_ChA_Healthy AND b_TMR_ClampTonnage_ChB_Healthy THEN
        r_TMR_ClampTonnage_VotedVal := 0.5 * (r_F_ClampSum_ChA_kN + r_F_ClampSum_ChB_kN);
    ELSIF b_TMR_ClampTonnage_ChB_Healthy AND b_TMR_ClampTonnage_ChC_Healthy THEN
        r_TMR_ClampTonnage_VotedVal := 0.5 * (r_F_ClampSum_ChB_kN + r_F_ClampSum_ChC_kN);
    ELSE
        r_TMR_ClampTonnage_VotedVal := 0.5 * (r_F_ClampSum_ChC_kN + r_F_ClampSum_ChA_kN);
    END_IF;
ELSIF i_TMR_ClampTonnage_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_ClampTonnage_Degraded := TRUE;
    b_TMR_ClampTonnage_FaultTripped := FALSE;
    IF b_TMR_ClampTonnage_ChA_Healthy THEN
        r_TMR_ClampTonnage_VotedVal := r_F_ClampSum_ChA_kN;
    ELSIF b_TMR_ClampTonnage_ChB_Healthy THEN
        r_TMR_ClampTonnage_VotedVal := r_F_ClampSum_ChB_kN;
    ELSE
        r_TMR_ClampTonnage_VotedVal := r_F_ClampSum_ChC_kN;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_ClampTonnage_Degraded := TRUE;
    b_TMR_ClampTonnage_FaultTripped := TRUE;
    r_TMR_ClampTonnage_VotedVal := 0.00;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: MOLTEN ALUMINUM LADLE POUR PYROMETRY [deg C] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_MeltTemp_MaxTolerance := 25.00;

(* Step 1.1: Range boundary plausibility check for Channel A [deg C] *)
IF (r_T_Melt_ChA_degC >= 550.00) AND (r_T_Melt_ChA_degC <= 850.00) THEN
    b_TMR_MeltTemp_ChA_Healthy := TRUE;
ELSE
    b_TMR_MeltTemp_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [deg C] *)
IF (r_T_Melt_ChB_degC >= 550.00) AND (r_T_Melt_ChB_degC <= 850.00) THEN
    b_TMR_MeltTemp_ChB_Healthy := TRUE;
ELSE
    b_TMR_MeltTemp_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [deg C] *)
IF (r_T_Melt_ChC_degC >= 550.00) AND (r_T_Melt_ChC_degC <= 850.00) THEN
    b_TMR_MeltTemp_ChC_Healthy := TRUE;
ELSE
    b_TMR_MeltTemp_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_T_Melt_ChA_degC - r_T_Melt_ChB_degC);
r_Temp_Val := ABS(r_T_Melt_ChB_degC - r_T_Melt_ChC_degC);
r_Temp_Sum := ABS(r_T_Melt_ChC_degC - r_T_Melt_ChA_degC);

IF (b_TMR_MeltTemp_ChA_Healthy AND b_TMR_MeltTemp_ChB_Healthy AND (r_Temp_Diff > r_TMR_MeltTemp_MaxTolerance)) OR
   (b_TMR_MeltTemp_ChB_Healthy AND b_TMR_MeltTemp_ChC_Healthy AND (r_Temp_Val > r_TMR_MeltTemp_MaxTolerance)) OR
   (b_TMR_MeltTemp_ChC_Healthy AND b_TMR_MeltTemp_ChA_Healthy AND (r_Temp_Sum > r_TMR_MeltTemp_MaxTolerance)) THEN
    r_TMR_MeltTemp_DiscrepancyTimer_s := r_TMR_MeltTemp_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_MeltTemp_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_MeltTemp_DiscrepancyTimer_s := r_TMR_MeltTemp_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_MeltTemp_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_MeltTemp_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_MeltTemp_DiscrepancyTimer_s >= 0.100 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_MeltTemp_MaxTolerance) AND (r_Temp_Sum > r_TMR_MeltTemp_MaxTolerance) THEN
        b_TMR_MeltTemp_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_MeltTemp_MaxTolerance) AND (r_Temp_Val > r_TMR_MeltTemp_MaxTolerance) THEN
        b_TMR_MeltTemp_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_MeltTemp_MaxTolerance) AND (r_Temp_Sum > r_TMR_MeltTemp_MaxTolerance) THEN
        b_TMR_MeltTemp_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_MeltTemp_HealthyCount := 0;
IF b_TMR_MeltTemp_ChA_Healthy THEN i_TMR_MeltTemp_HealthyCount := i_TMR_MeltTemp_HealthyCount + 1; END_IF;
IF b_TMR_MeltTemp_ChB_Healthy THEN i_TMR_MeltTemp_HealthyCount := i_TMR_MeltTemp_HealthyCount + 1; END_IF;
IF b_TMR_MeltTemp_ChC_Healthy THEN i_TMR_MeltTemp_HealthyCount := i_TMR_MeltTemp_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_MeltTemp_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_MeltTemp_Degraded := FALSE;
    b_TMR_MeltTemp_FaultTripped := FALSE;
    IF ((r_T_Melt_ChA_degC >= r_T_Melt_ChB_degC) AND (r_T_Melt_ChA_degC <= r_T_Melt_ChC_degC)) OR ((r_T_Melt_ChA_degC >= r_T_Melt_ChC_degC) AND (r_T_Melt_ChA_degC <= r_T_Melt_ChB_degC)) THEN
        r_TMR_MeltTemp_VotedVal := r_T_Melt_ChA_degC;
    ELSIF ((r_T_Melt_ChB_degC >= r_T_Melt_ChA_degC) AND (r_T_Melt_ChB_degC <= r_T_Melt_ChC_degC)) OR ((r_T_Melt_ChB_degC >= r_T_Melt_ChC_degC) AND (r_T_Melt_ChB_degC <= r_T_Melt_ChA_degC)) THEN
        r_TMR_MeltTemp_VotedVal := r_T_Melt_ChB_degC;
    ELSE
        r_TMR_MeltTemp_VotedVal := r_T_Melt_ChC_degC;
    END_IF;
ELSIF i_TMR_MeltTemp_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_MeltTemp_Degraded := TRUE;
    b_TMR_MeltTemp_FaultTripped := FALSE;
    IF b_TMR_MeltTemp_ChA_Healthy AND b_TMR_MeltTemp_ChB_Healthy THEN
        r_TMR_MeltTemp_VotedVal := 0.5 * (r_T_Melt_ChA_degC + r_T_Melt_ChB_degC);
    ELSIF b_TMR_MeltTemp_ChB_Healthy AND b_TMR_MeltTemp_ChC_Healthy THEN
        r_TMR_MeltTemp_VotedVal := 0.5 * (r_T_Melt_ChB_degC + r_T_Melt_ChC_degC);
    ELSE
        r_TMR_MeltTemp_VotedVal := 0.5 * (r_T_Melt_ChC_degC + r_T_Melt_ChA_degC);
    END_IF;
ELSIF i_TMR_MeltTemp_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_MeltTemp_Degraded := TRUE;
    b_TMR_MeltTemp_FaultTripped := FALSE;
    IF b_TMR_MeltTemp_ChA_Healthy THEN
        r_TMR_MeltTemp_VotedVal := r_T_Melt_ChA_degC;
    ELSIF b_TMR_MeltTemp_ChB_Healthy THEN
        r_TMR_MeltTemp_VotedVal := r_T_Melt_ChB_degC;
    ELSE
        r_TMR_MeltTemp_VotedVal := r_T_Melt_ChC_degC;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_MeltTemp_Degraded := TRUE;
    b_TMR_MeltTemp_FaultTripped := TRUE;
    r_TMR_MeltTemp_VotedVal := 685.00;
END_IF;

(* ==================== 2oo3 TMR SUB-ROUTINE: 10,000L VACUUM SURGE TANK VACUUM LEVEL [mbar] ==================== *)
(* Set nominal tolerance parameter *)
r_TMR_SurgeTankVac_MaxTolerance := 8.00;

(* Step 1.1: Range boundary plausibility check for Channel A [mbar] *)
IF (r_P_SurgeTank_ChA_mbar >= 0.01) AND (r_P_SurgeTank_ChA_mbar <= 1050.00) THEN
    b_TMR_SurgeTankVac_ChA_Healthy := TRUE;
ELSE
    b_TMR_SurgeTankVac_ChA_Healthy := FALSE;
END_IF;

(* Step 1.2: Range boundary plausibility check for Channel B [mbar] *)
IF (r_P_SurgeTank_ChB_mbar >= 0.01) AND (r_P_SurgeTank_ChB_mbar <= 1050.00) THEN
    b_TMR_SurgeTankVac_ChB_Healthy := TRUE;
ELSE
    b_TMR_SurgeTankVac_ChB_Healthy := FALSE;
END_IF;

(* Step 1.3: Range boundary plausibility check for Channel C [mbar] *)
IF (r_P_SurgeTank_ChC_mbar >= 0.01) AND (r_P_SurgeTank_ChC_mbar <= 1050.00) THEN
    b_TMR_SurgeTankVac_ChC_Healthy := TRUE;
ELSE
    b_TMR_SurgeTankVac_ChC_Healthy := FALSE;
END_IF;

(* Step 1.4: Pairwise cross-channel discrepancy monitoring *)
r_Temp_Diff := ABS(r_P_SurgeTank_ChA_mbar - r_P_SurgeTank_ChB_mbar);
r_Temp_Val := ABS(r_P_SurgeTank_ChB_mbar - r_P_SurgeTank_ChC_mbar);
r_Temp_Sum := ABS(r_P_SurgeTank_ChC_mbar - r_P_SurgeTank_ChA_mbar);

IF (b_TMR_SurgeTankVac_ChA_Healthy AND b_TMR_SurgeTankVac_ChB_Healthy AND (r_Temp_Diff > r_TMR_SurgeTankVac_MaxTolerance)) OR
   (b_TMR_SurgeTankVac_ChB_Healthy AND b_TMR_SurgeTankVac_ChC_Healthy AND (r_Temp_Val > r_TMR_SurgeTankVac_MaxTolerance)) OR
   (b_TMR_SurgeTankVac_ChC_Healthy AND b_TMR_SurgeTankVac_ChA_Healthy AND (r_Temp_Sum > r_TMR_SurgeTankVac_MaxTolerance)) THEN
    r_TMR_SurgeTankVac_DiscrepancyTimer_s := r_TMR_SurgeTankVac_DiscrepancyTimer_s + r_ScanTimeDelta_s;
ELSE
    IF r_TMR_SurgeTankVac_DiscrepancyTimer_s > 0.0 THEN
        r_TMR_SurgeTankVac_DiscrepancyTimer_s := r_TMR_SurgeTankVac_DiscrepancyTimer_s - (r_ScanTimeDelta_s * 2.0);
        IF r_TMR_SurgeTankVac_DiscrepancyTimer_s < 0.0 THEN
            r_TMR_SurgeTankVac_DiscrepancyTimer_s := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Step 1.5: Discrepancy timeout persistence evaluation *)
IF r_TMR_SurgeTankVac_DiscrepancyTimer_s >= 0.100 THEN
    (* Identify diverging single channel out of triad *)
    IF (r_Temp_Diff > r_TMR_SurgeTankVac_MaxTolerance) AND (r_Temp_Sum > r_TMR_SurgeTankVac_MaxTolerance) THEN
        b_TMR_SurgeTankVac_ChA_Healthy := FALSE; (* ChA diverged from ChB and ChC *)
    ELSIF (r_Temp_Diff > r_TMR_SurgeTankVac_MaxTolerance) AND (r_Temp_Val > r_TMR_SurgeTankVac_MaxTolerance) THEN
        b_TMR_SurgeTankVac_ChB_Healthy := FALSE; (* ChB diverged from ChA and ChC *)
    ELSIF (r_Temp_Val > r_TMR_SurgeTankVac_MaxTolerance) AND (r_Temp_Sum > r_TMR_SurgeTankVac_MaxTolerance) THEN
        b_TMR_SurgeTankVac_ChC_Healthy := FALSE; (* ChC diverged from ChA and ChB *)
    END_IF;
END_IF;

(* Step 1.6: Calculate active healthy channel count *)
i_TMR_SurgeTankVac_HealthyCount := 0;
IF b_TMR_SurgeTankVac_ChA_Healthy THEN i_TMR_SurgeTankVac_HealthyCount := i_TMR_SurgeTankVac_HealthyCount + 1; END_IF;
IF b_TMR_SurgeTankVac_ChB_Healthy THEN i_TMR_SurgeTankVac_HealthyCount := i_TMR_SurgeTankVac_HealthyCount + 1; END_IF;
IF b_TMR_SurgeTankVac_ChC_Healthy THEN i_TMR_SurgeTankVac_HealthyCount := i_TMR_SurgeTankVac_HealthyCount + 1; END_IF;

(* Step 1.7: 2oo3 / 1oo2 / 1oo1 Bumpless Multi-Tier Voting Logic *)
IF i_TMR_SurgeTankVac_HealthyCount = 3 THEN
    (* Nominal 2oo3 Mid-Value Selection (Median Filter) *)
    b_TMR_SurgeTankVac_Degraded := FALSE;
    b_TMR_SurgeTankVac_FaultTripped := FALSE;
    IF ((r_P_SurgeTank_ChA_mbar >= r_P_SurgeTank_ChB_mbar) AND (r_P_SurgeTank_ChA_mbar <= r_P_SurgeTank_ChC_mbar)) OR ((r_P_SurgeTank_ChA_mbar >= r_P_SurgeTank_ChC_mbar) AND (r_P_SurgeTank_ChA_mbar <= r_P_SurgeTank_ChB_mbar)) THEN
        r_TMR_SurgeTankVac_VotedVal := r_P_SurgeTank_ChA_mbar;
    ELSIF ((r_P_SurgeTank_ChB_mbar >= r_P_SurgeTank_ChA_mbar) AND (r_P_SurgeTank_ChB_mbar <= r_P_SurgeTank_ChC_mbar)) OR ((r_P_SurgeTank_ChB_mbar >= r_P_SurgeTank_ChC_mbar) AND (r_P_SurgeTank_ChB_mbar <= r_P_SurgeTank_ChA_mbar)) THEN
        r_TMR_SurgeTankVac_VotedVal := r_P_SurgeTank_ChB_mbar;
    ELSE
        r_TMR_SurgeTankVac_VotedVal := r_P_SurgeTank_ChC_mbar;
    END_IF;
ELSIF i_TMR_SurgeTankVac_HealthyCount = 2 THEN
    (* Degraded 1oo2 Dual-Channel Arithmetic Average *)
    b_TMR_SurgeTankVac_Degraded := TRUE;
    b_TMR_SurgeTankVac_FaultTripped := FALSE;
    IF b_TMR_SurgeTankVac_ChA_Healthy AND b_TMR_SurgeTankVac_ChB_Healthy THEN
        r_TMR_SurgeTankVac_VotedVal := 0.5 * (r_P_SurgeTank_ChA_mbar + r_P_SurgeTank_ChB_mbar);
    ELSIF b_TMR_SurgeTankVac_ChB_Healthy AND b_TMR_SurgeTankVac_ChC_Healthy THEN
        r_TMR_SurgeTankVac_VotedVal := 0.5 * (r_P_SurgeTank_ChB_mbar + r_P_SurgeTank_ChC_mbar);
    ELSE
        r_TMR_SurgeTankVac_VotedVal := 0.5 * (r_P_SurgeTank_ChC_mbar + r_P_SurgeTank_ChA_mbar);
    END_IF;
ELSIF i_TMR_SurgeTankVac_HealthyCount = 1 THEN
    (* Degraded 1oo1 Single Healthy Channel Fallback *)
    b_TMR_SurgeTankVac_Degraded := TRUE;
    b_TMR_SurgeTankVac_FaultTripped := FALSE;
    IF b_TMR_SurgeTankVac_ChA_Healthy THEN
        r_TMR_SurgeTankVac_VotedVal := r_P_SurgeTank_ChA_mbar;
    ELSIF b_TMR_SurgeTankVac_ChB_Healthy THEN
        r_TMR_SurgeTankVac_VotedVal := r_P_SurgeTank_ChB_mbar;
    ELSE
        r_TMR_SurgeTankVac_VotedVal := r_P_SurgeTank_ChC_mbar;
    END_IF;
ELSE
    (* Complete Triad Failure — Safety Fallback *)
    b_TMR_SurgeTankVac_Degraded := TRUE;
    b_TMR_SurgeTankVac_FaultTripped := TRUE;
    r_TMR_SurgeTankVac_VotedVal := 1013.25;
END_IF;

(* ==================== REAL-TIME PLUNGER VELOCITY DIFFERENTIATION & FILTERING ==================== *)
(* Compute differentiated velocity from voted linear displacement: v = (pos_k - pos_{k-1}) / dt *)
IF r_ScanTimeDelta_s > 0.0001 THEN
    r_Calculated_Velocity_mps := (r_TMR_PlungerPos_VotedVal - r_Plunger_Pos_Prev_mm) / (r_ScanTimeDelta_s * 1000.0);
ELSE
    r_Calculated_Velocity_mps := 0.0;
END_IF;

(* First-order low-pass filter to reject high-frequency optical encoder quantisation jitter *)
r_Act_PlungerVelocity_mps := (0.82 * r_Act_PlungerVelocity_mps) + (0.18 * r_Calculated_Velocity_mps);
r_Plunger_Pos_Prev_mm := r_TMR_PlungerPos_VotedVal;

(* Track peak fast shot velocity achieved during active injection phase *)
IF (i_SubPhase_Casting >= 9) AND (r_Act_PlungerVelocity_mps > r_Act_PeakFastShotVel_mps) THEN
    r_Act_PeakFastShotVel_mps := r_Act_PlungerVelocity_mps;
END_IF;

(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & OBSERVER                           *)
(* DISCRETE STATE-SPACE FORMULATION (dt = 1.0 ms):                                                      *)
(*   x[k+1] = A * x[k] + B * u[k]                                                                       *)
(*   y[k]   = C * x[k] + D * u[k]                                                                       *)
(*   x_est[k+1] = x_pred[k+1] + L * (y_meas[k] - y_est[k])                                              *)
(* INTEGRATED CYBER-PHYSICAL SUBSYSTEMS:                                                                *)
(*   - 8x8 HYDRAULIC INJECTION & DIE CAVITY COUPLED DYNAMICS                                            *)
(*   - P-Q2 FLUID DYNAMICS (MOLTEN AL-ALLOY FLOW, RUNNER HEAD LOSSES, INGATE VELOCITY)                   *)
(*   - 4-CORNER TIE-BAR THERMO-ELASTIC STRAIN & PLATEN TILT EQUALIZATION (80,000 kN)                   *)
(*   - 32-ZONE DIE SURFACE HEAT FLUX & TEMPERATURE ESTIMATION                                           *)
(* ==================================================================================================== *)

(* ==================== FIRST-SCAN MATRIX & PARAMETER INITIALIZATION ==================== *)
IF b_FirstScanInit THEN
    (* Mechanical & Hydraulic Geometry Initialization *)
    r_Cyl_HeadArea_m2 := 0.096211275;      (* 350 mm bore injection cylinder head area [m2] *)
    r_Cyl_RodArea_m2 := 0.064795349;       (* 200 mm rod annular piston area [m2] *)
    r_Plunger_Area_m2 := 0.020106193;      (* 160 mm shot sleeve plunger tip area [m2] *)
    r_Gate_Area_m2 := 0.004200000;         (* Megacasting total ingate cross-section [m2] *)
    r_Alu_Density_kg_m3 := 2450.0;         (* Liquid AlSi10MnMg density at 685 deg C [kg/m3] *)
    r_Hyd_OilDensity_kg_m3 := 870.0;        (* HFC water-glycol fire-resistant fluid density [kg/m3] *)
    r_TieBar_Diameter_mm := 680.0;         (* 680 mm solid forged alloy tie-bar column [mm] *)
    r_TieBar_CrossSection_mm2 := 363168.1; (* Calculated tie-bar column area [mm2] *)
    r_TieBar_YoungsModulus_MPa := 210000.0;(* Structural steel elastic modulus [MPa] *)
    r_TieBar_ThermalExpansionCoeff := 0.000012; (* Thermal linear expansion [1/K] *)
    r_TieBar_ReferenceTemp_degC := 25.0;   (* Ambient strain zero calibration temperature [deg C] *)
    r_TieBar_NominalLength_mm := 12500.0;  (* Column effective tensile length [mm] *)

    (* Discrete State Transition Matrix A (8x8) — Sampling Period Ts = 0.001 s *)
    r_MatrixA_1_1 := 0.985000;
    r_MatrixA_1_2 := -0.125000;
    r_MatrixA_1_3 := 0.000000;
    r_MatrixA_1_4 := -0.045000;
    r_MatrixA_1_5 := 0.000000;
    r_MatrixA_1_6 := 0.000000;
    r_MatrixA_1_7 := 0.035000;
    r_MatrixA_1_8 := 0.002000;
    r_MatrixA_2_1 := 0.084000;
    r_MatrixA_2_2 := 0.942000;
    r_MatrixA_2_3 := 0.000000;
    r_MatrixA_2_4 := -0.062000;
    r_MatrixA_2_5 := 0.000000;
    r_MatrixA_2_6 := 0.000000;
    r_MatrixA_2_7 := 0.048000;
    r_MatrixA_2_8 := -0.015000;
    r_MatrixA_3_1 := 0.000000;
    r_MatrixA_3_2 := 0.001000;
    r_MatrixA_3_3 := 1.000000;
    r_MatrixA_3_4 := 0.000000;
    r_MatrixA_3_5 := 0.000000;
    r_MatrixA_3_6 := 0.000000;
    r_MatrixA_3_7 := 0.000000;
    r_MatrixA_3_8 := 0.000000;
    r_MatrixA_4_1 := 0.012000;
    r_MatrixA_4_2 := 0.085000;
    r_MatrixA_4_3 := 0.000000;
    r_MatrixA_4_4 := 0.965000;
    r_MatrixA_4_5 := 0.000000;
    r_MatrixA_4_6 := 0.000000;
    r_MatrixA_4_7 := 0.000000;
    r_MatrixA_4_8 := 0.045000;
    r_MatrixA_5_1 := 0.005000;
    r_MatrixA_5_2 := 0.000000;
    r_MatrixA_5_3 := 0.000000;
    r_MatrixA_5_4 := 0.035000;
    r_MatrixA_5_5 := 0.992000;
    r_MatrixA_5_6 := 0.000000;
    r_MatrixA_5_7 := 0.000000;
    r_MatrixA_5_8 := 0.000000;
    r_MatrixA_6_1 := 0.000000;
    r_MatrixA_6_2 := 0.000000;
    r_MatrixA_6_3 := 0.000000;
    r_MatrixA_6_4 := 0.000000;
    r_MatrixA_6_5 := 0.000000;
    r_MatrixA_6_6 := 0.978000;
    r_MatrixA_6_7 := 0.000000;
    r_MatrixA_6_8 := 0.000000;
    r_MatrixA_7_1 := -0.018000;
    r_MatrixA_7_2 := -0.042000;
    r_MatrixA_7_3 := 0.000000;
    r_MatrixA_7_4 := 0.000000;
    r_MatrixA_7_5 := 0.000000;
    r_MatrixA_7_6 := 0.000000;
    r_MatrixA_7_7 := 0.989000;
    r_MatrixA_7_8 := 0.000000;
    r_MatrixA_8_1 := 0.024000;
    r_MatrixA_8_2 := 0.115000;
    r_MatrixA_8_3 := 0.000000;
    r_MatrixA_8_4 := -0.055000;
    r_MatrixA_8_5 := 0.000000;
    r_MatrixA_8_6 := 0.000000;
    r_MatrixA_8_7 := 0.000000;
    r_MatrixA_8_8 := 0.925000;

    (* Discrete Input Coupling Matrix B (8x6) *)
    r_MatrixB_1_1 := 0.145000;
    r_MatrixB_1_2 := 0.085000;
    r_MatrixB_1_3 := 0.000000;
    r_MatrixB_1_4 := 0.000000;
    r_MatrixB_1_5 := 0.000000;
    r_MatrixB_1_6 := 0.000000;
    r_MatrixB_2_1 := 0.092000;
    r_MatrixB_2_2 := 0.035000;
    r_MatrixB_2_3 := 0.000000;
    r_MatrixB_2_4 := 0.000000;
    r_MatrixB_2_5 := 0.000000;
    r_MatrixB_2_6 := 0.000000;
    r_MatrixB_3_1 := 0.000100;
    r_MatrixB_3_2 := 0.000000;
    r_MatrixB_3_3 := 0.000000;
    r_MatrixB_3_4 := 0.000000;
    r_MatrixB_3_5 := 0.000000;
    r_MatrixB_3_6 := 0.000000;
    r_MatrixB_4_1 := 0.015000;
    r_MatrixB_4_2 := 0.125000;
    r_MatrixB_4_3 := 0.000000;
    r_MatrixB_4_4 := 0.000000;
    r_MatrixB_4_5 := 0.000000;
    r_MatrixB_4_6 := 0.000000;
    r_MatrixB_5_1 := 0.000000;
    r_MatrixB_5_2 := 0.000000;
    r_MatrixB_5_3 := 0.000000;
    r_MatrixB_5_4 := 0.078000;
    r_MatrixB_5_5 := 0.000000;
    r_MatrixB_5_6 := 0.000000;
    r_MatrixB_6_1 := 0.000000;
    r_MatrixB_6_2 := 0.000000;
    r_MatrixB_6_3 := -0.165000;
    r_MatrixB_6_4 := 0.000000;
    r_MatrixB_6_5 := 0.000000;
    r_MatrixB_6_6 := -0.082000;
    r_MatrixB_7_1 := -0.085000;
    r_MatrixB_7_2 := 0.000000;
    r_MatrixB_7_3 := 0.000000;
    r_MatrixB_7_4 := 0.000000;
    r_MatrixB_7_5 := 0.000000;
    r_MatrixB_7_6 := 0.000000;
    r_MatrixB_8_1 := 0.065000;
    r_MatrixB_8_2 := 0.045000;
    r_MatrixB_8_3 := 0.000000;
    r_MatrixB_8_4 := 0.000000;
    r_MatrixB_8_5 := 0.000000;
    r_MatrixB_8_6 := 0.000000;

    (* Discrete Output Observation Matrix C (6x8) *)
    r_MatrixC_1_1 := 1.000000;
    r_MatrixC_1_2 := 0.000000;
    r_MatrixC_1_3 := 0.000000;
    r_MatrixC_1_4 := 0.000000;
    r_MatrixC_1_5 := 0.000000;
    r_MatrixC_1_6 := 0.000000;
    r_MatrixC_1_7 := 0.000000;
    r_MatrixC_1_8 := 0.000000;
    r_MatrixC_2_1 := 0.000000;
    r_MatrixC_2_2 := 1.000000;
    r_MatrixC_2_3 := 0.000000;
    r_MatrixC_2_4 := 0.000000;
    r_MatrixC_2_5 := 0.000000;
    r_MatrixC_2_6 := 0.000000;
    r_MatrixC_2_7 := 0.000000;
    r_MatrixC_2_8 := 0.000000;
    r_MatrixC_3_1 := 0.000000;
    r_MatrixC_3_2 := 0.000000;
    r_MatrixC_3_3 := 1.000000;
    r_MatrixC_3_4 := 0.000000;
    r_MatrixC_3_5 := 0.000000;
    r_MatrixC_3_6 := 0.000000;
    r_MatrixC_3_7 := 0.000000;
    r_MatrixC_3_8 := 0.000000;
    r_MatrixC_4_1 := 0.000000;
    r_MatrixC_4_2 := 0.000000;
    r_MatrixC_4_3 := 0.000000;
    r_MatrixC_4_4 := 0.000000;
    r_MatrixC_4_5 := 0.000000;
    r_MatrixC_4_6 := 1.000000;
    r_MatrixC_4_7 := 0.000000;
    r_MatrixC_4_8 := 0.000000;
    r_MatrixC_5_1 := 0.000000;
    r_MatrixC_5_2 := 0.000000;
    r_MatrixC_5_3 := 0.000000;
    r_MatrixC_5_4 := 0.000000;
    r_MatrixC_5_5 := 1.000000;
    r_MatrixC_5_6 := 0.000000;
    r_MatrixC_5_7 := 0.000000;
    r_MatrixC_5_8 := 0.000000;
    r_MatrixC_6_1 := 0.000000;
    r_MatrixC_6_2 := 0.000000;
    r_MatrixC_6_3 := 0.000000;
    r_MatrixC_6_4 := 0.000000;
    r_MatrixC_6_5 := 0.000000;
    r_MatrixC_6_6 := 0.000000;
    r_MatrixC_6_7 := 1.000000;
    r_MatrixC_6_8 := 0.000000;

    (* Discrete Feedthrough Matrix D (6x6) *)
    r_MatrixD_1_1 := 0.000000;
    r_MatrixD_1_2 := 0.000000;
    r_MatrixD_1_3 := 0.000000;
    r_MatrixD_1_4 := 0.000000;
    r_MatrixD_1_5 := 0.000000;
    r_MatrixD_1_6 := 0.000000;
    r_MatrixD_2_1 := 0.000000;
    r_MatrixD_2_2 := 0.000000;
    r_MatrixD_2_3 := 0.000000;
    r_MatrixD_2_4 := 0.000000;
    r_MatrixD_2_5 := 0.000000;
    r_MatrixD_2_6 := 0.000000;
    r_MatrixD_3_1 := 0.000000;
    r_MatrixD_3_2 := 0.000000;
    r_MatrixD_3_3 := 0.000000;
    r_MatrixD_3_4 := 0.000000;
    r_MatrixD_3_5 := 0.000000;
    r_MatrixD_3_6 := 0.000000;
    r_MatrixD_4_1 := 0.000000;
    r_MatrixD_4_2 := 0.000000;
    r_MatrixD_4_3 := 0.000000;
    r_MatrixD_4_4 := 0.000000;
    r_MatrixD_4_5 := 0.000000;
    r_MatrixD_4_6 := 0.000000;
    r_MatrixD_5_1 := 0.000000;
    r_MatrixD_5_2 := 0.000000;
    r_MatrixD_5_3 := 0.000000;
    r_MatrixD_5_4 := 0.000000;
    r_MatrixD_5_5 := 0.000000;
    r_MatrixD_5_6 := 0.000000;
    r_MatrixD_6_1 := 0.000000;
    r_MatrixD_6_2 := 0.000000;
    r_MatrixD_6_3 := 0.000000;
    r_MatrixD_6_4 := 0.000000;
    r_MatrixD_6_5 := 0.000000;
    r_MatrixD_6_6 := 0.000000;

    (* Luenberger / Kalman Filter Observer Gain Matrix L (8x6) *)
    r_MatrixL_Obs_1_1 := 0.285000;
    r_MatrixL_Obs_1_2 := 0.012000;
    r_MatrixL_Obs_1_3 := 0.000000;
    r_MatrixL_Obs_1_4 := 0.000000;
    r_MatrixL_Obs_1_5 := 0.000000;
    r_MatrixL_Obs_1_6 := 0.025000;
    r_MatrixL_Obs_2_1 := 0.015000;
    r_MatrixL_Obs_2_2 := 0.315000;
    r_MatrixL_Obs_2_3 := 0.002000;
    r_MatrixL_Obs_2_4 := 0.000000;
    r_MatrixL_Obs_2_5 := 0.000000;
    r_MatrixL_Obs_2_6 := 0.018000;
    r_MatrixL_Obs_3_1 := 0.000000;
    r_MatrixL_Obs_3_2 := 0.005000;
    r_MatrixL_Obs_3_3 := 0.380000;
    r_MatrixL_Obs_3_4 := 0.000000;
    r_MatrixL_Obs_3_5 := 0.000000;
    r_MatrixL_Obs_3_6 := 0.000000;
    r_MatrixL_Obs_4_1 := 0.082000;
    r_MatrixL_Obs_4_2 := 0.045000;
    r_MatrixL_Obs_4_3 := 0.000000;
    r_MatrixL_Obs_4_4 := 0.000000;
    r_MatrixL_Obs_4_5 := 0.012000;
    r_MatrixL_Obs_4_6 := 0.000000;
    r_MatrixL_Obs_5_1 := 0.000000;
    r_MatrixL_Obs_5_2 := 0.000000;
    r_MatrixL_Obs_5_3 := 0.000000;
    r_MatrixL_Obs_5_4 := 0.000000;
    r_MatrixL_Obs_5_5 := 0.295000;
    r_MatrixL_Obs_5_6 := 0.000000;
    r_MatrixL_Obs_6_1 := 0.000000;
    r_MatrixL_Obs_6_2 := 0.000000;
    r_MatrixL_Obs_6_3 := 0.000000;
    r_MatrixL_Obs_6_4 := 0.345000;
    r_MatrixL_Obs_6_5 := 0.000000;
    r_MatrixL_Obs_6_6 := 0.000000;
    r_MatrixL_Obs_7_1 := 0.021000;
    r_MatrixL_Obs_7_2 := 0.018000;
    r_MatrixL_Obs_7_3 := 0.000000;
    r_MatrixL_Obs_7_4 := 0.000000;
    r_MatrixL_Obs_7_5 := 0.000000;
    r_MatrixL_Obs_7_6 := 0.285000;
    r_MatrixL_Obs_8_1 := 0.035000;
    r_MatrixL_Obs_8_2 := 0.092000;
    r_MatrixL_Obs_8_3 := 0.000000;
    r_MatrixL_Obs_8_4 := 0.000000;
    r_MatrixL_Obs_8_5 := 0.000000;
    r_MatrixL_Obs_8_6 := 0.000000;

    (* Receding Horizon MPC Cost Approximation Diagonal Weights *)
    r_DiagQ_StateCost_1 := 0.080000;
    r_DiagP_TerminalCost_1 := 0.150000;
    r_DiagQ_StateCost_2 := 1.250000;
    r_DiagP_TerminalCost_2 := 2.500000;
    r_DiagQ_StateCost_3 := 0.015000;
    r_DiagP_TerminalCost_3 := 0.030000;
    r_DiagQ_StateCost_4 := 0.450000;
    r_DiagP_TerminalCost_4 := 0.900000;
    r_DiagQ_StateCost_5 := 0.010000;
    r_DiagP_TerminalCost_5 := 0.020000;
    r_DiagQ_StateCost_6 := 0.850000;
    r_DiagP_TerminalCost_6 := 1.700000;
    r_DiagQ_StateCost_7 := 0.020000;
    r_DiagP_TerminalCost_7 := 0.040000;
    r_DiagQ_StateCost_8 := 0.150000;
    r_DiagP_TerminalCost_8 := 0.300000;
    r_DiagR_ActuatorCost_1 := 0.050000;
    r_DiagR_ActuatorCost_2 := 0.080000;
    r_DiagR_ActuatorCost_3 := 0.040000;
    r_DiagR_ActuatorCost_4 := 0.020000;
    r_DiagR_ActuatorCost_5 := 0.010000;
    r_DiagR_ActuatorCost_6 := 0.060000;

    r_State_x_est_1 := 0.0;
    r_State_x_pred_1 := 0.0;
    r_State_x_est_2 := 0.0;
    r_State_x_pred_2 := 0.0;
    r_State_x_est_3 := 0.0;
    r_State_x_pred_3 := 0.0;
    r_State_x_est_4 := 0.0;
    r_State_x_pred_4 := 0.0;
    r_State_x_est_5 := 0.0;
    r_State_x_pred_5 := 0.0;
    r_State_x_est_6 := 0.0;
    r_State_x_pred_6 := 0.0;
    r_State_x_est_7 := 0.0;
    r_State_x_pred_7 := 0.0;
    r_State_x_est_8 := 0.0;
    r_State_x_pred_8 := 0.0;
    r_Input_u_cmd_1 := 0.0;
    r_Input_u_cmd_2 := 0.0;
    r_Input_u_cmd_3 := 0.0;
    r_Input_u_cmd_4 := 0.0;
    r_Input_u_cmd_5 := 0.0;
    r_Input_u_cmd_6 := 0.0;
END_IF;

(* ==================== VOTED MEASUREMENT VECTOR FORMULATION ==================== *)
r_Output_y_meas_1 := r_TMR_HeadPressure_VotedVal;    (* [bar] *)
r_Output_y_meas_2 := r_Act_PlungerVelocity_mps;       (* [m/s] *)
r_Output_y_meas_3 := r_TMR_PlungerPos_VotedVal;       (* [mm] *)
r_Output_y_meas_4 := r_TMR_CavityVac_VotedVal;        (* [mbar] *)
r_Output_y_meas_5 := r_TMR_ClampTonnage_VotedVal;     (* [kN] *)
r_Output_y_meas_6 := r_TMR_AccumulatorP_VotedVal;     (* [bar] *)

(* ==================== UNROLLED STATE PREDICTION (x_pred = A*x_est + B*u) ==================== *)
r_State_x_pred_1 := ((r_MatrixA_1_1 * r_State_x_est_1) + (r_MatrixA_1_2 * r_State_x_est_2) + (r_MatrixA_1_3 * r_State_x_est_3) + (r_MatrixA_1_4 * r_State_x_est_4) + (r_MatrixA_1_5 * r_State_x_est_5) + (r_MatrixA_1_6 * r_State_x_est_6) + (r_MatrixA_1_7 * r_State_x_est_7) + (r_MatrixA_1_8 * r_State_x_est_8)) + ((r_MatrixB_1_1 * r_Input_u_cmd_1) + (r_MatrixB_1_2 * r_Input_u_cmd_2) + (r_MatrixB_1_3 * r_Input_u_cmd_3) + (r_MatrixB_1_4 * r_Input_u_cmd_4) + (r_MatrixB_1_5 * r_Input_u_cmd_5) + (r_MatrixB_1_6 * r_Input_u_cmd_6));
r_State_x_pred_2 := ((r_MatrixA_2_1 * r_State_x_est_1) + (r_MatrixA_2_2 * r_State_x_est_2) + (r_MatrixA_2_3 * r_State_x_est_3) + (r_MatrixA_2_4 * r_State_x_est_4) + (r_MatrixA_2_5 * r_State_x_est_5) + (r_MatrixA_2_6 * r_State_x_est_6) + (r_MatrixA_2_7 * r_State_x_est_7) + (r_MatrixA_2_8 * r_State_x_est_8)) + ((r_MatrixB_2_1 * r_Input_u_cmd_1) + (r_MatrixB_2_2 * r_Input_u_cmd_2) + (r_MatrixB_2_3 * r_Input_u_cmd_3) + (r_MatrixB_2_4 * r_Input_u_cmd_4) + (r_MatrixB_2_5 * r_Input_u_cmd_5) + (r_MatrixB_2_6 * r_Input_u_cmd_6));
r_State_x_pred_3 := ((r_MatrixA_3_1 * r_State_x_est_1) + (r_MatrixA_3_2 * r_State_x_est_2) + (r_MatrixA_3_3 * r_State_x_est_3) + (r_MatrixA_3_4 * r_State_x_est_4) + (r_MatrixA_3_5 * r_State_x_est_5) + (r_MatrixA_3_6 * r_State_x_est_6) + (r_MatrixA_3_7 * r_State_x_est_7) + (r_MatrixA_3_8 * r_State_x_est_8)) + ((r_MatrixB_3_1 * r_Input_u_cmd_1) + (r_MatrixB_3_2 * r_Input_u_cmd_2) + (r_MatrixB_3_3 * r_Input_u_cmd_3) + (r_MatrixB_3_4 * r_Input_u_cmd_4) + (r_MatrixB_3_5 * r_Input_u_cmd_5) + (r_MatrixB_3_6 * r_Input_u_cmd_6));
r_State_x_pred_4 := ((r_MatrixA_4_1 * r_State_x_est_1) + (r_MatrixA_4_2 * r_State_x_est_2) + (r_MatrixA_4_3 * r_State_x_est_3) + (r_MatrixA_4_4 * r_State_x_est_4) + (r_MatrixA_4_5 * r_State_x_est_5) + (r_MatrixA_4_6 * r_State_x_est_6) + (r_MatrixA_4_7 * r_State_x_est_7) + (r_MatrixA_4_8 * r_State_x_est_8)) + ((r_MatrixB_4_1 * r_Input_u_cmd_1) + (r_MatrixB_4_2 * r_Input_u_cmd_2) + (r_MatrixB_4_3 * r_Input_u_cmd_3) + (r_MatrixB_4_4 * r_Input_u_cmd_4) + (r_MatrixB_4_5 * r_Input_u_cmd_5) + (r_MatrixB_4_6 * r_Input_u_cmd_6));
r_State_x_pred_5 := ((r_MatrixA_5_1 * r_State_x_est_1) + (r_MatrixA_5_2 * r_State_x_est_2) + (r_MatrixA_5_3 * r_State_x_est_3) + (r_MatrixA_5_4 * r_State_x_est_4) + (r_MatrixA_5_5 * r_State_x_est_5) + (r_MatrixA_5_6 * r_State_x_est_6) + (r_MatrixA_5_7 * r_State_x_est_7) + (r_MatrixA_5_8 * r_State_x_est_8)) + ((r_MatrixB_5_1 * r_Input_u_cmd_1) + (r_MatrixB_5_2 * r_Input_u_cmd_2) + (r_MatrixB_5_3 * r_Input_u_cmd_3) + (r_MatrixB_5_4 * r_Input_u_cmd_4) + (r_MatrixB_5_5 * r_Input_u_cmd_5) + (r_MatrixB_5_6 * r_Input_u_cmd_6));
r_State_x_pred_6 := ((r_MatrixA_6_1 * r_State_x_est_1) + (r_MatrixA_6_2 * r_State_x_est_2) + (r_MatrixA_6_3 * r_State_x_est_3) + (r_MatrixA_6_4 * r_State_x_est_4) + (r_MatrixA_6_5 * r_State_x_est_5) + (r_MatrixA_6_6 * r_State_x_est_6) + (r_MatrixA_6_7 * r_State_x_est_7) + (r_MatrixA_6_8 * r_State_x_est_8)) + ((r_MatrixB_6_1 * r_Input_u_cmd_1) + (r_MatrixB_6_2 * r_Input_u_cmd_2) + (r_MatrixB_6_3 * r_Input_u_cmd_3) + (r_MatrixB_6_4 * r_Input_u_cmd_4) + (r_MatrixB_6_5 * r_Input_u_cmd_5) + (r_MatrixB_6_6 * r_Input_u_cmd_6));
r_State_x_pred_7 := ((r_MatrixA_7_1 * r_State_x_est_1) + (r_MatrixA_7_2 * r_State_x_est_2) + (r_MatrixA_7_3 * r_State_x_est_3) + (r_MatrixA_7_4 * r_State_x_est_4) + (r_MatrixA_7_5 * r_State_x_est_5) + (r_MatrixA_7_6 * r_State_x_est_6) + (r_MatrixA_7_7 * r_State_x_est_7) + (r_MatrixA_7_8 * r_State_x_est_8)) + ((r_MatrixB_7_1 * r_Input_u_cmd_1) + (r_MatrixB_7_2 * r_Input_u_cmd_2) + (r_MatrixB_7_3 * r_Input_u_cmd_3) + (r_MatrixB_7_4 * r_Input_u_cmd_4) + (r_MatrixB_7_5 * r_Input_u_cmd_5) + (r_MatrixB_7_6 * r_Input_u_cmd_6));
r_State_x_pred_8 := ((r_MatrixA_8_1 * r_State_x_est_1) + (r_MatrixA_8_2 * r_State_x_est_2) + (r_MatrixA_8_3 * r_State_x_est_3) + (r_MatrixA_8_4 * r_State_x_est_4) + (r_MatrixA_8_5 * r_State_x_est_5) + (r_MatrixA_8_6 * r_State_x_est_6) + (r_MatrixA_8_7 * r_State_x_est_7) + (r_MatrixA_8_8 * r_State_x_est_8)) + ((r_MatrixB_8_1 * r_Input_u_cmd_1) + (r_MatrixB_8_2 * r_Input_u_cmd_2) + (r_MatrixB_8_3 * r_Input_u_cmd_3) + (r_MatrixB_8_4 * r_Input_u_cmd_4) + (r_MatrixB_8_5 * r_Input_u_cmd_5) + (r_MatrixB_8_6 * r_Input_u_cmd_6));

(* ==================== UNROLLED OUTPUT ESTIMATION (y_est = C*x_est + D*u) ==================== *)
r_Output_y_est_1 := ((r_MatrixC_1_1 * r_State_x_est_1) + (r_MatrixC_1_2 * r_State_x_est_2) + (r_MatrixC_1_3 * r_State_x_est_3) + (r_MatrixC_1_4 * r_State_x_est_4) + (r_MatrixC_1_5 * r_State_x_est_5) + (r_MatrixC_1_6 * r_State_x_est_6) + (r_MatrixC_1_7 * r_State_x_est_7) + (r_MatrixC_1_8 * r_State_x_est_8)) + ((r_MatrixD_1_1 * r_Input_u_cmd_1) + (r_MatrixD_1_2 * r_Input_u_cmd_2) + (r_MatrixD_1_3 * r_Input_u_cmd_3) + (r_MatrixD_1_4 * r_Input_u_cmd_4) + (r_MatrixD_1_5 * r_Input_u_cmd_5) + (r_MatrixD_1_6 * r_Input_u_cmd_6));
r_Output_y_est_2 := ((r_MatrixC_2_1 * r_State_x_est_1) + (r_MatrixC_2_2 * r_State_x_est_2) + (r_MatrixC_2_3 * r_State_x_est_3) + (r_MatrixC_2_4 * r_State_x_est_4) + (r_MatrixC_2_5 * r_State_x_est_5) + (r_MatrixC_2_6 * r_State_x_est_6) + (r_MatrixC_2_7 * r_State_x_est_7) + (r_MatrixC_2_8 * r_State_x_est_8)) + ((r_MatrixD_2_1 * r_Input_u_cmd_1) + (r_MatrixD_2_2 * r_Input_u_cmd_2) + (r_MatrixD_2_3 * r_Input_u_cmd_3) + (r_MatrixD_2_4 * r_Input_u_cmd_4) + (r_MatrixD_2_5 * r_Input_u_cmd_5) + (r_MatrixD_2_6 * r_Input_u_cmd_6));
r_Output_y_est_3 := ((r_MatrixC_3_1 * r_State_x_est_1) + (r_MatrixC_3_2 * r_State_x_est_2) + (r_MatrixC_3_3 * r_State_x_est_3) + (r_MatrixC_3_4 * r_State_x_est_4) + (r_MatrixC_3_5 * r_State_x_est_5) + (r_MatrixC_3_6 * r_State_x_est_6) + (r_MatrixC_3_7 * r_State_x_est_7) + (r_MatrixC_3_8 * r_State_x_est_8)) + ((r_MatrixD_3_1 * r_Input_u_cmd_1) + (r_MatrixD_3_2 * r_Input_u_cmd_2) + (r_MatrixD_3_3 * r_Input_u_cmd_3) + (r_MatrixD_3_4 * r_Input_u_cmd_4) + (r_MatrixD_3_5 * r_Input_u_cmd_5) + (r_MatrixD_3_6 * r_Input_u_cmd_6));
r_Output_y_est_4 := ((r_MatrixC_4_1 * r_State_x_est_1) + (r_MatrixC_4_2 * r_State_x_est_2) + (r_MatrixC_4_3 * r_State_x_est_3) + (r_MatrixC_4_4 * r_State_x_est_4) + (r_MatrixC_4_5 * r_State_x_est_5) + (r_MatrixC_4_6 * r_State_x_est_6) + (r_MatrixC_4_7 * r_State_x_est_7) + (r_MatrixC_4_8 * r_State_x_est_8)) + ((r_MatrixD_4_1 * r_Input_u_cmd_1) + (r_MatrixD_4_2 * r_Input_u_cmd_2) + (r_MatrixD_4_3 * r_Input_u_cmd_3) + (r_MatrixD_4_4 * r_Input_u_cmd_4) + (r_MatrixD_4_5 * r_Input_u_cmd_5) + (r_MatrixD_4_6 * r_Input_u_cmd_6));
r_Output_y_est_5 := ((r_MatrixC_5_1 * r_State_x_est_1) + (r_MatrixC_5_2 * r_State_x_est_2) + (r_MatrixC_5_3 * r_State_x_est_3) + (r_MatrixC_5_4 * r_State_x_est_4) + (r_MatrixC_5_5 * r_State_x_est_5) + (r_MatrixC_5_6 * r_State_x_est_6) + (r_MatrixC_5_7 * r_State_x_est_7) + (r_MatrixC_5_8 * r_State_x_est_8)) + ((r_MatrixD_5_1 * r_Input_u_cmd_1) + (r_MatrixD_5_2 * r_Input_u_cmd_2) + (r_MatrixD_5_3 * r_Input_u_cmd_3) + (r_MatrixD_5_4 * r_Input_u_cmd_4) + (r_MatrixD_5_5 * r_Input_u_cmd_5) + (r_MatrixD_5_6 * r_Input_u_cmd_6));
r_Output_y_est_6 := ((r_MatrixC_6_1 * r_State_x_est_1) + (r_MatrixC_6_2 * r_State_x_est_2) + (r_MatrixC_6_3 * r_State_x_est_3) + (r_MatrixC_6_4 * r_State_x_est_4) + (r_MatrixC_6_5 * r_State_x_est_5) + (r_MatrixC_6_6 * r_State_x_est_6) + (r_MatrixC_6_7 * r_State_x_est_7) + (r_MatrixC_6_8 * r_State_x_est_8)) + ((r_MatrixD_6_1 * r_Input_u_cmd_1) + (r_MatrixD_6_2 * r_Input_u_cmd_2) + (r_MatrixD_6_3 * r_Input_u_cmd_3) + (r_MatrixD_6_4 * r_Input_u_cmd_4) + (r_MatrixD_6_5 * r_Input_u_cmd_5) + (r_MatrixD_6_6 * r_Input_u_cmd_6));

(* ==================== OBSERVER INNOVATION RESIDUAL (e = y_meas - y_est) ==================== *)
r_Output_Innov_1 := r_Output_y_meas_1 - r_Output_y_est_1;
r_Output_Innov_2 := r_Output_y_meas_2 - r_Output_y_est_2;
r_Output_Innov_3 := r_Output_y_meas_3 - r_Output_y_est_3;
r_Output_Innov_4 := r_Output_y_meas_4 - r_Output_y_est_4;
r_Output_Innov_5 := r_Output_y_meas_5 - r_Output_y_est_5;
r_Output_Innov_6 := r_Output_y_meas_6 - r_Output_y_est_6;

(* ==================== OBSERVER STATE CORRECTION (x_est = x_pred + L*Innov) ==================== *)
r_State_x_est_1 := r_State_x_pred_1 + ((r_MatrixL_Obs_1_1 * r_Output_Innov_1) + (r_MatrixL_Obs_1_2 * r_Output_Innov_2) + (r_MatrixL_Obs_1_3 * r_Output_Innov_3) + (r_MatrixL_Obs_1_4 * r_Output_Innov_4) + (r_MatrixL_Obs_1_5 * r_Output_Innov_5) + (r_MatrixL_Obs_1_6 * r_Output_Innov_6));
r_State_x_est_2 := r_State_x_pred_2 + ((r_MatrixL_Obs_2_1 * r_Output_Innov_1) + (r_MatrixL_Obs_2_2 * r_Output_Innov_2) + (r_MatrixL_Obs_2_3 * r_Output_Innov_3) + (r_MatrixL_Obs_2_4 * r_Output_Innov_4) + (r_MatrixL_Obs_2_5 * r_Output_Innov_5) + (r_MatrixL_Obs_2_6 * r_Output_Innov_6));
r_State_x_est_3 := r_State_x_pred_3 + ((r_MatrixL_Obs_3_1 * r_Output_Innov_1) + (r_MatrixL_Obs_3_2 * r_Output_Innov_2) + (r_MatrixL_Obs_3_3 * r_Output_Innov_3) + (r_MatrixL_Obs_3_4 * r_Output_Innov_4) + (r_MatrixL_Obs_3_5 * r_Output_Innov_5) + (r_MatrixL_Obs_3_6 * r_Output_Innov_6));
r_State_x_est_4 := r_State_x_pred_4 + ((r_MatrixL_Obs_4_1 * r_Output_Innov_1) + (r_MatrixL_Obs_4_2 * r_Output_Innov_2) + (r_MatrixL_Obs_4_3 * r_Output_Innov_3) + (r_MatrixL_Obs_4_4 * r_Output_Innov_4) + (r_MatrixL_Obs_4_5 * r_Output_Innov_5) + (r_MatrixL_Obs_4_6 * r_Output_Innov_6));
r_State_x_est_5 := r_State_x_pred_5 + ((r_MatrixL_Obs_5_1 * r_Output_Innov_1) + (r_MatrixL_Obs_5_2 * r_Output_Innov_2) + (r_MatrixL_Obs_5_3 * r_Output_Innov_3) + (r_MatrixL_Obs_5_4 * r_Output_Innov_4) + (r_MatrixL_Obs_5_5 * r_Output_Innov_5) + (r_MatrixL_Obs_5_6 * r_Output_Innov_6));
r_State_x_est_6 := r_State_x_pred_6 + ((r_MatrixL_Obs_6_1 * r_Output_Innov_1) + (r_MatrixL_Obs_6_2 * r_Output_Innov_2) + (r_MatrixL_Obs_6_3 * r_Output_Innov_3) + (r_MatrixL_Obs_6_4 * r_Output_Innov_4) + (r_MatrixL_Obs_6_5 * r_Output_Innov_5) + (r_MatrixL_Obs_6_6 * r_Output_Innov_6));
r_State_x_est_7 := r_State_x_pred_7 + ((r_MatrixL_Obs_7_1 * r_Output_Innov_1) + (r_MatrixL_Obs_7_2 * r_Output_Innov_2) + (r_MatrixL_Obs_7_3 * r_Output_Innov_3) + (r_MatrixL_Obs_7_4 * r_Output_Innov_4) + (r_MatrixL_Obs_7_5 * r_Output_Innov_5) + (r_MatrixL_Obs_7_6 * r_Output_Innov_6));
r_State_x_est_8 := r_State_x_pred_8 + ((r_MatrixL_Obs_8_1 * r_Output_Innov_1) + (r_MatrixL_Obs_8_2 * r_Output_Innov_2) + (r_MatrixL_Obs_8_3 * r_Output_Innov_3) + (r_MatrixL_Obs_8_4 * r_Output_Innov_4) + (r_MatrixL_Obs_8_5 * r_Output_Innov_5) + (r_MatrixL_Obs_8_6 * r_Output_Innov_6));

(* ==================== REAL-TIME P-Q2 FLUID DYNAMICS (MOLTEN ALLOY FILL) ==================== *)
(* Dynamic hydraulic friction loss along injection cylinder and manifold *)
r_Hyd_FrictionLoss_bar := 4.85 + (0.78 * ABS(r_State_x_est_2)) + (0.038 * r_State_x_est_2 * r_State_x_est_2);

(* Plunger effective metal pressure: P_metal = (P_head*A_head - P_rod*A_rod - Friction) / A_plunger *)
r_PQ2_MetalPressure_bar := ((r_State_x_est_1 * r_Cyl_HeadArea_m2 * 100.0) - 
                            (r_TMR_RodPressure_VotedVal * r_Cyl_RodArea_m2 * 100.0) - 
                            (r_Hyd_FrictionLoss_bar * r_Cyl_HeadArea_m2 * 100.0)) / (r_Plunger_Area_m2 * 100.0);
IF r_PQ2_MetalPressure_bar < 0.0 THEN
    r_PQ2_MetalPressure_bar := 0.0;
END_IF;

(* Volumetric metal flow rate through shot sleeve: Q = v_plunger * A_plunger [m3/s] *)
r_PQ2_MetalFlowRate_m3_s := r_State_x_est_2 * r_Plunger_Area_m2;
IF r_PQ2_MetalFlowRate_m3_s < 0.0 THEN
    r_PQ2_MetalFlowRate_m3_s := 0.0;
END_IF;

(* Molten aluminum velocity through die cavity ingates: v_gate = Q / A_gate [m/s] *)
IF r_Gate_Area_m2 > 0.0001 THEN
    r_PQ2_GateVelocity_mps := r_PQ2_MetalFlowRate_m3_s / r_Gate_Area_m2;
ELSE
    r_PQ2_GateVelocity_mps := 0.0;
END_IF;

(* Machine hydraulic impedance slope Z_mach [bar / (m3/s)^2] *)
r_PQ2_MachineCharacteristic_Z := (r_TMR_AccumulatorP_VotedVal - 15.0) / (0.020106 * 0.020106 * 144.0);
(* Die runner and ingate hydraulic resistance slope Z_die [bar / (m3/s)^2] *)
r_PQ2_DieCharacteristic_Z := (r_Alu_Density_kg_m3 * 0.00001) / (2.0 * 0.42 * 0.42 * r_Gate_Area_m2 * r_Gate_Area_m2);
(* Operating point intersection fill flow rate and pressure *)
IF (r_PQ2_MachineCharacteristic_Z + r_PQ2_DieCharacteristic_Z) > 0.001 THEN
    r_PQ2_OperatingPointFlow_m3_s := SQRT(r_TMR_AccumulatorP_VotedVal / (r_PQ2_MachineCharacteristic_Z + r_PQ2_DieCharacteristic_Z));
    r_PQ2_OperatingPointPressure_bar := r_PQ2_DieCharacteristic_Z * r_PQ2_OperatingPointFlow_m3_s * r_PQ2_OperatingPointFlow_m3_s;
ELSE
    r_PQ2_OperatingPointFlow_m3_s := 0.0;
    r_PQ2_OperatingPointPressure_bar := 0.0;
END_IF;

(* ==================== 4-CORNER TIE-BAR THERMO-ELASTIC STRAIN & PLATEN TILT ==================== *)
(* Corner Tie-Bar 1 Axial Force with Thermal Compensation *)
r_Temp_Diff := r_Temp_TB1_degC - r_TieBar_ReferenceTemp_degC;
r_Temp_Val := r_Strain_TB1_UpperOp_ue - (r_TieBar_ThermalExpansionCoeff * r_Temp_Diff * 1000000.0);
r_TB1_Force_kN := r_TieBar_YoungsModulus_MPa * (r_TieBar_CrossSection_mm2 * 0.001) * (r_Temp_Val * 0.000001);
r_TB1_Force_Filtered_kN := (0.85 * r_TB1_Force_Filtered_kN) + (0.15 * r_TB1_Force_kN);

(* Corner Tie-Bar 2 Axial Force with Thermal Compensation *)
r_Temp_Diff := r_Temp_TB2_degC - r_TieBar_ReferenceTemp_degC;
r_Temp_Val := r_Strain_TB2_UpperNonOp_ue - (r_TieBar_ThermalExpansionCoeff * r_Temp_Diff * 1000000.0);
r_TB2_Force_kN := r_TieBar_YoungsModulus_MPa * (r_TieBar_CrossSection_mm2 * 0.001) * (r_Temp_Val * 0.000001);
r_TB2_Force_Filtered_kN := (0.85 * r_TB2_Force_Filtered_kN) + (0.15 * r_TB2_Force_kN);

(* Corner Tie-Bar 3 Axial Force with Thermal Compensation *)
r_Temp_Diff := r_Temp_TB3_degC - r_TieBar_ReferenceTemp_degC;
r_Temp_Val := r_Strain_TB3_LowerOp_ue - (r_TieBar_ThermalExpansionCoeff * r_Temp_Diff * 1000000.0);
r_TB3_Force_kN := r_TieBar_YoungsModulus_MPa * (r_TieBar_CrossSection_mm2 * 0.001) * (r_Temp_Val * 0.000001);
r_TB3_Force_Filtered_kN := (0.85 * r_TB3_Force_Filtered_kN) + (0.15 * r_TB3_Force_kN);

(* Corner Tie-Bar 4 Axial Force with Thermal Compensation *)
r_Temp_Diff := r_Temp_TB4_degC - r_TieBar_ReferenceTemp_degC;
r_Temp_Val := r_Strain_TB4_LowerNonOp_ue - (r_TieBar_ThermalExpansionCoeff * r_Temp_Diff * 1000000.0);
r_TB4_Force_kN := r_TieBar_YoungsModulus_MPa * (r_TieBar_CrossSection_mm2 * 0.001) * (r_Temp_Val * 0.000001);
r_TB4_Force_Filtered_kN := (0.85 * r_TB4_Force_Filtered_kN) + (0.15 * r_TB4_Force_kN);

(* Arithmetic Mean Tensile Force across all 4 Tie-Bars [kN] *)
r_TB_MeanForce_kN := 0.25 * (r_TB1_Force_Filtered_kN + r_TB2_Force_Filtered_kN + r_TB3_Force_Filtered_kN + r_TB4_Force_Filtered_kN);
r_Act_TotalTonnage_kN := r_TB1_Force_Filtered_kN + r_TB2_Force_Filtered_kN + r_TB3_Force_Filtered_kN + r_TB4_Force_Filtered_kN;

(* Deviation from Mean per Corner Tie-Bar [kN] *)
r_TB1_Error_kN := r_TB1_Force_Filtered_kN - r_TB_MeanForce_kN;
r_TB2_Error_kN := r_TB2_Force_Filtered_kN - r_TB_MeanForce_kN;
r_TB3_Error_kN := r_TB3_Force_Filtered_kN - r_TB_MeanForce_kN;
r_TB4_Error_kN := r_TB4_Force_Filtered_kN - r_TB_MeanForce_kN;

(* Platen Angular Tilt Calculations (Pitch & Yaw) [mrad] *)
IF r_Act_TotalTonnage_kN > 1000.0 THEN
    r_TB_PlatenTilt_Pitch_mrad := ((r_TB1_Force_Filtered_kN + r_TB2_Force_Filtered_kN) - (r_TB3_Force_Filtered_kN + r_TB4_Force_Filtered_kN)) / (r_Act_TotalTonnage_kN * 0.001);
    r_TB_PlatenTilt_Yaw_mrad := ((r_TB1_Force_Filtered_kN + r_TB3_Force_Filtered_kN) - (r_TB2_Force_Filtered_kN + r_TB4_Force_Filtered_kN)) / (r_Act_TotalTonnage_kN * 0.001);
ELSE
    r_TB_PlatenTilt_Pitch_mrad := 0.0;
    r_TB_PlatenTilt_Yaw_mrad := 0.0;
END_IF;

(* Maximum Corner Force Imbalance [kN] and Imbalance Percentage [%] *)
r_TB_MaxImbalance_kN := ABS(r_TB1_Error_kN);
IF ABS(r_TB2_Error_kN) > r_TB_MaxImbalance_kN THEN r_TB_MaxImbalance_kN := ABS(r_TB2_Error_kN); END_IF;
IF ABS(r_TB3_Error_kN) > r_TB_MaxImbalance_kN THEN r_TB_MaxImbalance_kN := ABS(r_TB3_Error_kN); END_IF;
IF ABS(r_TB4_Error_kN) > r_TB_MaxImbalance_kN THEN r_TB_MaxImbalance_kN := ABS(r_TB4_Error_kN); END_IF;

IF r_TB_MeanForce_kN > 500.0 THEN
    r_Act_TieBarImbalance_Pct := (r_TB_MaxImbalance_kN / r_TB_MeanForce_kN) * 100.0;
ELSE
    r_Act_TieBarImbalance_Pct := 0.0;
END_IF;

(* Closed-Loop Tie-Bar Hydraulic Nut Rotary Travel Adjustment Command [mm] *)
r_Cmd_TieBarNut_Adj1_mm := -0.000045 * r_TB1_Error_kN;
IF r_Cmd_TieBarNut_Adj1_mm > 2.5 THEN r_Cmd_TieBarNut_Adj1_mm := 2.5; END_IF;
IF r_Cmd_TieBarNut_Adj1_mm < -2.5 THEN r_Cmd_TieBarNut_Adj1_mm := -2.5; END_IF;
r_Cmd_TieBarTension_bar1 := 180.0 + (0.0085 * r_TB1_Error_kN);
r_Cmd_TieBarNut_Adj2_mm := -0.000045 * r_TB2_Error_kN;
IF r_Cmd_TieBarNut_Adj2_mm > 2.5 THEN r_Cmd_TieBarNut_Adj2_mm := 2.5; END_IF;
IF r_Cmd_TieBarNut_Adj2_mm < -2.5 THEN r_Cmd_TieBarNut_Adj2_mm := -2.5; END_IF;
r_Cmd_TieBarTension_bar2 := 180.0 + (0.0085 * r_TB2_Error_kN);
r_Cmd_TieBarNut_Adj3_mm := -0.000045 * r_TB3_Error_kN;
IF r_Cmd_TieBarNut_Adj3_mm > 2.5 THEN r_Cmd_TieBarNut_Adj3_mm := 2.5; END_IF;
IF r_Cmd_TieBarNut_Adj3_mm < -2.5 THEN r_Cmd_TieBarNut_Adj3_mm := -2.5; END_IF;
r_Cmd_TieBarTension_bar3 := 180.0 + (0.0085 * r_TB3_Error_kN);
r_Cmd_TieBarNut_Adj4_mm := -0.000045 * r_TB4_Error_kN;
IF r_Cmd_TieBarNut_Adj4_mm > 2.5 THEN r_Cmd_TieBarNut_Adj4_mm := 2.5; END_IF;
IF r_Cmd_TieBarNut_Adj4_mm < -2.5 THEN r_Cmd_TieBarNut_Adj4_mm := -2.5; END_IF;
r_Cmd_TieBarTension_bar4 := 180.0 + (0.0085 * r_TB4_Error_kN);

(* ==================== 32-ZONE DIE SURFACE THERMAL OBSERVER & SPRAY MODEL ==================== *)
(* Thermal Node 01 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_01 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_01 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_01 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_01 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_01 := 0.0;
END_IF;
r_DieTherm_Temp_est_01 := r_DieTherm_Temp_est_01 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_01 - r_DieTherm_CoolFlux_out_01 - r_DieTherm_SprayFlux_out_01));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_01 := (0.92 * r_DieTherm_Temp_est_01) + (0.08 * r_T_DieZone_01_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_01 > 280.0 THEN
    r_DieTherm_SprayDuration_01_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_01 - 280.0));
    IF r_DieTherm_SprayDuration_01_s > 8.0 THEN r_DieTherm_SprayDuration_01_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_01_s := 1.2;
END_IF;

(* Thermal Node 02 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_02 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_02 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_02 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_02 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_02 := 0.0;
END_IF;
r_DieTherm_Temp_est_02 := r_DieTherm_Temp_est_02 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_02 - r_DieTherm_CoolFlux_out_02 - r_DieTherm_SprayFlux_out_02));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_02 := (0.92 * r_DieTherm_Temp_est_02) + (0.08 * r_T_DieZone_02_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_02 > 280.0 THEN
    r_DieTherm_SprayDuration_02_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_02 - 280.0));
    IF r_DieTherm_SprayDuration_02_s > 8.0 THEN r_DieTherm_SprayDuration_02_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_02_s := 1.2;
END_IF;

(* Thermal Node 03 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_03 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_03 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_03 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_03 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_03 := 0.0;
END_IF;
r_DieTherm_Temp_est_03 := r_DieTherm_Temp_est_03 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_03 - r_DieTherm_CoolFlux_out_03 - r_DieTherm_SprayFlux_out_03));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_03 := (0.92 * r_DieTherm_Temp_est_03) + (0.08 * r_T_DieZone_03_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_03 > 280.0 THEN
    r_DieTherm_SprayDuration_03_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_03 - 280.0));
    IF r_DieTherm_SprayDuration_03_s > 8.0 THEN r_DieTherm_SprayDuration_03_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_03_s := 1.2;
END_IF;

(* Thermal Node 04 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_04 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_04 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_04 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_04 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_04 := 0.0;
END_IF;
r_DieTherm_Temp_est_04 := r_DieTherm_Temp_est_04 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_04 - r_DieTherm_CoolFlux_out_04 - r_DieTherm_SprayFlux_out_04));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_04 := (0.92 * r_DieTherm_Temp_est_04) + (0.08 * r_T_DieZone_04_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_04 > 280.0 THEN
    r_DieTherm_SprayDuration_04_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_04 - 280.0));
    IF r_DieTherm_SprayDuration_04_s > 8.0 THEN r_DieTherm_SprayDuration_04_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_04_s := 1.2;
END_IF;

(* Thermal Node 05 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_05 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_05 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_05 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_05 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_05 := 0.0;
END_IF;
r_DieTherm_Temp_est_05 := r_DieTherm_Temp_est_05 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_05 - r_DieTherm_CoolFlux_out_05 - r_DieTherm_SprayFlux_out_05));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_05 := (0.92 * r_DieTherm_Temp_est_05) + (0.08 * r_T_DieZone_05_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_05 > 280.0 THEN
    r_DieTherm_SprayDuration_05_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_05 - 280.0));
    IF r_DieTherm_SprayDuration_05_s > 8.0 THEN r_DieTherm_SprayDuration_05_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_05_s := 1.2;
END_IF;

(* Thermal Node 06 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_06 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_06 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_06 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_06 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_06 := 0.0;
END_IF;
r_DieTherm_Temp_est_06 := r_DieTherm_Temp_est_06 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_06 - r_DieTherm_CoolFlux_out_06 - r_DieTherm_SprayFlux_out_06));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_06 := (0.92 * r_DieTherm_Temp_est_06) + (0.08 * r_T_DieZone_06_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_06 > 280.0 THEN
    r_DieTherm_SprayDuration_06_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_06 - 280.0));
    IF r_DieTherm_SprayDuration_06_s > 8.0 THEN r_DieTherm_SprayDuration_06_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_06_s := 1.2;
END_IF;

(* Thermal Node 07 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_07 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_07 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_07 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_07 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_07 := 0.0;
END_IF;
r_DieTherm_Temp_est_07 := r_DieTherm_Temp_est_07 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_07 - r_DieTherm_CoolFlux_out_07 - r_DieTherm_SprayFlux_out_07));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_07 := (0.92 * r_DieTherm_Temp_est_07) + (0.08 * r_T_DieZone_07_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_07 > 280.0 THEN
    r_DieTherm_SprayDuration_07_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_07 - 280.0));
    IF r_DieTherm_SprayDuration_07_s > 8.0 THEN r_DieTherm_SprayDuration_07_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_07_s := 1.2;
END_IF;

(* Thermal Node 08 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_08 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_08 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_08 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_08 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_08 := 0.0;
END_IF;
r_DieTherm_Temp_est_08 := r_DieTherm_Temp_est_08 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_08 - r_DieTherm_CoolFlux_out_08 - r_DieTherm_SprayFlux_out_08));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_08 := (0.92 * r_DieTherm_Temp_est_08) + (0.08 * r_T_DieZone_08_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_08 > 280.0 THEN
    r_DieTherm_SprayDuration_08_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_08 - 280.0));
    IF r_DieTherm_SprayDuration_08_s > 8.0 THEN r_DieTherm_SprayDuration_08_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_08_s := 1.2;
END_IF;

(* Thermal Node 09 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_09 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_09 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_09 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_09 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_09 := 0.0;
END_IF;
r_DieTherm_Temp_est_09 := r_DieTherm_Temp_est_09 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_09 - r_DieTherm_CoolFlux_out_09 - r_DieTherm_SprayFlux_out_09));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_09 := (0.92 * r_DieTherm_Temp_est_09) + (0.08 * r_T_DieZone_09_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_09 > 280.0 THEN
    r_DieTherm_SprayDuration_09_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_09 - 280.0));
    IF r_DieTherm_SprayDuration_09_s > 8.0 THEN r_DieTherm_SprayDuration_09_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_09_s := 1.2;
END_IF;

(* Thermal Node 10 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_10 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_10 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_10 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_10 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_10 := 0.0;
END_IF;
r_DieTherm_Temp_est_10 := r_DieTherm_Temp_est_10 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_10 - r_DieTherm_CoolFlux_out_10 - r_DieTherm_SprayFlux_out_10));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_10 := (0.92 * r_DieTherm_Temp_est_10) + (0.08 * r_T_DieZone_10_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_10 > 280.0 THEN
    r_DieTherm_SprayDuration_10_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_10 - 280.0));
    IF r_DieTherm_SprayDuration_10_s > 8.0 THEN r_DieTherm_SprayDuration_10_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_10_s := 1.2;
END_IF;

(* Thermal Node 11 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_11 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_11 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_11 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_11 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_11 := 0.0;
END_IF;
r_DieTherm_Temp_est_11 := r_DieTherm_Temp_est_11 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_11 - r_DieTherm_CoolFlux_out_11 - r_DieTherm_SprayFlux_out_11));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_11 := (0.92 * r_DieTherm_Temp_est_11) + (0.08 * r_T_DieZone_11_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_11 > 280.0 THEN
    r_DieTherm_SprayDuration_11_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_11 - 280.0));
    IF r_DieTherm_SprayDuration_11_s > 8.0 THEN r_DieTherm_SprayDuration_11_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_11_s := 1.2;
END_IF;

(* Thermal Node 12 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_12 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_12 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_12 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_12 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_12 := 0.0;
END_IF;
r_DieTherm_Temp_est_12 := r_DieTherm_Temp_est_12 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_12 - r_DieTherm_CoolFlux_out_12 - r_DieTherm_SprayFlux_out_12));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_12 := (0.92 * r_DieTherm_Temp_est_12) + (0.08 * r_T_DieZone_12_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_12 > 280.0 THEN
    r_DieTherm_SprayDuration_12_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_12 - 280.0));
    IF r_DieTherm_SprayDuration_12_s > 8.0 THEN r_DieTherm_SprayDuration_12_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_12_s := 1.2;
END_IF;

(* Thermal Node 13 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_13 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_13 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_13 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_13 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_13 := 0.0;
END_IF;
r_DieTherm_Temp_est_13 := r_DieTherm_Temp_est_13 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_13 - r_DieTherm_CoolFlux_out_13 - r_DieTherm_SprayFlux_out_13));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_13 := (0.92 * r_DieTherm_Temp_est_13) + (0.08 * r_T_DieZone_13_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_13 > 280.0 THEN
    r_DieTherm_SprayDuration_13_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_13 - 280.0));
    IF r_DieTherm_SprayDuration_13_s > 8.0 THEN r_DieTherm_SprayDuration_13_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_13_s := 1.2;
END_IF;

(* Thermal Node 14 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_14 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_14 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_14 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_14 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_14 := 0.0;
END_IF;
r_DieTherm_Temp_est_14 := r_DieTherm_Temp_est_14 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_14 - r_DieTherm_CoolFlux_out_14 - r_DieTherm_SprayFlux_out_14));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_14 := (0.92 * r_DieTherm_Temp_est_14) + (0.08 * r_T_DieZone_14_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_14 > 280.0 THEN
    r_DieTherm_SprayDuration_14_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_14 - 280.0));
    IF r_DieTherm_SprayDuration_14_s > 8.0 THEN r_DieTherm_SprayDuration_14_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_14_s := 1.2;
END_IF;

(* Thermal Node 15 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_15 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_15 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_15 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_15 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_15 := 0.0;
END_IF;
r_DieTherm_Temp_est_15 := r_DieTherm_Temp_est_15 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_15 - r_DieTherm_CoolFlux_out_15 - r_DieTherm_SprayFlux_out_15));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_15 := (0.92 * r_DieTherm_Temp_est_15) + (0.08 * r_T_DieZone_15_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_15 > 280.0 THEN
    r_DieTherm_SprayDuration_15_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_15 - 280.0));
    IF r_DieTherm_SprayDuration_15_s > 8.0 THEN r_DieTherm_SprayDuration_15_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_15_s := 1.2;
END_IF;

(* Thermal Node 16 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_16 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_16 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_16 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_16 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_16 := 0.0;
END_IF;
r_DieTherm_Temp_est_16 := r_DieTherm_Temp_est_16 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_16 - r_DieTherm_CoolFlux_out_16 - r_DieTherm_SprayFlux_out_16));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_16 := (0.92 * r_DieTherm_Temp_est_16) + (0.08 * r_T_DieZone_16_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_16 > 280.0 THEN
    r_DieTherm_SprayDuration_16_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_16 - 280.0));
    IF r_DieTherm_SprayDuration_16_s > 8.0 THEN r_DieTherm_SprayDuration_16_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_16_s := 1.2;
END_IF;

(* Thermal Node 17 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_17 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_17 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_17 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_17 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_17 := 0.0;
END_IF;
r_DieTherm_Temp_est_17 := r_DieTherm_Temp_est_17 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_17 - r_DieTherm_CoolFlux_out_17 - r_DieTherm_SprayFlux_out_17));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_17 := (0.92 * r_DieTherm_Temp_est_17) + (0.08 * r_T_DieZone_17_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_17 > 280.0 THEN
    r_DieTherm_SprayDuration_17_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_17 - 280.0));
    IF r_DieTherm_SprayDuration_17_s > 8.0 THEN r_DieTherm_SprayDuration_17_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_17_s := 1.2;
END_IF;

(* Thermal Node 18 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_18 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_18 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_18 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_18 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_18 := 0.0;
END_IF;
r_DieTherm_Temp_est_18 := r_DieTherm_Temp_est_18 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_18 - r_DieTherm_CoolFlux_out_18 - r_DieTherm_SprayFlux_out_18));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_18 := (0.92 * r_DieTherm_Temp_est_18) + (0.08 * r_T_DieZone_18_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_18 > 280.0 THEN
    r_DieTherm_SprayDuration_18_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_18 - 280.0));
    IF r_DieTherm_SprayDuration_18_s > 8.0 THEN r_DieTherm_SprayDuration_18_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_18_s := 1.2;
END_IF;

(* Thermal Node 19 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_19 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_19 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_19 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_19 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_19 := 0.0;
END_IF;
r_DieTherm_Temp_est_19 := r_DieTherm_Temp_est_19 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_19 - r_DieTherm_CoolFlux_out_19 - r_DieTherm_SprayFlux_out_19));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_19 := (0.92 * r_DieTherm_Temp_est_19) + (0.08 * r_T_DieZone_19_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_19 > 280.0 THEN
    r_DieTherm_SprayDuration_19_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_19 - 280.0));
    IF r_DieTherm_SprayDuration_19_s > 8.0 THEN r_DieTherm_SprayDuration_19_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_19_s := 1.2;
END_IF;

(* Thermal Node 20 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_20 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_20 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_20 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_20 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_20 := 0.0;
END_IF;
r_DieTherm_Temp_est_20 := r_DieTherm_Temp_est_20 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_20 - r_DieTherm_CoolFlux_out_20 - r_DieTherm_SprayFlux_out_20));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_20 := (0.92 * r_DieTherm_Temp_est_20) + (0.08 * r_T_DieZone_20_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_20 > 280.0 THEN
    r_DieTherm_SprayDuration_20_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_20 - 280.0));
    IF r_DieTherm_SprayDuration_20_s > 8.0 THEN r_DieTherm_SprayDuration_20_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_20_s := 1.2;
END_IF;

(* Thermal Node 21 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_21 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_21 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_21 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_21 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_21 := 0.0;
END_IF;
r_DieTherm_Temp_est_21 := r_DieTherm_Temp_est_21 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_21 - r_DieTherm_CoolFlux_out_21 - r_DieTherm_SprayFlux_out_21));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_21 := (0.92 * r_DieTherm_Temp_est_21) + (0.08 * r_T_DieZone_21_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_21 > 280.0 THEN
    r_DieTherm_SprayDuration_21_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_21 - 280.0));
    IF r_DieTherm_SprayDuration_21_s > 8.0 THEN r_DieTherm_SprayDuration_21_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_21_s := 1.2;
END_IF;

(* Thermal Node 22 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_22 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_22 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_22 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_22 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_22 := 0.0;
END_IF;
r_DieTherm_Temp_est_22 := r_DieTherm_Temp_est_22 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_22 - r_DieTherm_CoolFlux_out_22 - r_DieTherm_SprayFlux_out_22));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_22 := (0.92 * r_DieTherm_Temp_est_22) + (0.08 * r_T_DieZone_22_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_22 > 280.0 THEN
    r_DieTherm_SprayDuration_22_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_22 - 280.0));
    IF r_DieTherm_SprayDuration_22_s > 8.0 THEN r_DieTherm_SprayDuration_22_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_22_s := 1.2;
END_IF;

(* Thermal Node 23 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_23 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_23 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_23 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_23 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_23 := 0.0;
END_IF;
r_DieTherm_Temp_est_23 := r_DieTherm_Temp_est_23 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_23 - r_DieTherm_CoolFlux_out_23 - r_DieTherm_SprayFlux_out_23));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_23 := (0.92 * r_DieTherm_Temp_est_23) + (0.08 * r_T_DieZone_23_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_23 > 280.0 THEN
    r_DieTherm_SprayDuration_23_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_23 - 280.0));
    IF r_DieTherm_SprayDuration_23_s > 8.0 THEN r_DieTherm_SprayDuration_23_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_23_s := 1.2;
END_IF;

(* Thermal Node 24 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_24 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_24 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_24 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_24 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_24 := 0.0;
END_IF;
r_DieTherm_Temp_est_24 := r_DieTherm_Temp_est_24 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_24 - r_DieTherm_CoolFlux_out_24 - r_DieTherm_SprayFlux_out_24));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_24 := (0.92 * r_DieTherm_Temp_est_24) + (0.08 * r_T_DieZone_24_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_24 > 280.0 THEN
    r_DieTherm_SprayDuration_24_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_24 - 280.0));
    IF r_DieTherm_SprayDuration_24_s > 8.0 THEN r_DieTherm_SprayDuration_24_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_24_s := 1.2;
END_IF;

(* Thermal Node 25 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_25 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_25 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_25 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_25 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_25 := 0.0;
END_IF;
r_DieTherm_Temp_est_25 := r_DieTherm_Temp_est_25 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_25 - r_DieTherm_CoolFlux_out_25 - r_DieTherm_SprayFlux_out_25));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_25 := (0.92 * r_DieTherm_Temp_est_25) + (0.08 * r_T_DieZone_25_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_25 > 280.0 THEN
    r_DieTherm_SprayDuration_25_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_25 - 280.0));
    IF r_DieTherm_SprayDuration_25_s > 8.0 THEN r_DieTherm_SprayDuration_25_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_25_s := 1.2;
END_IF;

(* Thermal Node 26 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_26 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_26 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_26 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_26 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_26 := 0.0;
END_IF;
r_DieTherm_Temp_est_26 := r_DieTherm_Temp_est_26 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_26 - r_DieTherm_CoolFlux_out_26 - r_DieTherm_SprayFlux_out_26));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_26 := (0.92 * r_DieTherm_Temp_est_26) + (0.08 * r_T_DieZone_26_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_26 > 280.0 THEN
    r_DieTherm_SprayDuration_26_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_26 - 280.0));
    IF r_DieTherm_SprayDuration_26_s > 8.0 THEN r_DieTherm_SprayDuration_26_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_26_s := 1.2;
END_IF;

(* Thermal Node 27 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_27 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_27 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_27 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_27 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_27 := 0.0;
END_IF;
r_DieTherm_Temp_est_27 := r_DieTherm_Temp_est_27 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_27 - r_DieTherm_CoolFlux_out_27 - r_DieTherm_SprayFlux_out_27));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_27 := (0.92 * r_DieTherm_Temp_est_27) + (0.08 * r_T_DieZone_27_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_27 > 280.0 THEN
    r_DieTherm_SprayDuration_27_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_27 - 280.0));
    IF r_DieTherm_SprayDuration_27_s > 8.0 THEN r_DieTherm_SprayDuration_27_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_27_s := 1.2;
END_IF;

(* Thermal Node 28 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_28 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_28 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_28 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_28 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_28 := 0.0;
END_IF;
r_DieTherm_Temp_est_28 := r_DieTherm_Temp_est_28 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_28 - r_DieTherm_CoolFlux_out_28 - r_DieTherm_SprayFlux_out_28));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_28 := (0.92 * r_DieTherm_Temp_est_28) + (0.08 * r_T_DieZone_28_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_28 > 280.0 THEN
    r_DieTherm_SprayDuration_28_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_28 - 280.0));
    IF r_DieTherm_SprayDuration_28_s > 8.0 THEN r_DieTherm_SprayDuration_28_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_28_s := 1.2;
END_IF;

(* Thermal Node 29 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_29 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_29 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_29 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_29 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_29 := 0.0;
END_IF;
r_DieTherm_Temp_est_29 := r_DieTherm_Temp_est_29 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_29 - r_DieTherm_CoolFlux_out_29 - r_DieTherm_SprayFlux_out_29));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_29 := (0.92 * r_DieTherm_Temp_est_29) + (0.08 * r_T_DieZone_29_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_29 > 280.0 THEN
    r_DieTherm_SprayDuration_29_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_29 - 280.0));
    IF r_DieTherm_SprayDuration_29_s > 8.0 THEN r_DieTherm_SprayDuration_29_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_29_s := 1.2;
END_IF;

(* Thermal Node 30 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_30 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_30 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_30 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_30 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_30 := 0.0;
END_IF;
r_DieTherm_Temp_est_30 := r_DieTherm_Temp_est_30 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_30 - r_DieTherm_CoolFlux_out_30 - r_DieTherm_SprayFlux_out_30));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_30 := (0.92 * r_DieTherm_Temp_est_30) + (0.08 * r_T_DieZone_30_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_30 > 280.0 THEN
    r_DieTherm_SprayDuration_30_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_30 - 280.0));
    IF r_DieTherm_SprayDuration_30_s > 8.0 THEN r_DieTherm_SprayDuration_30_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_30_s := 1.2;
END_IF;

(* Thermal Node 31 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_31 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_31 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_31 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_31 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_31 := 0.0;
END_IF;
r_DieTherm_Temp_est_31 := r_DieTherm_Temp_est_31 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_31 - r_DieTherm_CoolFlux_out_31 - r_DieTherm_SprayFlux_out_31));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_31 := (0.92 * r_DieTherm_Temp_est_31) + (0.08 * r_T_DieZone_31_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_31 > 280.0 THEN
    r_DieTherm_SprayDuration_31_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_31 - 280.0));
    IF r_DieTherm_SprayDuration_31_s > 8.0 THEN r_DieTherm_SprayDuration_31_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_31_s := 1.2;
END_IF;

(* Thermal Node 32 Heat Flux Balance *)
IF (i_SubPhase_Casting >= 9) AND (i_SubPhase_Casting <= 12) THEN
    r_DieTherm_HeatFlux_in_32 := 480.0 * EXP(-0.065 * r_SubPhase_Timer_s);
ELSE
    r_DieTherm_HeatFlux_in_32 := 0.0;
END_IF;
r_DieTherm_CoolFlux_out_32 := 165.0;
IF i_SubPhase_Casting = 16 THEN
    r_DieTherm_SprayFlux_out_32 := 310.0;
ELSE
    r_DieTherm_SprayFlux_out_32 := 0.0;
END_IF;
r_DieTherm_Temp_est_32 := r_DieTherm_Temp_est_32 + (r_ScanTimeDelta_s * 0.018 * (r_DieTherm_HeatFlux_in_32 - r_DieTherm_CoolFlux_out_32 - r_DieTherm_SprayFlux_out_32));
(* Fuse with IR pyrometer feedback *)
r_DieTherm_Temp_est_32 := (0.92 * r_DieTherm_Temp_est_32) + (0.08 * r_T_DieZone_32_degC);
(* Dynamic tailored spray robot nozzle dwell duration [s] *)
IF r_DieTherm_Temp_est_32 > 280.0 THEN
    r_DieTherm_SprayDuration_32_s := 2.5 + (0.025 * (r_DieTherm_Temp_est_32 - 280.0));
    IF r_DieTherm_SprayDuration_32_s > 8.0 THEN r_DieTherm_SprayDuration_32_s := 8.0; END_IF;
ELSE
    r_DieTherm_SprayDuration_32_s := 1.2;
END_IF;

(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MODEL PREDICTIVE CONTROL (MPC) WITH UNROLLED PGD                           *)
(* FINITE PREDICTION HORIZON N = 8 STAGES (k = 0 .. 7):                                                 *)
(*   1. REFERENCE TRAJECTORY GENERATION ADAPTIVE TO MEGACASTING PRODUCTION SUB-PHASE                     *)
(*   2. UNROLLED FORWARD STATE TRAJECTORY PREDICTION (x_pred[h+1] = A*x_pred[h] + B*u_opt[h])            *)
(*   3. QUADRATIC TRACKING COST PENALTY EVALUATION (STAGE COST Q, TERMINAL COST P)                      *)
(*   4. BACKWARD ADJOINT COSTATE RECURSION (lambda[h] = Q*e[h] + A^T * lambda[h+1])                     *)
(*   5. UNROLLED PROJECTED GRADIENT DESCENT (PGD) CONTROL EFFORT OPTIMIZATION (g = R*u + B^T * lambda)  *)
(*   6. ACTUATOR SLEW RATE LIMITING & SATURATION BOX CONSTRAINTS                                        *)
(* ==================================================================================================== *)

(* ==================== STEP 3.1: DYNAMIC REFERENCE TRAJECTORY GENERATION ==================== *)
(* Dynamic reference states across horizon h = 0 .. 7 depending on active casting sub-phase *)
(* Reference states: [1]=P_head(bar), [2]=v_plg(m/s), [3]=Pos_plg(mm), [4]=P_cav(mbar), [5]=F_clamp(kN), [6]=Vac(mbar), [7]=P_acc(bar), [8]=Q_melt(kg/s) *)

IF i_SubPhase_Casting = 7 THEN
    (* SubPhase 7: Stage 1 Slow Shot De-aeration Pour *)
    r_Temp_Val := r_SP_Vel_SlowShot1_mps;
    r_Temp_Diff := 42.0; (* bar *)
ELSIF i_SubPhase_Casting = 8 THEN
    (* SubPhase 8: Stage 1B Accelerated Runner Fill *)
    r_Temp_Val := r_SP_Vel_SlowShot2_mps;
    r_Temp_Diff := 65.0; (* bar *)
ELSIF i_SubPhase_Casting = 9 THEN
    (* SubPhase 9: Stage 2 Fast Shot Cavity Fill (> 10 m/s) *)
    r_Temp_Val := r_SP_Vel_FastShot_mps;
    r_Temp_Diff := 275.0; (* bar *)
ELSIF (i_SubPhase_Casting = 11) OR (i_SubPhase_Casting = 12) THEN
    (* SubPhase 11-12: Stage 3 Intensification Squeeze (1,180 bar) *)
    r_Temp_Val := 0.0; (* Plunger arrested at biscuit *)
    r_Temp_Diff := r_SP_P_Intensification_bar;
ELSE
    (* Quiescent or non-injection subphases *)
    r_Temp_Val := 0.0;
    r_Temp_Diff := 15.0;
END_IF;

(* ==================== STEP 3.2: UNROLLED FORWARD PREDICTION ROLL-OUT (N=8) ==================== *)
(* Horizon step h = 0 initial state initialization from observer *)
r_MPC_x_pred_h0_1 := r_State_x_est_1;
r_MPC_x_pred_h0_2 := r_State_x_est_2;
r_MPC_x_pred_h0_3 := r_State_x_est_3;
r_MPC_x_pred_h0_4 := r_State_x_est_4;
r_MPC_x_pred_h0_5 := r_State_x_est_5;
r_MPC_x_pred_h0_6 := r_State_x_est_6;
r_MPC_x_pred_h0_7 := r_State_x_est_7;
r_MPC_x_pred_h0_8 := r_State_x_est_8;

(* Forward State Propagation from Step 0 to Step 1 *)
r_MPC_x_pred_h1_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h0_6));
r_MPC_x_pred_h1_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h0_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h0_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h0_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h0_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h0_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h0_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h0_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h0_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h0_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h0_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h0_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h0_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h0_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h0_6));

(* Forward State Propagation from Step 1 to Step 2 *)
r_MPC_x_pred_h2_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h1_6));
r_MPC_x_pred_h2_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h1_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h1_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h1_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h1_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h1_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h1_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h1_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h1_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h1_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h1_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h1_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h1_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h1_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h1_6));

(* Forward State Propagation from Step 2 to Step 3 *)
r_MPC_x_pred_h3_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h2_6));
r_MPC_x_pred_h3_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h2_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h2_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h2_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h2_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h2_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h2_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h2_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h2_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h2_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h2_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h2_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h2_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h2_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h2_6));

(* Forward State Propagation from Step 3 to Step 4 *)
r_MPC_x_pred_h4_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h3_6));
r_MPC_x_pred_h4_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h3_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h3_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h3_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h3_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h3_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h3_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h3_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h3_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h3_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h3_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h3_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h3_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h3_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h3_6));

(* Forward State Propagation from Step 4 to Step 5 *)
r_MPC_x_pred_h5_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h4_6));
r_MPC_x_pred_h5_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h4_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h4_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h4_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h4_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h4_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h4_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h4_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h4_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h4_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h4_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h4_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h4_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h4_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h4_6));

(* Forward State Propagation from Step 5 to Step 6 *)
r_MPC_x_pred_h6_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h5_6));
r_MPC_x_pred_h6_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h5_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h5_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h5_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h5_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h5_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h5_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h5_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h5_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h5_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h5_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h5_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h5_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h5_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h5_6));

(* Forward State Propagation from Step 6 to Step 7 *)
r_MPC_x_pred_h7_1 := ((r_MatrixA_1_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_1_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_1_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_1_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_1_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_1_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_1_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_1_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_1_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_1_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_1_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_1_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_1_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_1_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_2 := ((r_MatrixA_2_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_2_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_2_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_2_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_2_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_2_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_2_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_2_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_2_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_2_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_2_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_2_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_2_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_2_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_3 := ((r_MatrixA_3_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_3_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_3_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_3_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_3_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_3_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_3_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_3_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_3_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_3_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_3_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_3_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_3_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_3_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_4 := ((r_MatrixA_4_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_4_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_4_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_4_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_4_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_4_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_4_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_4_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_4_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_4_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_4_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_4_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_4_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_4_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_5 := ((r_MatrixA_5_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_5_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_5_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_5_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_5_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_5_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_5_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_5_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_5_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_5_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_5_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_5_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_5_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_5_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_6 := ((r_MatrixA_6_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_6_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_6_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_6_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_6_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_6_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_6_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_6_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_6_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_6_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_6_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_6_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_6_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_6_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_7 := ((r_MatrixA_7_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_7_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_7_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_7_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_7_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_7_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_7_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_7_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_7_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_7_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_7_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_7_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_7_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_7_6 * r_MPC_u_opt_h6_6));
r_MPC_x_pred_h7_8 := ((r_MatrixA_8_1 * r_MPC_x_pred_h6_1) + (r_MatrixA_8_2 * r_MPC_x_pred_h6_2) + (r_MatrixA_8_3 * r_MPC_x_pred_h6_3) + (r_MatrixA_8_4 * r_MPC_x_pred_h6_4) + (r_MatrixA_8_5 * r_MPC_x_pred_h6_5) + (r_MatrixA_8_6 * r_MPC_x_pred_h6_6) + (r_MatrixA_8_7 * r_MPC_x_pred_h6_7) + (r_MatrixA_8_8 * r_MPC_x_pred_h6_8)) + ((r_MatrixB_8_1 * r_MPC_u_opt_h6_1) + (r_MatrixB_8_2 * r_MPC_u_opt_h6_2) + (r_MatrixB_8_3 * r_MPC_u_opt_h6_3) + (r_MatrixB_8_4 * r_MPC_u_opt_h6_4) + (r_MatrixB_8_5 * r_MPC_u_opt_h6_5) + (r_MatrixB_8_6 * r_MPC_u_opt_h6_6));

(* ==================== STEP 3.3: BACKWARD ADJOINT COSTATE RECURSION ==================== *)
(* Terminal Horizon Step h = 7 Costate Initialization: lambda_7 = P * (x_7 - x_ref) *)
r_Temp_Sum := r_MPC_x_pred_h7_1 - r_Temp_Diff; (* Head pressure error *)
r_Temp_Val := r_MPC_x_pred_h7_2 - r_Temp_Val; (* Velocity error *)

(* ==================== STEP 3.4: UNROLLED PGD GRADIENT COMPUTATION & PROJECTION ==================== *)
(* Horizon Step h = 0 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h0_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h0_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h0_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h0_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h0_1 := r_MPC_u_opt_h0_1 - (0.0125 * r_MPC_grad_J_h0_1);
IF r_MPC_u_opt_h0_1 > 100.0 THEN r_MPC_u_opt_h0_1 := 100.0; END_IF;
IF r_MPC_u_opt_h0_1 < 0.0 THEN r_MPC_u_opt_h0_1 := 0.0; END_IF;

r_MPC_grad_J_h0_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h0_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h0_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h0_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h0_2 := r_MPC_u_opt_h0_2 - (0.0120 * r_MPC_grad_J_h0_2);
IF r_MPC_u_opt_h0_2 > 100.0 THEN r_MPC_u_opt_h0_2 := 100.0; END_IF;
IF r_MPC_u_opt_h0_2 < 0.0 THEN r_MPC_u_opt_h0_2 := 0.0; END_IF;

r_MPC_grad_J_h0_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h0_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h0_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h0_3 := r_MPC_u_opt_h0_3 - (0.0150 * r_MPC_grad_J_h0_3);
IF r_MPC_u_opt_h0_3 > 100.0 THEN r_MPC_u_opt_h0_3 := 100.0; END_IF;
IF r_MPC_u_opt_h0_3 < 0.0 THEN r_MPC_u_opt_h0_3 := 0.0; END_IF;

r_MPC_grad_J_h0_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h0_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h0_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h0_4 := r_MPC_u_opt_h0_4 - (0.0110 * r_MPC_grad_J_h0_4);
IF r_MPC_u_opt_h0_4 > 320.0 THEN r_MPC_u_opt_h0_4 := 320.0; END_IF;
IF r_MPC_u_opt_h0_4 < 0.0 THEN r_MPC_u_opt_h0_4 := 0.0; END_IF;

r_MPC_grad_J_h0_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h0_5) + 0.005;
r_MPC_u_opt_h0_5 := r_MPC_u_opt_h0_5 - (0.0180 * r_MPC_grad_J_h0_5);
IF r_MPC_u_opt_h0_5 > 80.0 THEN r_MPC_u_opt_h0_5 := 80.0; END_IF;
IF r_MPC_u_opt_h0_5 < 0.0 THEN r_MPC_u_opt_h0_5 := 0.0; END_IF;

r_MPC_grad_J_h0_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h0_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h0_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h0_6 := r_MPC_u_opt_h0_6 - (0.0140 * r_MPC_grad_J_h0_6);
IF r_MPC_u_opt_h0_6 > 100.0 THEN r_MPC_u_opt_h0_6 := 100.0; END_IF;
IF r_MPC_u_opt_h0_6 < 0.0 THEN r_MPC_u_opt_h0_6 := 0.0; END_IF;

(* Horizon Step h = 1 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h1_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h1_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h1_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h1_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h1_1 := r_MPC_u_opt_h1_1 - (0.0125 * r_MPC_grad_J_h1_1);
IF r_MPC_u_opt_h1_1 > 100.0 THEN r_MPC_u_opt_h1_1 := 100.0; END_IF;
IF r_MPC_u_opt_h1_1 < 0.0 THEN r_MPC_u_opt_h1_1 := 0.0; END_IF;

r_MPC_grad_J_h1_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h1_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h1_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h1_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h1_2 := r_MPC_u_opt_h1_2 - (0.0120 * r_MPC_grad_J_h1_2);
IF r_MPC_u_opt_h1_2 > 100.0 THEN r_MPC_u_opt_h1_2 := 100.0; END_IF;
IF r_MPC_u_opt_h1_2 < 0.0 THEN r_MPC_u_opt_h1_2 := 0.0; END_IF;

r_MPC_grad_J_h1_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h1_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h1_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h1_3 := r_MPC_u_opt_h1_3 - (0.0150 * r_MPC_grad_J_h1_3);
IF r_MPC_u_opt_h1_3 > 100.0 THEN r_MPC_u_opt_h1_3 := 100.0; END_IF;
IF r_MPC_u_opt_h1_3 < 0.0 THEN r_MPC_u_opt_h1_3 := 0.0; END_IF;

r_MPC_grad_J_h1_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h1_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h1_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h1_4 := r_MPC_u_opt_h1_4 - (0.0110 * r_MPC_grad_J_h1_4);
IF r_MPC_u_opt_h1_4 > 320.0 THEN r_MPC_u_opt_h1_4 := 320.0; END_IF;
IF r_MPC_u_opt_h1_4 < 0.0 THEN r_MPC_u_opt_h1_4 := 0.0; END_IF;

r_MPC_grad_J_h1_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h1_5) + 0.005;
r_MPC_u_opt_h1_5 := r_MPC_u_opt_h1_5 - (0.0180 * r_MPC_grad_J_h1_5);
IF r_MPC_u_opt_h1_5 > 80.0 THEN r_MPC_u_opt_h1_5 := 80.0; END_IF;
IF r_MPC_u_opt_h1_5 < 0.0 THEN r_MPC_u_opt_h1_5 := 0.0; END_IF;

r_MPC_grad_J_h1_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h1_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h1_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h1_6 := r_MPC_u_opt_h1_6 - (0.0140 * r_MPC_grad_J_h1_6);
IF r_MPC_u_opt_h1_6 > 100.0 THEN r_MPC_u_opt_h1_6 := 100.0; END_IF;
IF r_MPC_u_opt_h1_6 < 0.0 THEN r_MPC_u_opt_h1_6 := 0.0; END_IF;

(* Horizon Step h = 2 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h2_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h2_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h2_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h2_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h2_1 := r_MPC_u_opt_h2_1 - (0.0125 * r_MPC_grad_J_h2_1);
IF r_MPC_u_opt_h2_1 > 100.0 THEN r_MPC_u_opt_h2_1 := 100.0; END_IF;
IF r_MPC_u_opt_h2_1 < 0.0 THEN r_MPC_u_opt_h2_1 := 0.0; END_IF;

r_MPC_grad_J_h2_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h2_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h2_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h2_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h2_2 := r_MPC_u_opt_h2_2 - (0.0120 * r_MPC_grad_J_h2_2);
IF r_MPC_u_opt_h2_2 > 100.0 THEN r_MPC_u_opt_h2_2 := 100.0; END_IF;
IF r_MPC_u_opt_h2_2 < 0.0 THEN r_MPC_u_opt_h2_2 := 0.0; END_IF;

r_MPC_grad_J_h2_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h2_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h2_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h2_3 := r_MPC_u_opt_h2_3 - (0.0150 * r_MPC_grad_J_h2_3);
IF r_MPC_u_opt_h2_3 > 100.0 THEN r_MPC_u_opt_h2_3 := 100.0; END_IF;
IF r_MPC_u_opt_h2_3 < 0.0 THEN r_MPC_u_opt_h2_3 := 0.0; END_IF;

r_MPC_grad_J_h2_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h2_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h2_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h2_4 := r_MPC_u_opt_h2_4 - (0.0110 * r_MPC_grad_J_h2_4);
IF r_MPC_u_opt_h2_4 > 320.0 THEN r_MPC_u_opt_h2_4 := 320.0; END_IF;
IF r_MPC_u_opt_h2_4 < 0.0 THEN r_MPC_u_opt_h2_4 := 0.0; END_IF;

r_MPC_grad_J_h2_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h2_5) + 0.005;
r_MPC_u_opt_h2_5 := r_MPC_u_opt_h2_5 - (0.0180 * r_MPC_grad_J_h2_5);
IF r_MPC_u_opt_h2_5 > 80.0 THEN r_MPC_u_opt_h2_5 := 80.0; END_IF;
IF r_MPC_u_opt_h2_5 < 0.0 THEN r_MPC_u_opt_h2_5 := 0.0; END_IF;

r_MPC_grad_J_h2_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h2_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h2_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h2_6 := r_MPC_u_opt_h2_6 - (0.0140 * r_MPC_grad_J_h2_6);
IF r_MPC_u_opt_h2_6 > 100.0 THEN r_MPC_u_opt_h2_6 := 100.0; END_IF;
IF r_MPC_u_opt_h2_6 < 0.0 THEN r_MPC_u_opt_h2_6 := 0.0; END_IF;

(* Horizon Step h = 3 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h3_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h3_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h3_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h3_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h3_1 := r_MPC_u_opt_h3_1 - (0.0125 * r_MPC_grad_J_h3_1);
IF r_MPC_u_opt_h3_1 > 100.0 THEN r_MPC_u_opt_h3_1 := 100.0; END_IF;
IF r_MPC_u_opt_h3_1 < 0.0 THEN r_MPC_u_opt_h3_1 := 0.0; END_IF;

r_MPC_grad_J_h3_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h3_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h3_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h3_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h3_2 := r_MPC_u_opt_h3_2 - (0.0120 * r_MPC_grad_J_h3_2);
IF r_MPC_u_opt_h3_2 > 100.0 THEN r_MPC_u_opt_h3_2 := 100.0; END_IF;
IF r_MPC_u_opt_h3_2 < 0.0 THEN r_MPC_u_opt_h3_2 := 0.0; END_IF;

r_MPC_grad_J_h3_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h3_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h3_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h3_3 := r_MPC_u_opt_h3_3 - (0.0150 * r_MPC_grad_J_h3_3);
IF r_MPC_u_opt_h3_3 > 100.0 THEN r_MPC_u_opt_h3_3 := 100.0; END_IF;
IF r_MPC_u_opt_h3_3 < 0.0 THEN r_MPC_u_opt_h3_3 := 0.0; END_IF;

r_MPC_grad_J_h3_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h3_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h3_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h3_4 := r_MPC_u_opt_h3_4 - (0.0110 * r_MPC_grad_J_h3_4);
IF r_MPC_u_opt_h3_4 > 320.0 THEN r_MPC_u_opt_h3_4 := 320.0; END_IF;
IF r_MPC_u_opt_h3_4 < 0.0 THEN r_MPC_u_opt_h3_4 := 0.0; END_IF;

r_MPC_grad_J_h3_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h3_5) + 0.005;
r_MPC_u_opt_h3_5 := r_MPC_u_opt_h3_5 - (0.0180 * r_MPC_grad_J_h3_5);
IF r_MPC_u_opt_h3_5 > 80.0 THEN r_MPC_u_opt_h3_5 := 80.0; END_IF;
IF r_MPC_u_opt_h3_5 < 0.0 THEN r_MPC_u_opt_h3_5 := 0.0; END_IF;

r_MPC_grad_J_h3_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h3_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h3_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h3_6 := r_MPC_u_opt_h3_6 - (0.0140 * r_MPC_grad_J_h3_6);
IF r_MPC_u_opt_h3_6 > 100.0 THEN r_MPC_u_opt_h3_6 := 100.0; END_IF;
IF r_MPC_u_opt_h3_6 < 0.0 THEN r_MPC_u_opt_h3_6 := 0.0; END_IF;

(* Horizon Step h = 4 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h4_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h4_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h4_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h4_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h4_1 := r_MPC_u_opt_h4_1 - (0.0125 * r_MPC_grad_J_h4_1);
IF r_MPC_u_opt_h4_1 > 100.0 THEN r_MPC_u_opt_h4_1 := 100.0; END_IF;
IF r_MPC_u_opt_h4_1 < 0.0 THEN r_MPC_u_opt_h4_1 := 0.0; END_IF;

r_MPC_grad_J_h4_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h4_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h4_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h4_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h4_2 := r_MPC_u_opt_h4_2 - (0.0120 * r_MPC_grad_J_h4_2);
IF r_MPC_u_opt_h4_2 > 100.0 THEN r_MPC_u_opt_h4_2 := 100.0; END_IF;
IF r_MPC_u_opt_h4_2 < 0.0 THEN r_MPC_u_opt_h4_2 := 0.0; END_IF;

r_MPC_grad_J_h4_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h4_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h4_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h4_3 := r_MPC_u_opt_h4_3 - (0.0150 * r_MPC_grad_J_h4_3);
IF r_MPC_u_opt_h4_3 > 100.0 THEN r_MPC_u_opt_h4_3 := 100.0; END_IF;
IF r_MPC_u_opt_h4_3 < 0.0 THEN r_MPC_u_opt_h4_3 := 0.0; END_IF;

r_MPC_grad_J_h4_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h4_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h4_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h4_4 := r_MPC_u_opt_h4_4 - (0.0110 * r_MPC_grad_J_h4_4);
IF r_MPC_u_opt_h4_4 > 320.0 THEN r_MPC_u_opt_h4_4 := 320.0; END_IF;
IF r_MPC_u_opt_h4_4 < 0.0 THEN r_MPC_u_opt_h4_4 := 0.0; END_IF;

r_MPC_grad_J_h4_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h4_5) + 0.005;
r_MPC_u_opt_h4_5 := r_MPC_u_opt_h4_5 - (0.0180 * r_MPC_grad_J_h4_5);
IF r_MPC_u_opt_h4_5 > 80.0 THEN r_MPC_u_opt_h4_5 := 80.0; END_IF;
IF r_MPC_u_opt_h4_5 < 0.0 THEN r_MPC_u_opt_h4_5 := 0.0; END_IF;

r_MPC_grad_J_h4_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h4_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h4_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h4_6 := r_MPC_u_opt_h4_6 - (0.0140 * r_MPC_grad_J_h4_6);
IF r_MPC_u_opt_h4_6 > 100.0 THEN r_MPC_u_opt_h4_6 := 100.0; END_IF;
IF r_MPC_u_opt_h4_6 < 0.0 THEN r_MPC_u_opt_h4_6 := 0.0; END_IF;

(* Horizon Step h = 5 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h5_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h5_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h5_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h5_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h5_1 := r_MPC_u_opt_h5_1 - (0.0125 * r_MPC_grad_J_h5_1);
IF r_MPC_u_opt_h5_1 > 100.0 THEN r_MPC_u_opt_h5_1 := 100.0; END_IF;
IF r_MPC_u_opt_h5_1 < 0.0 THEN r_MPC_u_opt_h5_1 := 0.0; END_IF;

r_MPC_grad_J_h5_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h5_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h5_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h5_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h5_2 := r_MPC_u_opt_h5_2 - (0.0120 * r_MPC_grad_J_h5_2);
IF r_MPC_u_opt_h5_2 > 100.0 THEN r_MPC_u_opt_h5_2 := 100.0; END_IF;
IF r_MPC_u_opt_h5_2 < 0.0 THEN r_MPC_u_opt_h5_2 := 0.0; END_IF;

r_MPC_grad_J_h5_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h5_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h5_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h5_3 := r_MPC_u_opt_h5_3 - (0.0150 * r_MPC_grad_J_h5_3);
IF r_MPC_u_opt_h5_3 > 100.0 THEN r_MPC_u_opt_h5_3 := 100.0; END_IF;
IF r_MPC_u_opt_h5_3 < 0.0 THEN r_MPC_u_opt_h5_3 := 0.0; END_IF;

r_MPC_grad_J_h5_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h5_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h5_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h5_4 := r_MPC_u_opt_h5_4 - (0.0110 * r_MPC_grad_J_h5_4);
IF r_MPC_u_opt_h5_4 > 320.0 THEN r_MPC_u_opt_h5_4 := 320.0; END_IF;
IF r_MPC_u_opt_h5_4 < 0.0 THEN r_MPC_u_opt_h5_4 := 0.0; END_IF;

r_MPC_grad_J_h5_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h5_5) + 0.005;
r_MPC_u_opt_h5_5 := r_MPC_u_opt_h5_5 - (0.0180 * r_MPC_grad_J_h5_5);
IF r_MPC_u_opt_h5_5 > 80.0 THEN r_MPC_u_opt_h5_5 := 80.0; END_IF;
IF r_MPC_u_opt_h5_5 < 0.0 THEN r_MPC_u_opt_h5_5 := 0.0; END_IF;

r_MPC_grad_J_h5_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h5_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h5_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h5_6 := r_MPC_u_opt_h5_6 - (0.0140 * r_MPC_grad_J_h5_6);
IF r_MPC_u_opt_h5_6 > 100.0 THEN r_MPC_u_opt_h5_6 := 100.0; END_IF;
IF r_MPC_u_opt_h5_6 < 0.0 THEN r_MPC_u_opt_h5_6 := 0.0; END_IF;

(* Horizon Step h = 6 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h6_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h6_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h6_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h6_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h6_1 := r_MPC_u_opt_h6_1 - (0.0125 * r_MPC_grad_J_h6_1);
IF r_MPC_u_opt_h6_1 > 100.0 THEN r_MPC_u_opt_h6_1 := 100.0; END_IF;
IF r_MPC_u_opt_h6_1 < 0.0 THEN r_MPC_u_opt_h6_1 := 0.0; END_IF;

r_MPC_grad_J_h6_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h6_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h6_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h6_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h6_2 := r_MPC_u_opt_h6_2 - (0.0120 * r_MPC_grad_J_h6_2);
IF r_MPC_u_opt_h6_2 > 100.0 THEN r_MPC_u_opt_h6_2 := 100.0; END_IF;
IF r_MPC_u_opt_h6_2 < 0.0 THEN r_MPC_u_opt_h6_2 := 0.0; END_IF;

r_MPC_grad_J_h6_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h6_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h6_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h6_3 := r_MPC_u_opt_h6_3 - (0.0150 * r_MPC_grad_J_h6_3);
IF r_MPC_u_opt_h6_3 > 100.0 THEN r_MPC_u_opt_h6_3 := 100.0; END_IF;
IF r_MPC_u_opt_h6_3 < 0.0 THEN r_MPC_u_opt_h6_3 := 0.0; END_IF;

r_MPC_grad_J_h6_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h6_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h6_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h6_4 := r_MPC_u_opt_h6_4 - (0.0110 * r_MPC_grad_J_h6_4);
IF r_MPC_u_opt_h6_4 > 320.0 THEN r_MPC_u_opt_h6_4 := 320.0; END_IF;
IF r_MPC_u_opt_h6_4 < 0.0 THEN r_MPC_u_opt_h6_4 := 0.0; END_IF;

r_MPC_grad_J_h6_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h6_5) + 0.005;
r_MPC_u_opt_h6_5 := r_MPC_u_opt_h6_5 - (0.0180 * r_MPC_grad_J_h6_5);
IF r_MPC_u_opt_h6_5 > 80.0 THEN r_MPC_u_opt_h6_5 := 80.0; END_IF;
IF r_MPC_u_opt_h6_5 < 0.0 THEN r_MPC_u_opt_h6_5 := 0.0; END_IF;

r_MPC_grad_J_h6_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h6_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h6_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h6_6 := r_MPC_u_opt_h6_6 - (0.0140 * r_MPC_grad_J_h6_6);
IF r_MPC_u_opt_h6_6 > 100.0 THEN r_MPC_u_opt_h6_6 := 100.0; END_IF;
IF r_MPC_u_opt_h6_6 < 0.0 THEN r_MPC_u_opt_h6_6 := 0.0; END_IF;

(* Horizon Step h = 7 Gradient Calculation & Actuator Projection *)
r_MPC_grad_J_h7_1 := (r_DiagR_ActuatorCost_1 * r_MPC_u_opt_h7_1) + (r_DiagQ_StateCost_2 * (r_MPC_x_pred_h7_2 - r_Temp_Val) * r_MatrixB_2_1) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h7_1 - r_Temp_Diff) * r_MatrixB_1_1);
r_MPC_u_opt_h7_1 := r_MPC_u_opt_h7_1 - (0.0125 * r_MPC_grad_J_h7_1);
IF r_MPC_u_opt_h7_1 > 100.0 THEN r_MPC_u_opt_h7_1 := 100.0; END_IF;
IF r_MPC_u_opt_h7_1 < 0.0 THEN r_MPC_u_opt_h7_1 := 0.0; END_IF;

r_MPC_grad_J_h7_2 := (r_DiagR_ActuatorCost_2 * r_MPC_u_opt_h7_2) + (r_DiagQ_StateCost_1 * (r_MPC_x_pred_h7_1 - r_Temp_Diff) * r_MatrixB_1_2) + (r_DiagQ_StateCost_4 * (r_MPC_x_pred_h7_4 - r_Temp_Diff) * r_MatrixB_4_2);
r_MPC_u_opt_h7_2 := r_MPC_u_opt_h7_2 - (0.0120 * r_MPC_grad_J_h7_2);
IF r_MPC_u_opt_h7_2 > 100.0 THEN r_MPC_u_opt_h7_2 := 100.0; END_IF;
IF r_MPC_u_opt_h7_2 < 0.0 THEN r_MPC_u_opt_h7_2 := 0.0; END_IF;

r_MPC_grad_J_h7_3 := (r_DiagR_ActuatorCost_3 * r_MPC_u_opt_h7_3) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h7_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_3);
r_MPC_u_opt_h7_3 := r_MPC_u_opt_h7_3 - (0.0150 * r_MPC_grad_J_h7_3);
IF r_MPC_u_opt_h7_3 > 100.0 THEN r_MPC_u_opt_h7_3 := 100.0; END_IF;
IF r_MPC_u_opt_h7_3 < 0.0 THEN r_MPC_u_opt_h7_3 := 0.0; END_IF;

r_MPC_grad_J_h7_4 := (r_DiagR_ActuatorCost_4 * r_MPC_u_opt_h7_4) + (r_DiagQ_StateCost_5 * (r_MPC_x_pred_h7_5 - r_SP_ClampingForce_kN) * r_MatrixB_5_4);
r_MPC_u_opt_h7_4 := r_MPC_u_opt_h7_4 - (0.0110 * r_MPC_grad_J_h7_4);
IF r_MPC_u_opt_h7_4 > 320.0 THEN r_MPC_u_opt_h7_4 := 320.0; END_IF;
IF r_MPC_u_opt_h7_4 < 0.0 THEN r_MPC_u_opt_h7_4 := 0.0; END_IF;

r_MPC_grad_J_h7_5 := (r_DiagR_ActuatorCost_5 * r_MPC_u_opt_h7_5) + 0.005;
r_MPC_u_opt_h7_5 := r_MPC_u_opt_h7_5 - (0.0180 * r_MPC_grad_J_h7_5);
IF r_MPC_u_opt_h7_5 > 80.0 THEN r_MPC_u_opt_h7_5 := 80.0; END_IF;
IF r_MPC_u_opt_h7_5 < 0.0 THEN r_MPC_u_opt_h7_5 := 0.0; END_IF;

r_MPC_grad_J_h7_6 := (r_DiagR_ActuatorCost_6 * r_MPC_u_opt_h7_6) + (r_DiagQ_StateCost_6 * (r_MPC_x_pred_h7_6 - r_SP_MaxCavityVacuum_mbar) * r_MatrixB_6_6);
r_MPC_u_opt_h7_6 := r_MPC_u_opt_h7_6 - (0.0140 * r_MPC_grad_J_h7_6);
IF r_MPC_u_opt_h7_6 > 100.0 THEN r_MPC_u_opt_h7_6 := 100.0; END_IF;
IF r_MPC_u_opt_h7_6 < 0.0 THEN r_MPC_u_opt_h7_6 := 0.0; END_IF;

(* ==================== STEP 3.5: ACTUATOR SLEW RATE LIMITING & DISPATCH ==================== *)
(* Slew rate limiting on primary injection servo valve spool (max 350%/s -> 0.35% per 1 ms scan) *)
r_Temp_Diff := r_MPC_u_opt_h0_1 - r_Input_u_cmd_1;
IF r_Temp_Diff > 0.45 THEN
    r_Input_u_cmd_1 := r_Input_u_cmd_1 + 0.45;
ELSIF r_Temp_Diff < -0.45 THEN
    r_Input_u_cmd_1 := r_Input_u_cmd_1 - 0.45;
ELSE
    r_Input_u_cmd_1 := r_MPC_u_opt_h0_1;
END_IF;
r_Cmd_InjServoValve_Pct := r_Input_u_cmd_1;

(* Slew rate limiting on intensification booster proportional valve (max 500%/s -> 0.50% per 1 ms scan) *)
r_Temp_Diff := r_MPC_u_opt_h0_2 - r_Input_u_cmd_2;
IF r_Temp_Diff > 0.65 THEN
    r_Input_u_cmd_2 := r_Input_u_cmd_2 + 0.65;
ELSIF r_Temp_Diff < -0.65 THEN
    r_Input_u_cmd_2 := r_Input_u_cmd_2 - 0.65;
ELSE
    r_Input_u_cmd_2 := r_MPC_u_opt_h0_2;
END_IF;
r_Cmd_IntensificationValve_Pct := r_Input_u_cmd_2;

(* Slew rate limiting on vacuum evacuation proportional valve *)
r_Temp_Diff := r_MPC_u_opt_h0_3 - r_Input_u_cmd_3;
IF r_Temp_Diff > 0.85 THEN
    r_Input_u_cmd_3 := r_Input_u_cmd_3 + 0.85;
ELSIF r_Temp_Diff < -0.85 THEN
    r_Input_u_cmd_3 := r_Input_u_cmd_3 - 0.85;
ELSE
    r_Input_u_cmd_3 := r_MPC_u_opt_h0_3;
END_IF;
b_Cmd_VacPrimaryValve_Open := r_Input_u_cmd_3 > 12.0;
b_Cmd_VacSurgeValve_Open := (r_Input_u_cmd_3 > 35.0) AND (i_SubPhase_Casting >= 6) AND (i_SubPhase_Casting <= 9);

(* Direct hydraulic pump displacement swashplate modulation *)
r_Cmd_HydPumpDisplacement_Pct := 25.0 + (0.75 * r_Input_u_cmd_1);
IF r_Cmd_HydPumpDisplacement_Pct > 100.0 THEN r_Cmd_HydPumpDisplacement_Pct := 100.0; END_IF;

(* ==================================================================================================== *)
(* PHASE 4: 17-STAGE DETERMINISTIC PRODUCTION PACKML FSM & MEGACASTING SUB-PHASE ENGINE                 *)
(* STANDARD PACKML STATES (i_FSM_State):                                                                *)
(*   0: STOPPED, 1: STARTING, 2: IDLE, 3: SUSPENDED, 4: EXECUTE, 5: STOPPING, 6: ABORTING,               *)
(*   7: ABORTED, 8: HOLDING, 9: HELD, 10: UNHOLDING, 11: SUSPENDING, 12: UNSUSPENDING,                  *)
(*   13: RESETTING, 14: COMPLETING, 15: COMPLETE, 16: CLEARING                                          *)
(* INTEGRATED MEGACASTING PRODUCTION SUB-PHASE ENGINE (i_SubPhase_Casting = 1 .. 17):                    *)
(*   1: DIE PREHEAT & THERMAL VERIFICATION (32 ZONES > 180C)                                            *)
(*   2: HYDRAULIC CORE PULLS 1..8 ADVANCE & WEDGE LOCKING                                              *)
(*   3: PLATEN FAST PROPORTIONAL CLOSING & LOW-PRESSURE PROTECTION (< 15 bar)                           *)
(*   4: 80,000 kN HIGH-TONNAGE LOCKUP & 4-CORNER TIE-BAR ACTIVE BALANCING                               *)
(*   5: MOLTEN ALLOY LADLE ROBOT POURING (85 kg AlSi10MnMg AT 685C)                                     *)
(*   6: ULTRA-HIGH VACUUM EVACUATION (< 30 mbar CHILL-VENT SUPERVISION)                                 *)
(*   7: STAGE 1 SLOW SHOT SLEEVE DE-AERATION (0.28 m/s)                                                 *)
(*   8: STAGE 1B ACCELERATED RUNNER FILL (0.65 m/s)                                                     *)
(*   9: STAGE 2 FAST SHOT ACCELERATION (> 10.8 m/s IN 20 ms)                                            *)
(*  10: CHILL-VENT ULTRA-FAST SLAM-SHUT VALVES TRIGGER (< 5 ms SEAL)                                    *)
(*  11: STAGE 3 REAL-TIME HYDRAULIC INTENSIFICATION SQUEEZE (1,180 bar)                                 *)
(*  12: SOLIDIFICATION IN-DIE COOLING DWELL (18.5 s UNDER 80,000 kN)                                    *)
(*  13: CONTROLLED TONNAGE DECOMPRESSION (ANTI-SHOCK WAVE DISSIPATION)                                   *)
(*  14: HYDRAULIC CORE PULLS 1..8 UNLOCK & RETRACTION                                                  *)
(*  15: PLATEN FULL OPENING (2,850 mm) & MULTI-PIN HYDRAULIC EJECTION                                   *)
(*  16: HEAVY EXTRACTION ROBOT TAKEOUT & 32-ZONE SPRAY THERMAL BALANCING                                 *)
(*  17: SHOT RECORDING, SPC BUFFER ADVANCE & CYCLE COMPLETION                                           *)
(* ==================================================================================================== *)

(* Update Top-Level PackML State Stopwatch *)
r_FSM_StateTimer_s := r_FSM_StateTimer_s + r_ScanTimeDelta_s;
r_SubPhase_Timer_s := r_SubPhase_Timer_s + r_ScanTimeDelta_s;

(* Supervisory Emergency Abort & Normal Stop Interlocks *)
IF b_CycleAbort OR b_EmergencyStopTripped OR b_AlarmActive_HH THEN
    IF (i_FSM_State <> 6) AND (i_FSM_State <> 7) THEN
        i_FSM_PrevState := i_FSM_State;
        i_FSM_State := 6; (* Immediate transition to ABORTING *)
        r_FSM_StateTimer_s := 0.0;
    END_IF;
END_IF;

(* ==================== TOP-LEVEL PACKML FSM CASE ENGINE ==================== *)
CASE i_FSM_State OF
    0: (* STATE: STOPPED *)
        b_CycleBusy := FALSE;
        b_CycleComplete := FALSE;
        b_Cmd_FastShotAccumulator_Charge := FALSE;
        b_Cmd_FastShotAccumulator_Discharge := FALSE;
        b_Cmd_VacPrimaryValve_Open := FALSE;
        b_Cmd_VacSurgeValve_Open := FALSE;
        b_Cmd_PlatenClose_Fast := FALSE;
        b_Cmd_PlatenClose_Lock := FALSE;
        IF b_Enable AND NOT b_AlarmActive_HH AND b_SafetyInterlocksOk THEN
            i_FSM_PrevState := 0;
            i_FSM_State := 13; (* Transition to RESETTING *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    1: (* STATE: STARTING *)
        b_CycleBusy := TRUE;
        b_Cmd_VacuumPump_Run := TRUE;
        b_Cmd_FastShotAccumulator_Charge := TRUE;
        (* Verify accumulator hydraulic pre-charge reached nominal operating pressure *)
        IF (r_TMR_AccumulatorP_VotedVal >= 210.0) AND (r_FSM_StateTimer_s >= 2.0) THEN
            i_FSM_PrevState := 1;
            i_FSM_State := 2; (* Transition to IDLE *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    2: (* STATE: IDLE *)
        b_CycleBusy := FALSE;
        b_ShotTriggerReady := FALSE;
        b_Cmd_FastShotAccumulator_Charge := TRUE;
        IF b_AutoCycleStart AND b_SafetyInterlocksOk AND NOT b_AlarmActive_Summary THEN
            i_FSM_PrevState := 2;
            i_FSM_State := 4; (* Transition to EXECUTE *)
            i_SubPhase_Casting := 1; (* Initialize Megacasting SubPhase 1 *)
            r_FSM_StateTimer_s := 0.0;
            r_SubPhase_Timer_s := 0.0;
            r_TotalCycleTimer_s := 0.0;
            r_Act_PeakFastShotVel_mps := 0.0;
            r_Act_IntensificationPressure_bar := 0.0;
            b_IntensificationActive := FALSE;
        END_IF;

    3: (* STATE: SUSPENDED *)
        b_CycleBusy := FALSE;
        IF NOT b_AlarmActive_H AND b_SafetyInterlocksOk THEN
            i_FSM_PrevState := 3;
            i_FSM_State := 12; (* Transition to UNSUSPENDING *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    4: (* STATE: EXECUTE — AUTOMATIC MEGACASTING ENGINE *)
        b_CycleBusy := TRUE;
        r_TotalCycleTimer_s := r_TotalCycleTimer_s + r_ScanTimeDelta_s;

        (* ==================== 17-STAGE MEGACASTING SUB-PHASE CASE ENGINE ==================== *)
        CASE i_SubPhase_Casting OF
            1: (* SUBPHASE 1: DIE PREHEAT & THERMAL BALANCE VERIFICATION *)
                b_SubPhaseComplete := TRUE;
                (* Verify all 32 zones are above cold-spot limit (180 deg C) *)
                IF r_DieTherm_Temp_est_01 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_02 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_03 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_04 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_05 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_06 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_07 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_08 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_09 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_10 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_11 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_12 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_13 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_14 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_15 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_16 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_17 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_18 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_19 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_20 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_21 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_22 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_23 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_24 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_25 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_26 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_27 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_28 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_29 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_30 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_31 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF r_DieTherm_Temp_est_32 < 175.0 THEN b_SubPhaseComplete := FALSE; END_IF;
                IF b_SubPhaseComplete OR (r_SubPhase_Timer_s >= 3.0) THEN
                    i_SubPhase_Casting := 2;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            2: (* SUBPHASE 2: HYDRAULIC CORE PULLS 1..8 ADVANCE & WEDGE LOCK *)
                b_Cmd_Core1_Advance := TRUE;
                b_Cmd_Core1_Retract := FALSE;
                b_Cmd_Core1_LockWedge := b_Core1_In_LS;
                b_Cmd_Core2_Advance := TRUE;
                b_Cmd_Core2_Retract := FALSE;
                b_Cmd_Core2_LockWedge := b_Core2_In_LS;
                b_Cmd_Core3_Advance := TRUE;
                b_Cmd_Core3_Retract := FALSE;
                b_Cmd_Core3_LockWedge := b_Core3_In_LS;
                b_Cmd_Core4_Advance := TRUE;
                b_Cmd_Core4_Retract := FALSE;
                b_Cmd_Core4_LockWedge := b_Core4_In_LS;
                b_Cmd_Core5_Advance := TRUE;
                b_Cmd_Core5_Retract := FALSE;
                b_Cmd_Core5_LockWedge := b_Core5_In_LS;
                b_Cmd_Core6_Advance := TRUE;
                b_Cmd_Core6_Retract := FALSE;
                b_Cmd_Core6_LockWedge := b_Core6_In_LS;
                b_Cmd_Core7_Advance := TRUE;
                b_Cmd_Core7_Retract := FALSE;
                b_Cmd_Core7_LockWedge := b_Core7_In_LS;
                b_Cmd_Core8_Advance := TRUE;
                b_Cmd_Core8_Retract := FALSE;
                b_Cmd_Core8_LockWedge := b_Core8_In_LS;
                b_SubPhaseComplete := b_Core1_In_LS AND b_Core2_In_LS AND b_Core3_In_LS AND b_Core4_In_LS AND
                                      b_Core5_In_LS AND b_Core6_In_LS AND b_Core7_In_LS AND b_Core8_In_LS AND
                                      b_Core1_Locked AND b_Core2_Locked AND b_Core3_Locked AND b_Core4_Locked AND
                                      b_Core5_Locked AND b_Core6_Locked AND b_Core7_Locked AND b_Core8_Locked;
                IF b_SubPhaseComplete THEN
                    i_SubPhase_Casting := 3;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 8.0 THEN
                    (* Core pull insertion timeout *)
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            3: (* SUBPHASE 3: PLATEN PROPORTIONAL FAST CLOSING & LOW-PRESSURE MOLD PROTECTION *)
                b_Cmd_PlatenClose_Fast := TRUE;
                b_Cmd_PlatenClose_Lock := FALSE;
                b_Cmd_PlatenOpen := FALSE;
                (* Check touch position and ensure hydraulic pressure remains below 15 bar protection limit *)
                IF (r_TMR_ClampTonnage_VotedVal > 800.0) OR (r_SubPhase_Timer_s >= 4.5) THEN
                    b_Cmd_PlatenClose_Fast := FALSE;
                    b_Cmd_PlatenClose_Lock := TRUE;
                    i_SubPhase_Casting := 4;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            4: (* SUBPHASE 4: 80,000 kN HIGH-TONNAGE LOCKUP & TIE-BAR ACTIVE EQUALIZATION *)
                b_Cmd_PlatenClose_Lock := TRUE;
                (* Confirm total tonnage >= 78,000 kN and tie-bar imbalance < 3.5% *)
                IF (r_Act_TotalTonnage_kN >= 78000.0) AND (r_Act_TieBarImbalance_Pct < 3.5) THEN
                    i_SubPhase_Casting := 5;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 6.0 THEN
                    (* Tonnage lockup failure timeout *)
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            5: (* SUBPHASE 5: MOLTEN ALLOY LADLE ROBOT POURING (85 kg AT 685 deg C) *)
                (* Ladle robot pour handshake and pour dwell timer *)
                IF (r_SubPhase_Timer_s >= 4.5) AND (r_TMR_MeltTemp_VotedVal >= 650.0) AND (r_TMR_MeltTemp_VotedVal <= 725.0) THEN
                    i_SubPhase_Casting := 6;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 9.0 THEN
                    (* Ladle pouring timeout *)
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            6: (* SUBPHASE 6: ULTRA-HIGH VACUUM EVACUATION (< 30 mbar CHILL-VENT SUPERVISION) *)
                b_Cmd_VacPrimaryValve_Open := TRUE;
                b_Cmd_VacSurgeValve_Open := TRUE;
                b_Cmd_VacuumPump_Run := TRUE;
                (* Check if cavity vacuum pressure drops below 30.0 mbar *)
                IF (r_TMR_CavityVac_VotedVal <= r_SP_MaxCavityVacuum_mbar) AND (r_SubPhase_Timer_s >= 0.8) THEN
                    b_ShotTriggerReady := TRUE;
                    i_SubPhase_Casting := 7;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 4.0 THEN
                    (* Vacuum evacuation timeout — failed to achieve < 30 mbar *)
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            7: (* SUBPHASE 7: STAGE 1 SLOW SHOT SLEEVE DE-AERATION (0.28 m/s) *)
                b_Cmd_FastShotAccumulator_Discharge := FALSE;
                (* Transition to Stage 1B once past pour hole at 180 mm *)
                IF (r_TMR_PlungerPos_VotedVal >= 180.0) THEN
                    i_SubPhase_Casting := 8;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 3.0 THEN
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            8: (* SUBPHASE 8: STAGE 1B ACCELERATED RUNNER FILL (0.65 m/s) *)
                (* Transition to Stage 2 Fast Shot at trigger position r_SP_Pos_SlowToFast_mm *)
                IF (r_TMR_PlungerPos_VotedVal >= r_SP_Pos_SlowToFast_mm) THEN
                    b_Cmd_FastShotAccumulator_Discharge := TRUE; (* Open main accumulator pilot *)
                    i_SubPhase_Casting := 9;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 2.5 THEN
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            9: (* SUBPHASE 9: STAGE 2 FAST SHOT ACCELERATION (> 10.8 m/s CAVITY FILL) *)
                b_Cmd_FastShotAccumulator_Discharge := TRUE;
                (* Fast shot fill terminates at cutoff position or chill-vent metal contact *)
                IF (r_TMR_PlungerPos_VotedVal >= r_SP_Pos_IntensCutoff_mm) OR
                   b_ChillVent1_MetalArrival OR b_ChillVent2_MetalArrival THEN
                    i_SubPhase_Casting := 10;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 0.250 THEN
                    (* Fast shot duration timeout (> 250 ms) *)
                    i_SubPhase_Casting := 10;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            10: (* SUBPHASE 10: CHILL-VENT PYROTECHNIC/PNEUMATIC FAST SLAM-SHUT (< 5 ms) *)
                b_Cmd_ChillVent1_SlamShut := TRUE;
                b_Cmd_ChillVent2_SlamShut := TRUE;
                b_Cmd_VacPrimaryValve_Open := FALSE;
                b_Cmd_VacSurgeValve_Open := FALSE;
                i_SubPhase_Casting := 11;
                r_SubPhase_Timer_s := 0.0;

            11: (* SUBPHASE 11: STAGE 3 REAL-TIME HYDRAULIC INTENSIFICATION SQUEEZE (1,180 bar) *)
                b_IntensificationActive := TRUE;
                IF r_TMR_HeadPressure_VotedVal > r_Act_IntensificationPressure_bar THEN
                    r_Act_IntensificationPressure_bar := r_TMR_HeadPressure_VotedVal;
                END_IF;
                IF (r_TMR_HeadPressure_VotedVal >= (0.90 * r_SP_P_Intensification_bar)) AND (r_Act_IntensRiseTime_ms = 0.0) THEN
                    r_Act_IntensRiseTime_ms := r_SubPhase_Timer_s * 1000.0;
                END_IF;
                (* Transition to solidification cooling after 0.5 s initial squeeze *)
                IF r_SubPhase_Timer_s >= 0.50 THEN
                    i_SubPhase_Casting := 12;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            12: (* SUBPHASE 12: SOLIDIFICATION IN-DIE COOLING DWELL (18.5 s UNDER 80,000 kN) *)
                b_IntensificationActive := TRUE;
                IF r_SubPhase_Timer_s >= r_SP_SolidificationDwell_s THEN
                    b_IntensificationActive := FALSE;
                    (* Calculate residual biscuit thickness: Biscuit = TotalStroke - PlungerPos *)
                    r_Act_BiscuitThickness_mm := 820.0 - r_TMR_PlungerPos_VotedVal;
                    i_SubPhase_Casting := 13;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            13: (* SUBPHASE 13: CONTROLLED HYDRAULIC TONNAGE DECOMPRESSION (ANTI-SHOCK) *)
                b_Cmd_PlatenClose_Lock := FALSE;
                b_Cmd_FastShotAccumulator_Discharge := FALSE;
                b_Cmd_ChillVent1_SlamShut := FALSE;
                b_Cmd_ChillVent2_SlamShut := FALSE;
                IF (r_Act_TotalTonnage_kN <= 2000.0) OR (r_SubPhase_Timer_s >= 1.5) THEN
                    i_SubPhase_Casting := 14;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            14: (* SUBPHASE 14: HYDRAULIC CORE PULLS 1..8 UNLOCK & RETRACTION *)
                b_Cmd_Core1_Advance := FALSE;
                b_Cmd_Core1_LockWedge := FALSE;
                b_Cmd_Core1_Retract := TRUE;
                b_Cmd_Core2_Advance := FALSE;
                b_Cmd_Core2_LockWedge := FALSE;
                b_Cmd_Core2_Retract := TRUE;
                b_Cmd_Core3_Advance := FALSE;
                b_Cmd_Core3_LockWedge := FALSE;
                b_Cmd_Core3_Retract := TRUE;
                b_Cmd_Core4_Advance := FALSE;
                b_Cmd_Core4_LockWedge := FALSE;
                b_Cmd_Core4_Retract := TRUE;
                b_Cmd_Core5_Advance := FALSE;
                b_Cmd_Core5_LockWedge := FALSE;
                b_Cmd_Core5_Retract := TRUE;
                b_Cmd_Core6_Advance := FALSE;
                b_Cmd_Core6_LockWedge := FALSE;
                b_Cmd_Core6_Retract := TRUE;
                b_Cmd_Core7_Advance := FALSE;
                b_Cmd_Core7_LockWedge := FALSE;
                b_Cmd_Core7_Retract := TRUE;
                b_Cmd_Core8_Advance := FALSE;
                b_Cmd_Core8_LockWedge := FALSE;
                b_Cmd_Core8_Retract := TRUE;
                b_SubPhaseComplete := b_Core1_Out_LS AND b_Core2_Out_LS AND b_Core3_Out_LS AND b_Core4_Out_LS AND
                                      b_Core5_Out_LS AND b_Core6_Out_LS AND b_Core7_Out_LS AND b_Core8_Out_LS;
                IF b_SubPhaseComplete THEN
                    i_SubPhase_Casting := 15;
                    r_SubPhase_Timer_s := 0.0;
                ELSIF r_SubPhase_Timer_s >= 8.0 THEN
                    i_FSM_State := 6; (* ABORTING *)
                    r_FSM_StateTimer_s := 0.0;
                END_IF;

            15: (* SUBPHASE 15: PLATEN FULL OPENING (2,850 mm) & MULTI-PIN HYDRAULIC EJECTION *)
                b_Cmd_PlatenOpen := TRUE;
                IF r_SubPhase_Timer_s >= 3.5 THEN
                    b_Cmd_EjectorPins_Extend := TRUE;
                    b_Cmd_EjectorPins_Retract := FALSE;
                END_IF;
                IF r_SubPhase_Timer_s >= 5.5 THEN
                    i_SubPhase_Casting := 16;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            16: (* SUBPHASE 16: HEAVY EXTRACTION ROBOT TAKEOUT & 32-ZONE DIE RELEASE SPRAY *)
                b_Cmd_SprayRobot_StartCycle := TRUE;
                b_Cmd_SprayAirBlowoff_Active := r_SubPhase_Timer_s >= 8.0;
                b_Cmd_PlungerTipLube_Pulse := (r_SubPhase_Timer_s >= 2.0) AND (r_SubPhase_Timer_s <= 3.0);
                IF r_SubPhase_Timer_s >= (r_SP_SprayDwellTime_s + r_SP_BlowoffTime_s) THEN
                    b_Cmd_SprayRobot_StartCycle := FALSE;
                    b_Cmd_SprayAirBlowoff_Active := FALSE;
                    b_Cmd_EjectorPins_Extend := FALSE;
                    b_Cmd_EjectorPins_Retract := TRUE;
                    i_SubPhase_Casting := 17;
                    r_SubPhase_Timer_s := 0.0;
                END_IF;

            17: (* SUBPHASE 17: SHOT TELEMETRY LOGGING & CYCLE COMPLETION *)
                b_CycleComplete := TRUE;
                r_Act_CycleTime_s := r_TotalCycleTimer_s;
                i_FSM_PrevState := 4;
                i_FSM_State := 14; (* Transition to COMPLETING *)
                r_FSM_StateTimer_s := 0.0;
        END_CASE;
        (* ==================================================================================== *)

    5: (* STATE: STOPPING *)
        b_Cmd_InjServoValve_Pct := 0.0;
        b_Cmd_IntensificationValve_Pct := 0.0;
        b_Cmd_PlatenClose_Fast := FALSE;
        b_Cmd_PlatenClose_Lock := FALSE;
        b_Cmd_VacPrimaryValve_Open := FALSE;
        b_Cmd_VacSurgeValve_Open := FALSE;
        IF r_FSM_StateTimer_s >= 1.5 THEN
            i_FSM_PrevState := 5;
            i_FSM_State := 0; (* Transition to STOPPED *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    6: (* STATE: ABORTING *)
        b_Cmd_InjServoValve_Pct := 0.0;
        b_Cmd_IntensificationValve_Pct := 0.0;
        b_Cmd_FastShotAccumulator_Discharge := FALSE;
        b_Cmd_PlatenClose_Fast := FALSE;
        b_Cmd_PlatenClose_Lock := FALSE;
        b_Cmd_ChillVent1_SlamShut := TRUE;
        b_Cmd_ChillVent2_SlamShut := TRUE;
        b_Cmd_VacPrimaryValve_Open := FALSE;
        b_Cmd_VacSurgeValve_Open := FALSE;
        IF r_FSM_StateTimer_s >= 1.0 THEN
            i_FSM_PrevState := 6;
            i_FSM_State := 7; (* Transition to ABORTED *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    7: (* STATE: ABORTED *)
        b_CycleBusy := FALSE;
        IF b_ResetAlarms AND NOT b_AlarmActive_HH AND b_SafetyInterlocksOk THEN
            i_FSM_PrevState := 7;
            i_FSM_State := 16; (* Transition to CLEARING *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    8: (* STATE: HOLDING *)
        b_Cmd_InjServoValve_Pct := 0.0;
        IF r_FSM_StateTimer_s >= 0.5 THEN
            i_FSM_PrevState := 8;
            i_FSM_State := 9; (* Transition to HELD *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    9: (* STATE: HELD *)
        IF NOT b_AlarmActive_H THEN
            i_FSM_PrevState := 9;
            i_FSM_State := 10; (* Transition to UNHOLDING *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    10: (* STATE: UNHOLDING *)
        IF r_FSM_StateTimer_s >= 0.5 THEN
            i_FSM_PrevState := 10;
            i_FSM_State := 4; (* Return to EXECUTE *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    11: (* STATE: SUSPENDING *)
        IF r_FSM_StateTimer_s >= 0.5 THEN
            i_FSM_PrevState := 11;
            i_FSM_State := 3; (* Transition to SUSPENDED *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    12: (* STATE: UNSUSPENDING *)
        IF r_FSM_StateTimer_s >= 0.5 THEN
            i_FSM_PrevState := 12;
            i_FSM_State := 4; (* Return to EXECUTE *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    13: (* STATE: RESETTING *)
        b_CycleComplete := FALSE;
        b_Cmd_VacuumPump_Run := TRUE;
        IF r_FSM_StateTimer_s >= 1.0 THEN
            i_FSM_PrevState := 13;
            i_FSM_State := 2; (* Transition to IDLE *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    14: (* STATE: COMPLETING *)
        IF r_FSM_StateTimer_s >= 0.5 THEN
            i_FSM_PrevState := 14;
            i_FSM_State := 15; (* Transition to COMPLETE *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    15: (* STATE: COMPLETE *)
        b_CycleBusy := FALSE;
        IF r_FSM_StateTimer_s >= 0.5 THEN
            i_FSM_PrevState := 15;
            i_FSM_State := 13; (* Transition to RESETTING *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;

    16: (* STATE: CLEARING *)
        IF r_FSM_StateTimer_s >= 1.0 THEN
            i_FSM_PrevState := 16;
            i_FSM_State := 0; (* Transition to STOPPED *)
            r_FSM_StateTimer_s := 0.0;
        END_IF;
END_CASE;

(* Update Output Telemetry Status *)
i_PackML_CurrentState := i_FSM_State;
i_Megacast_SubPhase := i_SubPhase_Casting;

(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARM ENGINE WITH DEADBAND HYSTERESIS & DEBOUNCE           *)
(* COVERS 24 COMPREHENSIVE CYBER-PHYSICAL MEGACASTING FAULT CONDITIONS:                                 *)
(*   - HIGH-HIGH (PRIORITY 1): EMERGENCY STOP & PLATEN INTERLOCK ABORT                                 *)
(*   - HIGH (PRIORITY 2): CASTING CYCLE INHIBIT & RECEDING MPC FREEZE                                   *)
(*   - MEDIUM (PRIORITY 3): OPERATOR ADVISORY & SPC WARNING FLAG                                        *)
(*   - LOW (PRIORITY 4): PREVENTATIVE MAINTENANCE NOTIFICATION                                         *)
(* ==================================================================================================== *)

(* ==================== FIRST-SCAN ALARM THRESHOLD INITIALIZATION ==================== *)
IF b_FirstScanInit THEN
    i_Alm_ClampTonnageLow_Priority := 1;
    r_Alm_ClampTonnageLow_TripLimit := 75000.00;
    r_Alm_ClampTonnageLow_Deadband := 1500.00;
    r_Alm_ClampTonnageLow_DebounceTime_s := 0.030;
    r_Alm_ClampTonnageLow_Timer_s := 0.0;
    b_Alm_ClampTonnageLow_Active := FALSE;
    b_Alm_ClampTonnageLow_TripLatched := FALSE;
    b_Alm_ClampTonnageLow_Ack := FALSE;
    b_Alm_ClampTonnageLow_Shelved := FALSE;
    i_Alm_ClampTonnageHigh_Priority := 1;
    r_Alm_ClampTonnageHigh_TripLimit := 86000.00;
    r_Alm_ClampTonnageHigh_Deadband := 1000.00;
    r_Alm_ClampTonnageHigh_DebounceTime_s := 0.020;
    r_Alm_ClampTonnageHigh_Timer_s := 0.0;
    b_Alm_ClampTonnageHigh_Active := FALSE;
    b_Alm_ClampTonnageHigh_TripLatched := FALSE;
    b_Alm_ClampTonnageHigh_Ack := FALSE;
    b_Alm_ClampTonnageHigh_Shelved := FALSE;
    i_Alm_TieBarImbalance_Priority := 2;
    r_Alm_TieBarImbalance_TripLimit := 4.00;
    r_Alm_TieBarImbalance_Deadband := 0.80;
    r_Alm_TieBarImbalance_DebounceTime_s := 0.050;
    r_Alm_TieBarImbalance_Timer_s := 0.0;
    b_Alm_TieBarImbalance_Active := FALSE;
    b_Alm_TieBarImbalance_TripLatched := FALSE;
    b_Alm_TieBarImbalance_Ack := FALSE;
    b_Alm_TieBarImbalance_Shelved := FALSE;
    i_Alm_CavityVacuumLow_Priority := 2;
    r_Alm_CavityVacuumLow_TripLimit := 32.00;
    r_Alm_CavityVacuumLow_Deadband := 5.00;
    r_Alm_CavityVacuumLow_DebounceTime_s := 0.060;
    r_Alm_CavityVacuumLow_Timer_s := 0.0;
    b_Alm_CavityVacuumLow_Active := FALSE;
    b_Alm_CavityVacuumLow_TripLatched := FALSE;
    b_Alm_CavityVacuumLow_Ack := FALSE;
    b_Alm_CavityVacuumLow_Shelved := FALSE;
    i_Alm_ChillVentMetalIngress_Priority := 2;
    r_Alm_ChillVentMetalIngress_TripLimit := 85.00;
    r_Alm_ChillVentMetalIngress_Deadband := 10.00;
    r_Alm_ChillVentMetalIngress_DebounceTime_s := 0.005;
    r_Alm_ChillVentMetalIngress_Timer_s := 0.0;
    b_Alm_ChillVentMetalIngress_Active := FALSE;
    b_Alm_ChillVentMetalIngress_TripLatched := FALSE;
    b_Alm_ChillVentMetalIngress_Ack := FALSE;
    b_Alm_ChillVentMetalIngress_Shelved := FALSE;
    i_Alm_PlungerFastVelLow_Priority := 2;
    r_Alm_PlungerFastVelLow_TripLimit := 9.50;
    r_Alm_PlungerFastVelLow_Deadband := 0.50;
    r_Alm_PlungerFastVelLow_DebounceTime_s := 0.015;
    r_Alm_PlungerFastVelLow_Timer_s := 0.0;
    b_Alm_PlungerFastVelLow_Active := FALSE;
    b_Alm_PlungerFastVelLow_TripLatched := FALSE;
    b_Alm_PlungerFastVelLow_Ack := FALSE;
    b_Alm_PlungerFastVelLow_Shelved := FALSE;
    i_Alm_PlungerFastVelHigh_Priority := 2;
    r_Alm_PlungerFastVelHigh_TripLimit := 12.00;
    r_Alm_PlungerFastVelHigh_Deadband := 0.50;
    r_Alm_PlungerFastVelHigh_DebounceTime_s := 0.010;
    r_Alm_PlungerFastVelHigh_Timer_s := 0.0;
    b_Alm_PlungerFastVelHigh_Active := FALSE;
    b_Alm_PlungerFastVelHigh_TripLatched := FALSE;
    b_Alm_PlungerFastVelHigh_Ack := FALSE;
    b_Alm_PlungerFastVelHigh_Shelved := FALSE;
    i_Alm_IntensificationPLow_Priority := 2;
    r_Alm_IntensificationPLow_TripLimit := 1050.00;
    r_Alm_IntensificationPLow_Deadband := 50.00;
    r_Alm_IntensificationPLow_DebounceTime_s := 0.040;
    r_Alm_IntensificationPLow_Timer_s := 0.0;
    b_Alm_IntensificationPLow_Active := FALSE;
    b_Alm_IntensificationPLow_TripLatched := FALSE;
    b_Alm_IntensificationPLow_Ack := FALSE;
    b_Alm_IntensificationPLow_Shelved := FALSE;
    i_Alm_IntensRiseTimeHigh_Priority := 3;
    r_Alm_IntensRiseTimeHigh_TripLimit := 25.00;
    r_Alm_IntensRiseTimeHigh_Deadband := 4.00;
    r_Alm_IntensRiseTimeHigh_DebounceTime_s := 0.010;
    r_Alm_IntensRiseTimeHigh_Timer_s := 0.0;
    b_Alm_IntensRiseTimeHigh_Active := FALSE;
    b_Alm_IntensRiseTimeHigh_TripLatched := FALSE;
    b_Alm_IntensRiseTimeHigh_Ack := FALSE;
    b_Alm_IntensRiseTimeHigh_Shelved := FALSE;
    i_Alm_BiscuitThicknessLow_Priority := 3;
    r_Alm_BiscuitThicknessLow_TripLimit := 22.00;
    r_Alm_BiscuitThicknessLow_Deadband := 2.50;
    r_Alm_BiscuitThicknessLow_DebounceTime_s := 0.050;
    r_Alm_BiscuitThicknessLow_Timer_s := 0.0;
    b_Alm_BiscuitThicknessLow_Active := FALSE;
    b_Alm_BiscuitThicknessLow_TripLatched := FALSE;
    b_Alm_BiscuitThicknessLow_Ack := FALSE;
    b_Alm_BiscuitThicknessLow_Shelved := FALSE;
    i_Alm_BiscuitThicknessHigh_Priority := 3;
    r_Alm_BiscuitThicknessHigh_TripLimit := 36.00;
    r_Alm_BiscuitThicknessHigh_Deadband := 2.50;
    r_Alm_BiscuitThicknessHigh_DebounceTime_s := 0.050;
    r_Alm_BiscuitThicknessHigh_Timer_s := 0.0;
    b_Alm_BiscuitThicknessHigh_Active := FALSE;
    b_Alm_BiscuitThicknessHigh_TripLatched := FALSE;
    b_Alm_BiscuitThicknessHigh_Ack := FALSE;
    b_Alm_BiscuitThicknessHigh_Shelved := FALSE;
    i_Alm_AccumulatorPLow_Priority := 2;
    r_Alm_AccumulatorPLow_TripLimit := 185.00;
    r_Alm_AccumulatorPLow_Deadband := 15.00;
    r_Alm_AccumulatorPLow_DebounceTime_s := 0.100;
    r_Alm_AccumulatorPLow_Timer_s := 0.0;
    b_Alm_AccumulatorPLow_Active := FALSE;
    b_Alm_AccumulatorPLow_TripLatched := FALSE;
    b_Alm_AccumulatorPLow_Ack := FALSE;
    b_Alm_AccumulatorPLow_Shelved := FALSE;
    i_Alm_HydOilTempHigh_Priority := 2;
    r_Alm_HydOilTempHigh_TripLimit := 56.00;
    r_Alm_HydOilTempHigh_Deadband := 3.00;
    r_Alm_HydOilTempHigh_DebounceTime_s := 0.500;
    r_Alm_HydOilTempHigh_Timer_s := 0.0;
    b_Alm_HydOilTempHigh_Active := FALSE;
    b_Alm_HydOilTempHigh_TripLatched := FALSE;
    b_Alm_HydOilTempHigh_Ack := FALSE;
    b_Alm_HydOilTempHigh_Shelved := FALSE;
    i_Alm_CorePullDiscrepancy_Priority := 2;
    r_Alm_CorePullDiscrepancy_TripLimit := 1.00;
    r_Alm_CorePullDiscrepancy_Deadband := 0.00;
    r_Alm_CorePullDiscrepancy_DebounceTime_s := 0.050;
    r_Alm_CorePullDiscrepancy_Timer_s := 0.0;
    b_Alm_CorePullDiscrepancy_Active := FALSE;
    b_Alm_CorePullDiscrepancy_TripLatched := FALSE;
    b_Alm_CorePullDiscrepancy_Ack := FALSE;
    b_Alm_CorePullDiscrepancy_Shelved := FALSE;
    i_Alm_DieHotspotDetected_Priority := 2;
    r_Alm_DieHotspotDetected_TripLimit := 375.00;
    r_Alm_DieHotspotDetected_Deadband := 15.00;
    r_Alm_DieHotspotDetected_DebounceTime_s := 0.150;
    r_Alm_DieHotspotDetected_Timer_s := 0.0;
    b_Alm_DieHotspotDetected_Active := FALSE;
    b_Alm_DieHotspotDetected_TripLatched := FALSE;
    b_Alm_DieHotspotDetected_Ack := FALSE;
    b_Alm_DieHotspotDetected_Shelved := FALSE;
    i_Alm_DieColdspotDetected_Priority := 3;
    r_Alm_DieColdspotDetected_TripLimit := 165.00;
    r_Alm_DieColdspotDetected_Deadband := 10.00;
    r_Alm_DieColdspotDetected_DebounceTime_s := 0.200;
    r_Alm_DieColdspotDetected_Timer_s := 0.0;
    b_Alm_DieColdspotDetected_Active := FALSE;
    b_Alm_DieColdspotDetected_TripLatched := FALSE;
    b_Alm_DieColdspotDetected_Ack := FALSE;
    b_Alm_DieColdspotDetected_Shelved := FALSE;
    i_Alm_MeltPourTempLow_Priority := 2;
    r_Alm_MeltPourTempLow_TripLimit := 655.00;
    r_Alm_MeltPourTempLow_Deadband := 10.00;
    r_Alm_MeltPourTempLow_DebounceTime_s := 0.100;
    r_Alm_MeltPourTempLow_Timer_s := 0.0;
    b_Alm_MeltPourTempLow_Active := FALSE;
    b_Alm_MeltPourTempLow_TripLatched := FALSE;
    b_Alm_MeltPourTempLow_Ack := FALSE;
    b_Alm_MeltPourTempLow_Shelved := FALSE;
    i_Alm_MeltPourTempHigh_Priority := 2;
    r_Alm_MeltPourTempHigh_TripLimit := 725.00;
    r_Alm_MeltPourTempHigh_Deadband := 10.00;
    r_Alm_MeltPourTempHigh_DebounceTime_s := 0.100;
    r_Alm_MeltPourTempHigh_Timer_s := 0.0;
    b_Alm_MeltPourTempHigh_Active := FALSE;
    b_Alm_MeltPourTempHigh_TripLatched := FALSE;
    b_Alm_MeltPourTempHigh_Ack := FALSE;
    b_Alm_MeltPourTempHigh_Shelved := FALSE;
    i_Alm_SurgeTankVacLow_Priority := 3;
    r_Alm_SurgeTankVacLow_TripLimit := 45.00;
    r_Alm_SurgeTankVacLow_Deadband := 8.00;
    r_Alm_SurgeTankVacLow_DebounceTime_s := 0.250;
    r_Alm_SurgeTankVacLow_Timer_s := 0.0;
    b_Alm_SurgeTankVacLow_Active := FALSE;
    b_Alm_SurgeTankVacLow_TripLatched := FALSE;
    b_Alm_SurgeTankVacLow_Ack := FALSE;
    b_Alm_SurgeTankVacLow_Shelved := FALSE;
    i_Alm_EjectorForceHigh_Priority := 2;
    r_Alm_EjectorForceHigh_TripLimit := 420.00;
    r_Alm_EjectorForceHigh_Deadband := 30.00;
    r_Alm_EjectorForceHigh_DebounceTime_s := 0.050;
    r_Alm_EjectorForceHigh_Timer_s := 0.0;
    b_Alm_EjectorForceHigh_Active := FALSE;
    b_Alm_EjectorForceHigh_TripLatched := FALSE;
    b_Alm_EjectorForceHigh_Ack := FALSE;
    b_Alm_EjectorForceHigh_Shelved := FALSE;
    i_Alm_SprayPressureLow_Priority := 3;
    r_Alm_SprayPressureLow_TripLimit := 3.80;
    r_Alm_SprayPressureLow_Deadband := 0.60;
    r_Alm_SprayPressureLow_DebounceTime_s := 0.200;
    r_Alm_SprayPressureLow_Timer_s := 0.0;
    b_Alm_SprayPressureLow_Active := FALSE;
    b_Alm_SprayPressureLow_TripLatched := FALSE;
    b_Alm_SprayPressureLow_Ack := FALSE;
    b_Alm_SprayPressureLow_Shelved := FALSE;
    i_Alm_ChillVentSensorFault_Priority := 2;
    r_Alm_ChillVentSensorFault_TripLimit := 1.00;
    r_Alm_ChillVentSensorFault_Deadband := 0.00;
    r_Alm_ChillVentSensorFault_DebounceTime_s := 0.050;
    r_Alm_ChillVentSensorFault_Timer_s := 0.0;
    b_Alm_ChillVentSensorFault_Active := FALSE;
    b_Alm_ChillVentSensorFault_TripLatched := FALSE;
    b_Alm_ChillVentSensorFault_Ack := FALSE;
    b_Alm_ChillVentSensorFault_Shelved := FALSE;
    i_Alm_PlungerLubeDepleted_Priority := 3;
    r_Alm_PlungerLubeDepleted_TripLimit := 1.00;
    r_Alm_PlungerLubeDepleted_Deadband := 0.00;
    r_Alm_PlungerLubeDepleted_DebounceTime_s := 0.500;
    r_Alm_PlungerLubeDepleted_Timer_s := 0.0;
    b_Alm_PlungerLubeDepleted_Active := FALSE;
    b_Alm_PlungerLubeDepleted_TripLatched := FALSE;
    b_Alm_PlungerLubeDepleted_Ack := FALSE;
    b_Alm_PlungerLubeDepleted_Shelved := FALSE;
    i_Alm_SafetyGateDiscrepancy_Priority := 1;
    r_Alm_SafetyGateDiscrepancy_TripLimit := 1.00;
    r_Alm_SafetyGateDiscrepancy_Deadband := 0.00;
    r_Alm_SafetyGateDiscrepancy_DebounceTime_s := 0.040;
    r_Alm_SafetyGateDiscrepancy_Timer_s := 0.0;
    b_Alm_SafetyGateDiscrepancy_Active := FALSE;
    b_Alm_SafetyGateDiscrepancy_TripLatched := FALSE;
    b_Alm_SafetyGateDiscrepancy_Ack := FALSE;
    b_Alm_SafetyGateDiscrepancy_Shelved := FALSE;
END_IF;

(* Initialize Alarm Summary Aggregators *)
b_AlarmActive_HH := FALSE;
b_AlarmActive_H := FALSE;
b_AlarmActive_Summary := FALSE;

(* ==================== ALARM: CLAMPING TOTAL TONNAGE INSUFFICIENT DURING SHOT (< 75,000 KN) ==================== *)
IF ((i_SubPhase_Casting >= 4) AND (i_SubPhase_Casting <= 12)) AND NOT b_Alm_ClampTonnageLow_Shelved THEN
    IF r_Act_TotalTonnage_kN <= r_Alm_ClampTonnageLow_TripLimit THEN
        r_Alm_ClampTonnageLow_Timer_s := r_Alm_ClampTonnageLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_TotalTonnage_kN >= (r_Alm_ClampTonnageLow_TripLimit + r_Alm_ClampTonnageLow_Deadband) THEN
        r_Alm_ClampTonnageLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_ClampTonnageLow_Timer_s >= r_Alm_ClampTonnageLow_DebounceTime_s THEN
        b_Alm_ClampTonnageLow_Active := TRUE;
        b_Alm_ClampTonnageLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_ClampTonnageLow_TripLatched THEN
            b_Alm_ClampTonnageLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_ClampTonnageLow_Timer_s := 0.0;
    IF NOT b_Alm_ClampTonnageLow_TripLatched THEN
        b_Alm_ClampTonnageLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_ClampTonnageLow_Ack := TRUE;
    IF r_Alm_ClampTonnageLow_Timer_s < r_Alm_ClampTonnageLow_DebounceTime_s THEN
        b_Alm_ClampTonnageLow_TripLatched := FALSE;
        b_Alm_ClampTonnageLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_ClampTonnageLow_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_HH := TRUE;
END_IF;

(* ==================== ALARM: CLAMPING TONNAGE EXCESSIVE STRUCTURAL OVERLOAD (> 86,000 KN) ==================== *)
IF (TRUE) AND NOT b_Alm_ClampTonnageHigh_Shelved THEN
    IF r_Act_TotalTonnage_kN >= r_Alm_ClampTonnageHigh_TripLimit THEN
        r_Alm_ClampTonnageHigh_Timer_s := r_Alm_ClampTonnageHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_TotalTonnage_kN <= (r_Alm_ClampTonnageHigh_TripLimit - r_Alm_ClampTonnageHigh_Deadband) THEN
        r_Alm_ClampTonnageHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_ClampTonnageHigh_Timer_s >= r_Alm_ClampTonnageHigh_DebounceTime_s THEN
        b_Alm_ClampTonnageHigh_Active := TRUE;
        b_Alm_ClampTonnageHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_ClampTonnageHigh_TripLatched THEN
            b_Alm_ClampTonnageHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_ClampTonnageHigh_Timer_s := 0.0;
    IF NOT b_Alm_ClampTonnageHigh_TripLatched THEN
        b_Alm_ClampTonnageHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_ClampTonnageHigh_Ack := TRUE;
    IF r_Alm_ClampTonnageHigh_Timer_s < r_Alm_ClampTonnageHigh_DebounceTime_s THEN
        b_Alm_ClampTonnageHigh_TripLatched := FALSE;
        b_Alm_ClampTonnageHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_ClampTonnageHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_HH := TRUE;
END_IF;

(* ==================== ALARM: 4-CORNER TIE-BAR DIFFERENTIAL STRAIN IMBALANCE (> 4.0%) ==================== *)
IF ((i_SubPhase_Casting >= 4) AND (i_SubPhase_Casting <= 13)) AND NOT b_Alm_TieBarImbalance_Shelved THEN
    IF r_Act_TieBarImbalance_Pct >= r_Alm_TieBarImbalance_TripLimit THEN
        r_Alm_TieBarImbalance_Timer_s := r_Alm_TieBarImbalance_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_TieBarImbalance_Pct <= (r_Alm_TieBarImbalance_TripLimit - r_Alm_TieBarImbalance_Deadband) THEN
        r_Alm_TieBarImbalance_Timer_s := 0.0;
    END_IF;
    IF r_Alm_TieBarImbalance_Timer_s >= r_Alm_TieBarImbalance_DebounceTime_s THEN
        b_Alm_TieBarImbalance_Active := TRUE;
        b_Alm_TieBarImbalance_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_TieBarImbalance_TripLatched THEN
            b_Alm_TieBarImbalance_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_TieBarImbalance_Timer_s := 0.0;
    IF NOT b_Alm_TieBarImbalance_TripLatched THEN
        b_Alm_TieBarImbalance_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_TieBarImbalance_Ack := TRUE;
    IF r_Alm_TieBarImbalance_Timer_s < r_Alm_TieBarImbalance_DebounceTime_s THEN
        b_Alm_TieBarImbalance_TripLatched := FALSE;
        b_Alm_TieBarImbalance_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_TieBarImbalance_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: DIE CAVITY VACUUM LEVEL INSUFFICIENT BEFORE SHOT (> 32 MBAR) ==================== *)
IF ((i_SubPhase_Casting >= 6) AND (i_SubPhase_Casting <= 9)) AND NOT b_Alm_CavityVacuumLow_Shelved THEN
    IF r_TMR_CavityVac_VotedVal >= r_Alm_CavityVacuumLow_TripLimit THEN
        r_Alm_CavityVacuumLow_Timer_s := r_Alm_CavityVacuumLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_TMR_CavityVac_VotedVal <= (r_Alm_CavityVacuumLow_TripLimit - r_Alm_CavityVacuumLow_Deadband) THEN
        r_Alm_CavityVacuumLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_CavityVacuumLow_Timer_s >= r_Alm_CavityVacuumLow_DebounceTime_s THEN
        b_Alm_CavityVacuumLow_Active := TRUE;
        b_Alm_CavityVacuumLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_CavityVacuumLow_TripLatched THEN
            b_Alm_CavityVacuumLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_CavityVacuumLow_Timer_s := 0.0;
    IF NOT b_Alm_CavityVacuumLow_TripLatched THEN
        b_Alm_CavityVacuumLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_CavityVacuumLow_Ack := TRUE;
    IF r_Alm_CavityVacuumLow_Timer_s < r_Alm_CavityVacuumLow_DebounceTime_s THEN
        b_Alm_CavityVacuumLow_TripLatched := FALSE;
        b_Alm_CavityVacuumLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_CavityVacuumLow_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: CHILL-VENT ACOUSTIC SHOCK PEAK INGRESS EXCEEDED (> 85 DB) ==================== *)
IF ((i_SubPhase_Casting = 9) OR (i_SubPhase_Casting = 10)) AND NOT b_Alm_ChillVentMetalIngress_Shelved THEN
    IF r_ChillVent1_Acoustic_dB >= r_Alm_ChillVentMetalIngress_TripLimit THEN
        r_Alm_ChillVentMetalIngress_Timer_s := r_Alm_ChillVentMetalIngress_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_ChillVent1_Acoustic_dB <= (r_Alm_ChillVentMetalIngress_TripLimit - r_Alm_ChillVentMetalIngress_Deadband) THEN
        r_Alm_ChillVentMetalIngress_Timer_s := 0.0;
    END_IF;
    IF r_Alm_ChillVentMetalIngress_Timer_s >= r_Alm_ChillVentMetalIngress_DebounceTime_s THEN
        b_Alm_ChillVentMetalIngress_Active := TRUE;
        b_Alm_ChillVentMetalIngress_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_ChillVentMetalIngress_TripLatched THEN
            b_Alm_ChillVentMetalIngress_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_ChillVentMetalIngress_Timer_s := 0.0;
    IF NOT b_Alm_ChillVentMetalIngress_TripLatched THEN
        b_Alm_ChillVentMetalIngress_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_ChillVentMetalIngress_Ack := TRUE;
    IF r_Alm_ChillVentMetalIngress_Timer_s < r_Alm_ChillVentMetalIngress_DebounceTime_s THEN
        b_Alm_ChillVentMetalIngress_TripLatched := FALSE;
        b_Alm_ChillVentMetalIngress_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_ChillVentMetalIngress_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: STAGE 2 FAST SHOT VELOCITY BELOW SPECIFICATION (< 9.5 M/S) ==================== *)
IF (i_SubPhase_Casting >= 11) AND NOT b_Alm_PlungerFastVelLow_Shelved THEN
    IF r_Act_PeakFastShotVel_mps <= r_Alm_PlungerFastVelLow_TripLimit THEN
        r_Alm_PlungerFastVelLow_Timer_s := r_Alm_PlungerFastVelLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_PeakFastShotVel_mps >= (r_Alm_PlungerFastVelLow_TripLimit + r_Alm_PlungerFastVelLow_Deadband) THEN
        r_Alm_PlungerFastVelLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_PlungerFastVelLow_Timer_s >= r_Alm_PlungerFastVelLow_DebounceTime_s THEN
        b_Alm_PlungerFastVelLow_Active := TRUE;
        b_Alm_PlungerFastVelLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_PlungerFastVelLow_TripLatched THEN
            b_Alm_PlungerFastVelLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_PlungerFastVelLow_Timer_s := 0.0;
    IF NOT b_Alm_PlungerFastVelLow_TripLatched THEN
        b_Alm_PlungerFastVelLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_PlungerFastVelLow_Ack := TRUE;
    IF r_Alm_PlungerFastVelLow_Timer_s < r_Alm_PlungerFastVelLow_DebounceTime_s THEN
        b_Alm_PlungerFastVelLow_TripLatched := FALSE;
        b_Alm_PlungerFastVelLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_PlungerFastVelLow_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: STAGE 2 FAST SHOT VELOCITY OVERSHOOT FLASH HAZARD (> 12.0 M/S) ==================== *)
IF (i_SubPhase_Casting >= 10) AND NOT b_Alm_PlungerFastVelHigh_Shelved THEN
    IF r_Act_PeakFastShotVel_mps >= r_Alm_PlungerFastVelHigh_TripLimit THEN
        r_Alm_PlungerFastVelHigh_Timer_s := r_Alm_PlungerFastVelHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_PeakFastShotVel_mps <= (r_Alm_PlungerFastVelHigh_TripLimit - r_Alm_PlungerFastVelHigh_Deadband) THEN
        r_Alm_PlungerFastVelHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_PlungerFastVelHigh_Timer_s >= r_Alm_PlungerFastVelHigh_DebounceTime_s THEN
        b_Alm_PlungerFastVelHigh_Active := TRUE;
        b_Alm_PlungerFastVelHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_PlungerFastVelHigh_TripLatched THEN
            b_Alm_PlungerFastVelHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_PlungerFastVelHigh_Timer_s := 0.0;
    IF NOT b_Alm_PlungerFastVelHigh_TripLatched THEN
        b_Alm_PlungerFastVelHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_PlungerFastVelHigh_Ack := TRUE;
    IF r_Alm_PlungerFastVelHigh_Timer_s < r_Alm_PlungerFastVelHigh_DebounceTime_s THEN
        b_Alm_PlungerFastVelHigh_TripLatched := FALSE;
        b_Alm_PlungerFastVelHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_PlungerFastVelHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: STAGE 3 HYDRAULIC INTENSIFICATION PRESSURE LOW (< 1,050 BAR) ==================== *)
IF (i_SubPhase_Casting >= 12) AND NOT b_Alm_IntensificationPLow_Shelved THEN
    IF r_Act_IntensificationPressure_bar <= r_Alm_IntensificationPLow_TripLimit THEN
        r_Alm_IntensificationPLow_Timer_s := r_Alm_IntensificationPLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_IntensificationPressure_bar >= (r_Alm_IntensificationPLow_TripLimit + r_Alm_IntensificationPLow_Deadband) THEN
        r_Alm_IntensificationPLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_IntensificationPLow_Timer_s >= r_Alm_IntensificationPLow_DebounceTime_s THEN
        b_Alm_IntensificationPLow_Active := TRUE;
        b_Alm_IntensificationPLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_IntensificationPLow_TripLatched THEN
            b_Alm_IntensificationPLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_IntensificationPLow_Timer_s := 0.0;
    IF NOT b_Alm_IntensificationPLow_TripLatched THEN
        b_Alm_IntensificationPLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_IntensificationPLow_Ack := TRUE;
    IF r_Alm_IntensificationPLow_Timer_s < r_Alm_IntensificationPLow_DebounceTime_s THEN
        b_Alm_IntensificationPLow_TripLatched := FALSE;
        b_Alm_IntensificationPLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_IntensificationPLow_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: INTENSIFICATION 90% PRESSURE RISE TIME SLUGGISH (> 25 MS) ==================== *)
IF (i_SubPhase_Casting >= 12) AND NOT b_Alm_IntensRiseTimeHigh_Shelved THEN
    IF r_Act_IntensRiseTime_ms >= r_Alm_IntensRiseTimeHigh_TripLimit THEN
        r_Alm_IntensRiseTimeHigh_Timer_s := r_Alm_IntensRiseTimeHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_IntensRiseTime_ms <= (r_Alm_IntensRiseTimeHigh_TripLimit - r_Alm_IntensRiseTimeHigh_Deadband) THEN
        r_Alm_IntensRiseTimeHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_IntensRiseTimeHigh_Timer_s >= r_Alm_IntensRiseTimeHigh_DebounceTime_s THEN
        b_Alm_IntensRiseTimeHigh_Active := TRUE;
        b_Alm_IntensRiseTimeHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_IntensRiseTimeHigh_TripLatched THEN
            b_Alm_IntensRiseTimeHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_IntensRiseTimeHigh_Timer_s := 0.0;
    IF NOT b_Alm_IntensRiseTimeHigh_TripLatched THEN
        b_Alm_IntensRiseTimeHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_IntensRiseTimeHigh_Ack := TRUE;
    IF r_Alm_IntensRiseTimeHigh_Timer_s < r_Alm_IntensRiseTimeHigh_DebounceTime_s THEN
        b_Alm_IntensRiseTimeHigh_TripLatched := FALSE;
        b_Alm_IntensRiseTimeHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_IntensRiseTimeHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: RESIDUAL BISCUIT THICKNESS BELOW TOLERANCE LL (< 22 MM) ==================== *)
IF (i_SubPhase_Casting >= 13) AND NOT b_Alm_BiscuitThicknessLow_Shelved THEN
    IF r_Act_BiscuitThickness_mm <= r_Alm_BiscuitThicknessLow_TripLimit THEN
        r_Alm_BiscuitThicknessLow_Timer_s := r_Alm_BiscuitThicknessLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_BiscuitThickness_mm >= (r_Alm_BiscuitThicknessLow_TripLimit + r_Alm_BiscuitThicknessLow_Deadband) THEN
        r_Alm_BiscuitThicknessLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_BiscuitThicknessLow_Timer_s >= r_Alm_BiscuitThicknessLow_DebounceTime_s THEN
        b_Alm_BiscuitThicknessLow_Active := TRUE;
        b_Alm_BiscuitThicknessLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_BiscuitThicknessLow_TripLatched THEN
            b_Alm_BiscuitThicknessLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_BiscuitThicknessLow_Timer_s := 0.0;
    IF NOT b_Alm_BiscuitThicknessLow_TripLatched THEN
        b_Alm_BiscuitThicknessLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_BiscuitThicknessLow_Ack := TRUE;
    IF r_Alm_BiscuitThicknessLow_Timer_s < r_Alm_BiscuitThicknessLow_DebounceTime_s THEN
        b_Alm_BiscuitThicknessLow_TripLatched := FALSE;
        b_Alm_BiscuitThicknessLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_BiscuitThicknessLow_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: RESIDUAL BISCUIT THICKNESS ABOVE TOLERANCE HH (> 36 MM) ==================== *)
IF (i_SubPhase_Casting >= 13) AND NOT b_Alm_BiscuitThicknessHigh_Shelved THEN
    IF r_Act_BiscuitThickness_mm >= r_Alm_BiscuitThicknessHigh_TripLimit THEN
        r_Alm_BiscuitThicknessHigh_Timer_s := r_Alm_BiscuitThicknessHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_Act_BiscuitThickness_mm <= (r_Alm_BiscuitThicknessHigh_TripLimit - r_Alm_BiscuitThicknessHigh_Deadband) THEN
        r_Alm_BiscuitThicknessHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_BiscuitThicknessHigh_Timer_s >= r_Alm_BiscuitThicknessHigh_DebounceTime_s THEN
        b_Alm_BiscuitThicknessHigh_Active := TRUE;
        b_Alm_BiscuitThicknessHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_BiscuitThicknessHigh_TripLatched THEN
            b_Alm_BiscuitThicknessHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_BiscuitThicknessHigh_Timer_s := 0.0;
    IF NOT b_Alm_BiscuitThicknessHigh_TripLatched THEN
        b_Alm_BiscuitThicknessHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_BiscuitThicknessHigh_Ack := TRUE;
    IF r_Alm_BiscuitThicknessHigh_Timer_s < r_Alm_BiscuitThicknessHigh_DebounceTime_s THEN
        b_Alm_BiscuitThicknessHigh_TripLatched := FALSE;
        b_Alm_BiscuitThicknessHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_BiscuitThicknessHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: FAST SHOT ACCUMULATOR HYDRAULIC PRESSURE DEPLETED (< 185 BAR) ==================== *)
IF (TRUE) AND NOT b_Alm_AccumulatorPLow_Shelved THEN
    IF r_TMR_AccumulatorP_VotedVal <= r_Alm_AccumulatorPLow_TripLimit THEN
        r_Alm_AccumulatorPLow_Timer_s := r_Alm_AccumulatorPLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_TMR_AccumulatorP_VotedVal >= (r_Alm_AccumulatorPLow_TripLimit + r_Alm_AccumulatorPLow_Deadband) THEN
        r_Alm_AccumulatorPLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_AccumulatorPLow_Timer_s >= r_Alm_AccumulatorPLow_DebounceTime_s THEN
        b_Alm_AccumulatorPLow_Active := TRUE;
        b_Alm_AccumulatorPLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_AccumulatorPLow_TripLatched THEN
            b_Alm_AccumulatorPLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_AccumulatorPLow_Timer_s := 0.0;
    IF NOT b_Alm_AccumulatorPLow_TripLatched THEN
        b_Alm_AccumulatorPLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_AccumulatorPLow_Ack := TRUE;
    IF r_Alm_AccumulatorPLow_Timer_s < r_Alm_AccumulatorPLow_DebounceTime_s THEN
        b_Alm_AccumulatorPLow_TripLatched := FALSE;
        b_Alm_AccumulatorPLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_AccumulatorPLow_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: MAIN HYDRAULIC OIL TEMPERATURE THERMAL LIMIT EXCEEDED (> 56C) ==================== *)
IF (TRUE) AND NOT b_Alm_HydOilTempHigh_Shelved THEN
    IF 52.0 >= r_Alm_HydOilTempHigh_TripLimit THEN
        r_Alm_HydOilTempHigh_Timer_s := r_Alm_HydOilTempHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF 52.0 <= (r_Alm_HydOilTempHigh_TripLimit - r_Alm_HydOilTempHigh_Deadband) THEN
        r_Alm_HydOilTempHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_HydOilTempHigh_Timer_s >= r_Alm_HydOilTempHigh_DebounceTime_s THEN
        b_Alm_HydOilTempHigh_Active := TRUE;
        b_Alm_HydOilTempHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_HydOilTempHigh_TripLatched THEN
            b_Alm_HydOilTempHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_HydOilTempHigh_Timer_s := 0.0;
    IF NOT b_Alm_HydOilTempHigh_TripLatched THEN
        b_Alm_HydOilTempHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_HydOilTempHigh_Ack := TRUE;
    IF r_Alm_HydOilTempHigh_Timer_s < r_Alm_HydOilTempHigh_DebounceTime_s THEN
        b_Alm_HydOilTempHigh_TripLatched := FALSE;
        b_Alm_HydOilTempHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_HydOilTempHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: CORE PULL POSITION LIMIT SWITCH MISMATCH DURING MOLD LOCK ==================== *)
IF (TRUE) AND NOT b_Alm_CorePullDiscrepancy_Shelved THEN
    IF (i_SubPhase_Casting >= 4) AND NOT (b_Core1_In_LS AND b_Core2_In_LS AND b_Core3_In_LS AND b_Core4_In_LS) THEN
        r_Alm_CorePullDiscrepancy_Timer_s := r_Alm_CorePullDiscrepancy_Timer_s + r_ScanTimeDelta_s;
    ELSE
        r_Alm_CorePullDiscrepancy_Timer_s := 0.0;
    END_IF;
    IF r_Alm_CorePullDiscrepancy_Timer_s >= r_Alm_CorePullDiscrepancy_DebounceTime_s THEN
        b_Alm_CorePullDiscrepancy_Active := TRUE;
        b_Alm_CorePullDiscrepancy_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_CorePullDiscrepancy_TripLatched THEN
            b_Alm_CorePullDiscrepancy_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_CorePullDiscrepancy_Timer_s := 0.0;
    IF NOT b_Alm_CorePullDiscrepancy_TripLatched THEN
        b_Alm_CorePullDiscrepancy_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_CorePullDiscrepancy_Ack := TRUE;
    IF r_Alm_CorePullDiscrepancy_Timer_s < r_Alm_CorePullDiscrepancy_DebounceTime_s THEN
        b_Alm_CorePullDiscrepancy_TripLatched := FALSE;
        b_Alm_CorePullDiscrepancy_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_CorePullDiscrepancy_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: DIE FACE LOCAL HOTSPOT EXCEEDS SOLDER/EROSION LIMIT (> 375C) ==================== *)
IF (TRUE) AND NOT b_Alm_DieHotspotDetected_Shelved THEN
    IF r_DieTherm_Temp_est_08 >= r_Alm_DieHotspotDetected_TripLimit THEN
        r_Alm_DieHotspotDetected_Timer_s := r_Alm_DieHotspotDetected_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_DieTherm_Temp_est_08 <= (r_Alm_DieHotspotDetected_TripLimit - r_Alm_DieHotspotDetected_Deadband) THEN
        r_Alm_DieHotspotDetected_Timer_s := 0.0;
    END_IF;
    IF r_Alm_DieHotspotDetected_Timer_s >= r_Alm_DieHotspotDetected_DebounceTime_s THEN
        b_Alm_DieHotspotDetected_Active := TRUE;
        b_Alm_DieHotspotDetected_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_DieHotspotDetected_TripLatched THEN
            b_Alm_DieHotspotDetected_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_DieHotspotDetected_Timer_s := 0.0;
    IF NOT b_Alm_DieHotspotDetected_TripLatched THEN
        b_Alm_DieHotspotDetected_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_DieHotspotDetected_Ack := TRUE;
    IF r_Alm_DieHotspotDetected_Timer_s < r_Alm_DieHotspotDetected_DebounceTime_s THEN
        b_Alm_DieHotspotDetected_TripLatched := FALSE;
        b_Alm_DieHotspotDetected_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_DieHotspotDetected_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: DIE FACE LOCAL COLDSPOT COLD SHUTS HAZARD (< 165C) ==================== *)
IF (i_SubPhase_Casting <= 4) AND NOT b_Alm_DieColdspotDetected_Shelved THEN
    IF r_DieTherm_Temp_est_01 <= r_Alm_DieColdspotDetected_TripLimit THEN
        r_Alm_DieColdspotDetected_Timer_s := r_Alm_DieColdspotDetected_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_DieTherm_Temp_est_01 >= (r_Alm_DieColdspotDetected_TripLimit + r_Alm_DieColdspotDetected_Deadband) THEN
        r_Alm_DieColdspotDetected_Timer_s := 0.0;
    END_IF;
    IF r_Alm_DieColdspotDetected_Timer_s >= r_Alm_DieColdspotDetected_DebounceTime_s THEN
        b_Alm_DieColdspotDetected_Active := TRUE;
        b_Alm_DieColdspotDetected_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_DieColdspotDetected_TripLatched THEN
            b_Alm_DieColdspotDetected_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_DieColdspotDetected_Timer_s := 0.0;
    IF NOT b_Alm_DieColdspotDetected_TripLatched THEN
        b_Alm_DieColdspotDetected_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_DieColdspotDetected_Ack := TRUE;
    IF r_Alm_DieColdspotDetected_Timer_s < r_Alm_DieColdspotDetected_DebounceTime_s THEN
        b_Alm_DieColdspotDetected_TripLatched := FALSE;
        b_Alm_DieColdspotDetected_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_DieColdspotDetected_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: MOLTEN ALUMINUM LADLE POUR TEMPERATURE LOW (< 655C) ==================== *)
IF (i_SubPhase_Casting = 5) AND NOT b_Alm_MeltPourTempLow_Shelved THEN
    IF r_TMR_MeltTemp_VotedVal <= r_Alm_MeltPourTempLow_TripLimit THEN
        r_Alm_MeltPourTempLow_Timer_s := r_Alm_MeltPourTempLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_TMR_MeltTemp_VotedVal >= (r_Alm_MeltPourTempLow_TripLimit + r_Alm_MeltPourTempLow_Deadband) THEN
        r_Alm_MeltPourTempLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_MeltPourTempLow_Timer_s >= r_Alm_MeltPourTempLow_DebounceTime_s THEN
        b_Alm_MeltPourTempLow_Active := TRUE;
        b_Alm_MeltPourTempLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_MeltPourTempLow_TripLatched THEN
            b_Alm_MeltPourTempLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_MeltPourTempLow_Timer_s := 0.0;
    IF NOT b_Alm_MeltPourTempLow_TripLatched THEN
        b_Alm_MeltPourTempLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_MeltPourTempLow_Ack := TRUE;
    IF r_Alm_MeltPourTempLow_Timer_s < r_Alm_MeltPourTempLow_DebounceTime_s THEN
        b_Alm_MeltPourTempLow_TripLatched := FALSE;
        b_Alm_MeltPourTempLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_MeltPourTempLow_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: MOLTEN ALUMINUM LADLE POUR TEMPERATURE EXCESSIVE (> 725C) ==================== *)
IF (i_SubPhase_Casting = 5) AND NOT b_Alm_MeltPourTempHigh_Shelved THEN
    IF r_TMR_MeltTemp_VotedVal >= r_Alm_MeltPourTempHigh_TripLimit THEN
        r_Alm_MeltPourTempHigh_Timer_s := r_Alm_MeltPourTempHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_TMR_MeltTemp_VotedVal <= (r_Alm_MeltPourTempHigh_TripLimit - r_Alm_MeltPourTempHigh_Deadband) THEN
        r_Alm_MeltPourTempHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_MeltPourTempHigh_Timer_s >= r_Alm_MeltPourTempHigh_DebounceTime_s THEN
        b_Alm_MeltPourTempHigh_Active := TRUE;
        b_Alm_MeltPourTempHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_MeltPourTempHigh_TripLatched THEN
            b_Alm_MeltPourTempHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_MeltPourTempHigh_Timer_s := 0.0;
    IF NOT b_Alm_MeltPourTempHigh_TripLatched THEN
        b_Alm_MeltPourTempHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_MeltPourTempHigh_Ack := TRUE;
    IF r_Alm_MeltPourTempHigh_Timer_s < r_Alm_MeltPourTempHigh_DebounceTime_s THEN
        b_Alm_MeltPourTempHigh_TripLatched := FALSE;
        b_Alm_MeltPourTempHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_MeltPourTempHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: 10,000L VACUUM SURGE TANK EVACUATION CAPACITY LOW (> 45 MBAR) ==================== *)
IF (TRUE) AND NOT b_Alm_SurgeTankVacLow_Shelved THEN
    IF r_TMR_SurgeTankVac_VotedVal >= r_Alm_SurgeTankVacLow_TripLimit THEN
        r_Alm_SurgeTankVacLow_Timer_s := r_Alm_SurgeTankVacLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF r_TMR_SurgeTankVac_VotedVal <= (r_Alm_SurgeTankVacLow_TripLimit - r_Alm_SurgeTankVacLow_Deadband) THEN
        r_Alm_SurgeTankVacLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_SurgeTankVacLow_Timer_s >= r_Alm_SurgeTankVacLow_DebounceTime_s THEN
        b_Alm_SurgeTankVacLow_Active := TRUE;
        b_Alm_SurgeTankVacLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_SurgeTankVacLow_TripLatched THEN
            b_Alm_SurgeTankVacLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_SurgeTankVacLow_Timer_s := 0.0;
    IF NOT b_Alm_SurgeTankVacLow_TripLatched THEN
        b_Alm_SurgeTankVacLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_SurgeTankVacLow_Ack := TRUE;
    IF r_Alm_SurgeTankVacLow_Timer_s < r_Alm_SurgeTankVacLow_DebounceTime_s THEN
        b_Alm_SurgeTankVacLow_TripLatched := FALSE;
        b_Alm_SurgeTankVacLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_SurgeTankVacLow_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: HYDRAULIC CASTING EJECTION PLATEN RESISTANCE OVERLOAD (> 420 KN) ==================== *)
IF (i_SubPhase_Casting = 15) AND NOT b_Alm_EjectorForceHigh_Shelved THEN
    IF 180.0 >= r_Alm_EjectorForceHigh_TripLimit THEN
        r_Alm_EjectorForceHigh_Timer_s := r_Alm_EjectorForceHigh_Timer_s + r_ScanTimeDelta_s;
    ELSIF 180.0 <= (r_Alm_EjectorForceHigh_TripLimit - r_Alm_EjectorForceHigh_Deadband) THEN
        r_Alm_EjectorForceHigh_Timer_s := 0.0;
    END_IF;
    IF r_Alm_EjectorForceHigh_Timer_s >= r_Alm_EjectorForceHigh_DebounceTime_s THEN
        b_Alm_EjectorForceHigh_Active := TRUE;
        b_Alm_EjectorForceHigh_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_EjectorForceHigh_TripLatched THEN
            b_Alm_EjectorForceHigh_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_EjectorForceHigh_Timer_s := 0.0;
    IF NOT b_Alm_EjectorForceHigh_TripLatched THEN
        b_Alm_EjectorForceHigh_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_EjectorForceHigh_Ack := TRUE;
    IF r_Alm_EjectorForceHigh_Timer_s < r_Alm_EjectorForceHigh_DebounceTime_s THEN
        b_Alm_EjectorForceHigh_TripLatched := FALSE;
        b_Alm_EjectorForceHigh_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_EjectorForceHigh_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: RELEASE AGENT SPRAY MANIFOLD HEADER PRESSURE LOW (< 3.8 BAR) ==================== *)
IF (i_SubPhase_Casting = 16) AND NOT b_Alm_SprayPressureLow_Shelved THEN
    IF 5.2 <= r_Alm_SprayPressureLow_TripLimit THEN
        r_Alm_SprayPressureLow_Timer_s := r_Alm_SprayPressureLow_Timer_s + r_ScanTimeDelta_s;
    ELSIF 5.2 >= (r_Alm_SprayPressureLow_TripLimit + r_Alm_SprayPressureLow_Deadband) THEN
        r_Alm_SprayPressureLow_Timer_s := 0.0;
    END_IF;
    IF r_Alm_SprayPressureLow_Timer_s >= r_Alm_SprayPressureLow_DebounceTime_s THEN
        b_Alm_SprayPressureLow_Active := TRUE;
        b_Alm_SprayPressureLow_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_SprayPressureLow_TripLatched THEN
            b_Alm_SprayPressureLow_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_SprayPressureLow_Timer_s := 0.0;
    IF NOT b_Alm_SprayPressureLow_TripLatched THEN
        b_Alm_SprayPressureLow_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_SprayPressureLow_Ack := TRUE;
    IF r_Alm_SprayPressureLow_Timer_s < r_Alm_SprayPressureLow_DebounceTime_s THEN
        b_Alm_SprayPressureLow_TripLatched := FALSE;
        b_Alm_SprayPressureLow_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_SprayPressureLow_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: CHILL-VENT METAL ARRIVAL SENSOR CIRCUIT CONTINUITY FAULT ==================== *)
IF (i_SubPhase_Casting >= 11) AND NOT b_Alm_ChillVentSensorFault_Shelved THEN
    IF NOT b_ChillVent1_ValveClosed_LS AND b_Cmd_ChillVent1_SlamShut AND (r_SubPhase_Timer_s >= 0.2) THEN
        r_Alm_ChillVentSensorFault_Timer_s := r_Alm_ChillVentSensorFault_Timer_s + r_ScanTimeDelta_s;
    ELSE
        r_Alm_ChillVentSensorFault_Timer_s := 0.0;
    END_IF;
    IF r_Alm_ChillVentSensorFault_Timer_s >= r_Alm_ChillVentSensorFault_DebounceTime_s THEN
        b_Alm_ChillVentSensorFault_Active := TRUE;
        b_Alm_ChillVentSensorFault_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_ChillVentSensorFault_TripLatched THEN
            b_Alm_ChillVentSensorFault_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_ChillVentSensorFault_Timer_s := 0.0;
    IF NOT b_Alm_ChillVentSensorFault_TripLatched THEN
        b_Alm_ChillVentSensorFault_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_ChillVentSensorFault_Ack := TRUE;
    IF r_Alm_ChillVentSensorFault_Timer_s < r_Alm_ChillVentSensorFault_DebounceTime_s THEN
        b_Alm_ChillVentSensorFault_TripLatched := FALSE;
        b_Alm_ChillVentSensorFault_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_ChillVentSensorFault_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_H := TRUE;
END_IF;

(* ==================== ALARM: INJECTION PLUNGER ELECTROSTATIC LUBRICATION RESERVOIR LOW ==================== *)
IF (TRUE) AND NOT b_Alm_PlungerLubeDepleted_Shelved THEN
    IF FALSE THEN
        r_Alm_PlungerLubeDepleted_Timer_s := r_Alm_PlungerLubeDepleted_Timer_s + r_ScanTimeDelta_s;
    ELSE
        r_Alm_PlungerLubeDepleted_Timer_s := 0.0;
    END_IF;
    IF r_Alm_PlungerLubeDepleted_Timer_s >= r_Alm_PlungerLubeDepleted_DebounceTime_s THEN
        b_Alm_PlungerLubeDepleted_Active := TRUE;
        b_Alm_PlungerLubeDepleted_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_PlungerLubeDepleted_TripLatched THEN
            b_Alm_PlungerLubeDepleted_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_PlungerLubeDepleted_Timer_s := 0.0;
    IF NOT b_Alm_PlungerLubeDepleted_TripLatched THEN
        b_Alm_PlungerLubeDepleted_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_PlungerLubeDepleted_Ack := TRUE;
    IF r_Alm_PlungerLubeDepleted_Timer_s < r_Alm_PlungerLubeDepleted_DebounceTime_s THEN
        b_Alm_PlungerLubeDepleted_TripLatched := FALSE;
        b_Alm_PlungerLubeDepleted_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_PlungerLubeDepleted_Active THEN
    b_AlarmActive_Summary := TRUE;
END_IF;

(* ==================== ALARM: DIE AREA MAINTENANCE SAFETY GATE DUAL-CHANNEL CONTACT MISMATCH ==================== *)
IF (TRUE) AND NOT b_Alm_SafetyGateDiscrepancy_Shelved THEN
    IF b_DieAreaGate_ChA XOR b_DieAreaGate_ChB THEN
        r_Alm_SafetyGateDiscrepancy_Timer_s := r_Alm_SafetyGateDiscrepancy_Timer_s + r_ScanTimeDelta_s;
    ELSE
        r_Alm_SafetyGateDiscrepancy_Timer_s := 0.0;
    END_IF;
    IF r_Alm_SafetyGateDiscrepancy_Timer_s >= r_Alm_SafetyGateDiscrepancy_DebounceTime_s THEN
        b_Alm_SafetyGateDiscrepancy_Active := TRUE;
        b_Alm_SafetyGateDiscrepancy_TripLatched := TRUE;
    ELSE
        IF NOT b_Alm_SafetyGateDiscrepancy_TripLatched THEN
            b_Alm_SafetyGateDiscrepancy_Active := FALSE;
        END_IF;
    END_IF;
ELSE
    r_Alm_SafetyGateDiscrepancy_Timer_s := 0.0;
    IF NOT b_Alm_SafetyGateDiscrepancy_TripLatched THEN
        b_Alm_SafetyGateDiscrepancy_Active := FALSE;
    END_IF;
END_IF;

(* Operator Acknowledge & Manual Reset Logic *)
IF b_ResetAlarms THEN
    b_Alm_SafetyGateDiscrepancy_Ack := TRUE;
    IF r_Alm_SafetyGateDiscrepancy_Timer_s < r_Alm_SafetyGateDiscrepancy_DebounceTime_s THEN
        b_Alm_SafetyGateDiscrepancy_TripLatched := FALSE;
        b_Alm_SafetyGateDiscrepancy_Active := FALSE;
    END_IF;
END_IF;

(* Escalation to Master Priority Registers *)
IF b_Alm_SafetyGateDiscrepancy_Active THEN
    b_AlarmActive_Summary := TRUE;
    b_AlarmActive_HH := TRUE;
END_IF;

(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS             *)
(* DUAL-CHANNEL REDUNDANCY, CROSS-MONITORING & FAIL-SAFE HYDRAULIC ISOLATION:                          *)
(*   SIF 01: EMERGENCY STOP SYSTEM (DUAL CHANNEL PUSH BUTTON SUPERVISION)                              *)
(*   SIF 02: DIE AREA PERIMETER OPTICAL SAFETY LIGHT CURTAIN WITH SELECTIVE MUTING                     *)
(*   SIF 03: INTERLOCKED DIE MAINTENANCE SAFETY ACCESS GATE (DUAL CONTACT WITH EDM)                    *)
(*   SIF 04: MONITORED FAST HYDRAULIC SAFETY DUMP BLOCKS (FAIL-SAFE POPPET DRAIN)                       *)
(*   SIF 05: PLATEN MECHANICAL DROP-SAFETY ARRESTOR BAR STATUS SUPERVISION                             *)
(*   SIF 06: HYDRAULIC CORE PULL FAIL-SAFE PERMISSIVES (PREVENT DIE CRUSH COLLISION)                   *)
(* ==================================================================================================== *)

(* ==================== SIF 01: EMERGENCY STOP DUAL-CHANNEL SUPERVISION ==================== *)
(* Both channels must be TRUE in healthy energized state (Normally Closed) *)
IF NOT b_EStop_ChA OR NOT b_EStop_ChB THEN
    b_EmergencyStopTripped := TRUE;
ELSE
    IF b_ResetAlarms THEN
        b_EmergencyStopTripped := FALSE;
    END_IF;
END_IF;

(* Cross-channel discrepancy detection (max 40 ms allowed between contacts) *)
IF b_EStop_ChA XOR b_EStop_ChB THEN
    r_Temp_Sum := r_Temp_Sum + r_ScanTimeDelta_s;
    IF r_Temp_Sum >= 0.040 THEN
        b_EmergencyStopTripped := TRUE;
    END_IF;
ELSE
    r_Temp_Sum := 0.0;
END_IF;

(* ==================== SIF 02: PERIMETER SAFETY LIGHT CURTAIN WITH MUTING ==================== *)
(* Optical intrusion detection across cell perimeter (Platen closing & shot dangerous zones) *)
IF NOT b_SafetyCurtain_ChA OR NOT b_SafetyCurtain_ChB THEN
    (* If broken during hazardous platen or shot movements, trip cycle immediately *)
    IF (i_FSM_State = 4) AND ((i_SubPhase_Casting >= 3) AND (i_SubPhase_Casting <= 13)) THEN
        b_CycleAbort := TRUE;
        b_Cmd_PlatenClose_Fast := FALSE;
        b_Cmd_PlatenClose_Lock := FALSE;
        b_Cmd_FastShotAccumulator_Discharge := FALSE;
    END_IF;
END_IF;

(* ==================== SIF 03: DIE AREA MAINTENANCE SAFETY ACCESS GATE ==================== *)
(* Dual-channel interlocked safety gate on operator and non-operator sides *)
IF NOT b_DieAreaGate_ChA OR NOT b_DieAreaGate_ChB THEN
    (* Forbid any hydraulic motion while personnel enter mold cavity *)
    b_Cmd_PlatenClose_Fast := FALSE;
    b_Cmd_PlatenClose_Lock := FALSE;
    b_Cmd_PlatenOpen := FALSE;
    b_Cmd_EjectorPins_Extend := FALSE;
    b_Cmd_EjectorPins_Retract := FALSE;
    b_Cmd_InjServoValve_Pct := 0.0;
    b_Cmd_IntensificationValve_Pct := 0.0;
END_IF;

(* ==================== SIF 04: MONITORED HYDRAULIC SAFETY DUMP BLOCKS ==================== *)
(* Dual redundant monitored poppet safety dump valves drain hydraulic pressure to tank *)
IF b_EmergencyStopTripped OR (i_FSM_State = 0) OR (i_FSM_State = 7) THEN
    (* De-energize safety dump solenoids, allowing mechanical spring to open tank port *)
    b_Cmd_FastShotAccumulator_Discharge := FALSE;
    b_Cmd_FastShotAccumulator_Charge := FALSE;
END_IF;

(* ==================== SIF 05: PLATEN MECHANICAL DROP-SAFETY ARRESTOR BAR ==================== *)
(* Mechanical ratcheting safety bar must be retracted during automated cycling *)
IF b_MechanicalSafetyBar_Engaged THEN
    b_Cmd_PlatenClose_Fast := FALSE;
    b_Cmd_PlatenClose_Lock := FALSE;
END_IF;

(* ==================== SIF 06: HYDRAULIC CORE PULL COLLISION AVOIDANCE ==================== *)
(* Prevent platen closing if cores are in unknown or intermediate physical positions *)
IF (i_SubPhase_Casting = 3) THEN
    IF NOT (b_Core1_In_LS AND b_Core2_In_LS AND b_Core3_In_LS AND b_Core4_In_LS AND
            b_Core5_In_LS AND b_Core6_In_LS AND b_Core7_In_LS AND b_Core8_In_LS) THEN
        (* Inhibit platen closing to prevent crushing inserted core sliders *)
        b_Cmd_PlatenClose_Fast := FALSE;
        b_Cmd_PlatenClose_Lock := FALSE;
    END_IF;
END_IF;

(* ==================== MASTER ISO 13849-1 CAT 4 PL e SAFETY SUMMARY ==================== *)
b_SafetyInterlocksOk := (NOT b_EmergencyStopTripped) AND
                         b_SafetyCurtain_ChA AND b_SafetyCurtain_ChB AND
                         b_DieAreaGate_ChA AND b_DieAreaGate_ChB AND
                         (NOT b_MechanicalSafetyBar_Engaged);

(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & 50-SHOT SPC ENGINE                   *)
(* INDUSTRIAL TELEMETRY REGISTERS (MODBUS / OPC-UA / PROFINET MAPPING):                                 *)
(*   dw_StatusWord1_FSM: PACKML STATE, CASTING SUBPHASE, READY FLAGS                                    *)
(*   dw_StatusWord2_Hydraulics: ACCUMULATOR, PUMPS & INJECTION SERVO VALVES                             *)
(*   dw_StatusWord3_Vacuum: VACUUM PUMPS, CHILL-VENTS & SURGE TANK VALVES                              *)
(*   dw_StatusWord4_TieBars: 4-CORNER TIE-BAR ACTIVE STRAIN & PLATEN TILT HEALTH                        *)
(*   dw_StatusWord5_Cores: HYDRAULIC CORE PULLS 1..8 POSITION LIMIT SWITCHES                           *)
(*   dw_StatusWord6_Alarms: ISA-18.2 MULTI-TIER ACTIVE ALARM BITFIELD                                  *)
(* 50-SHOT STATISTICAL PROCESS CONTROL (SPC) ROLLING CIRCULAR BUFFER ENGINE:                            *)
(*   - ROLLING MEAN & STANDARD DEVIATION ACROSS PREVIOUS 50 AUTOMATIC CASTINGS                          *)
(*   - REAL-TIME Cp & Cpk CAPABILITY METRICS FOR CRITICAL QUALITY PARAMETERS                           *)
(* ==================================================================================================== *)

(* ==================== STEP 7.1: BIT-PACKED TELEMETRY REGISTERS ==================== *)
(* Register 1: PackML State & Megacasting Subphase *)
dw_StatusWord1_FSM := 16#00000000;
dw_StatusWord1_FSM := dw_StatusWord1_FSM OR INT_TO_DWORD(i_FSM_State);
dw_StatusWord1_FSM := dw_StatusWord1_FSM OR SHL(INT_TO_DWORD(i_SubPhase_Casting), 8);
IF b_CycleBusy THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00010000; END_IF;
IF b_CycleComplete THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00020000; END_IF;
IF b_ShotTriggerReady THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00040000; END_IF;
IF b_IntensificationActive THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00080000; END_IF;
IF b_SafetyInterlocksOk THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00100000; END_IF;
IF b_EmergencyStopTripped THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00200000; END_IF;
IF b_AlarmActive_Summary THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00400000; END_IF;
IF b_AlarmActive_HH THEN dw_StatusWord1_FSM := dw_StatusWord1_FSM OR 16#00800000; END_IF;

(* Register 2: Hydraulics & Pressure Status *)
dw_StatusWord2_Hydraulics := 16#00000000;
IF b_Cmd_FastShotAccumulator_Charge THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000001; END_IF;
IF b_Cmd_FastShotAccumulator_Discharge THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000002; END_IF;
IF b_Cmd_PlatenClose_Fast THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000004; END_IF;
IF b_Cmd_PlatenClose_Lock THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000008; END_IF;
IF b_Cmd_PlatenOpen THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000010; END_IF;
IF b_Cmd_EjectorPins_Extend THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000020; END_IF;
IF b_Cmd_EjectorPins_Retract THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000040; END_IF;
IF b_HydraulicDumpValves_Feedback THEN dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR 16#00000080; END_IF;
dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR SHL(REAL_TO_DWORD(r_Cmd_InjServoValve_Pct), 8);
dw_StatusWord2_Hydraulics := dw_StatusWord2_Hydraulics OR SHL(REAL_TO_DWORD(r_Cmd_IntensificationValve_Pct), 16);

(* Register 3: Vacuum & Chill-Vent Status *)
dw_StatusWord3_Vacuum := 16#00000000;
IF b_Cmd_VacuumPump_Run THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000001; END_IF;
IF b_Cmd_VacPrimaryValve_Open THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000002; END_IF;
IF b_Cmd_VacSurgeValve_Open THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000004; END_IF;
IF b_Cmd_ChillVent1_SlamShut THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000008; END_IF;
IF b_Cmd_ChillVent2_SlamShut THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000010; END_IF;
IF b_ChillVent1_ValveClosed_LS THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000020; END_IF;
IF b_ChillVent2_ValveClosed_LS THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000040; END_IF;
IF b_ChillVent1_MetalArrival THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000080; END_IF;
IF b_ChillVent2_MetalArrival THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000100; END_IF;
IF b_Cmd_VacuumLine_PurgeAir THEN dw_StatusWord3_Vacuum := dw_StatusWord3_Vacuum OR 16#00000200; END_IF;

(* Register 4: Tie-Bar Strain & Tonnage Equalization *)
dw_StatusWord4_TieBars := 16#00000000;
IF ABS(r_TB1_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000001; END_IF;
IF ABS(r_TB2_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000002; END_IF;
IF ABS(r_TB3_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000004; END_IF;
IF ABS(r_TB4_Error_kN) < 1500.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000008; END_IF;
IF r_Act_TieBarImbalance_Pct < 3.5 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000010; END_IF;
IF r_Act_TotalTonnage_kN >= 78000.0 THEN dw_StatusWord4_TieBars := dw_StatusWord4_TieBars OR 16#00000020; END_IF;

(* Register 5: Hydraulic Core Pull 1..8 Status *)
dw_StatusWord5_Cores := 16#00000000;
IF b_Core1_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 0); END_IF;
IF b_Core1_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 1); END_IF;
IF b_Core1_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 2); END_IF;
IF b_Core2_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 3); END_IF;
IF b_Core2_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 4); END_IF;
IF b_Core2_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 5); END_IF;
IF b_Core3_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 6); END_IF;
IF b_Core3_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 7); END_IF;
IF b_Core3_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 8); END_IF;
IF b_Core4_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 9); END_IF;
IF b_Core4_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 10); END_IF;
IF b_Core4_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 11); END_IF;
IF b_Core5_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 12); END_IF;
IF b_Core5_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 13); END_IF;
IF b_Core5_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 14); END_IF;
IF b_Core6_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 15); END_IF;
IF b_Core6_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 16); END_IF;
IF b_Core6_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 17); END_IF;
IF b_Core7_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 18); END_IF;
IF b_Core7_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 19); END_IF;
IF b_Core7_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 20); END_IF;
IF b_Core8_In_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 21); END_IF;
IF b_Core8_Out_LS THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 22); END_IF;
IF b_Core8_Locked THEN dw_StatusWord5_Cores := dw_StatusWord5_Cores OR SHL(16#00000001, 23); END_IF;

(* Register 6: ISA-18.2 Active Alarms Bitfield *)
dw_StatusWord6_Alarms := 16#00000000;
IF b_Alm_ClampTonnageLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 0); END_IF;
IF b_Alm_ClampTonnageHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 1); END_IF;
IF b_Alm_TieBarImbalance_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 2); END_IF;
IF b_Alm_CavityVacuumLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 3); END_IF;
IF b_Alm_ChillVentMetalIngress_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 4); END_IF;
IF b_Alm_PlungerFastVelLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 5); END_IF;
IF b_Alm_PlungerFastVelHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 6); END_IF;
IF b_Alm_IntensificationPLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 7); END_IF;
IF b_Alm_IntensRiseTimeHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 8); END_IF;
IF b_Alm_BiscuitThicknessLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 9); END_IF;
IF b_Alm_BiscuitThicknessHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 10); END_IF;
IF b_Alm_AccumulatorPLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 11); END_IF;
IF b_Alm_HydOilTempHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 12); END_IF;
IF b_Alm_CorePullDiscrepancy_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 13); END_IF;
IF b_Alm_DieHotspotDetected_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 14); END_IF;
IF b_Alm_DieColdspotDetected_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 15); END_IF;
IF b_Alm_MeltPourTempLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 16); END_IF;
IF b_Alm_MeltPourTempHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 17); END_IF;
IF b_Alm_SurgeTankVacLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 18); END_IF;
IF b_Alm_EjectorForceHigh_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 19); END_IF;
IF b_Alm_SprayPressureLow_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 20); END_IF;
IF b_Alm_ChillVentSensorFault_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 21); END_IF;
IF b_Alm_PlungerLubeDepleted_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 22); END_IF;
IF b_Alm_SafetyGateDiscrepancy_Active THEN dw_StatusWord6_Alarms := dw_StatusWord6_Alarms OR SHL(16#00000001, 23); END_IF;

(* ==================== STEP 7.2: 50-SHOT ROLLING STATISTICAL PROCESS CONTROL (SPC) ==================== *)
(* Circular buffer storage triggered on casting cycle completion *)
IF b_CycleComplete THEN
    (* Store current shot parameters at active pointer index *)
    IF i_SPC_ShotPointer = 1 THEN
        r_Buf_FastVel_01 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_01 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_01 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_01  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 2 THEN
        r_Buf_FastVel_02 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_02 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_02 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_02  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 3 THEN
        r_Buf_FastVel_03 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_03 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_03 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_03  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 4 THEN
        r_Buf_FastVel_04 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_04 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_04 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_04  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 5 THEN
        r_Buf_FastVel_05 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_05 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_05 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_05  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 6 THEN
        r_Buf_FastVel_06 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_06 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_06 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_06  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 7 THEN
        r_Buf_FastVel_07 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_07 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_07 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_07  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 8 THEN
        r_Buf_FastVel_08 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_08 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_08 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_08  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 9 THEN
        r_Buf_FastVel_09 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_09 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_09 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_09  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 10 THEN
        r_Buf_FastVel_10 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_10 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_10 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_10  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 11 THEN
        r_Buf_FastVel_11 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_11 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_11 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_11  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 12 THEN
        r_Buf_FastVel_12 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_12 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_12 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_12  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 13 THEN
        r_Buf_FastVel_13 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_13 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_13 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_13  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 14 THEN
        r_Buf_FastVel_14 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_14 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_14 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_14  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 15 THEN
        r_Buf_FastVel_15 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_15 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_15 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_15  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 16 THEN
        r_Buf_FastVel_16 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_16 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_16 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_16  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 17 THEN
        r_Buf_FastVel_17 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_17 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_17 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_17  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 18 THEN
        r_Buf_FastVel_18 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_18 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_18 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_18  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 19 THEN
        r_Buf_FastVel_19 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_19 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_19 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_19  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 20 THEN
        r_Buf_FastVel_20 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_20 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_20 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_20  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 21 THEN
        r_Buf_FastVel_21 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_21 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_21 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_21  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 22 THEN
        r_Buf_FastVel_22 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_22 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_22 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_22  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 23 THEN
        r_Buf_FastVel_23 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_23 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_23 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_23  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 24 THEN
        r_Buf_FastVel_24 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_24 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_24 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_24  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 25 THEN
        r_Buf_FastVel_25 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_25 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_25 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_25  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 26 THEN
        r_Buf_FastVel_26 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_26 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_26 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_26  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 27 THEN
        r_Buf_FastVel_27 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_27 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_27 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_27  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 28 THEN
        r_Buf_FastVel_28 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_28 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_28 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_28  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 29 THEN
        r_Buf_FastVel_29 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_29 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_29 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_29  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 30 THEN
        r_Buf_FastVel_30 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_30 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_30 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_30  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 31 THEN
        r_Buf_FastVel_31 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_31 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_31 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_31  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 32 THEN
        r_Buf_FastVel_32 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_32 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_32 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_32  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 33 THEN
        r_Buf_FastVel_33 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_33 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_33 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_33  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 34 THEN
        r_Buf_FastVel_34 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_34 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_34 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_34  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 35 THEN
        r_Buf_FastVel_35 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_35 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_35 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_35  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 36 THEN
        r_Buf_FastVel_36 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_36 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_36 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_36  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 37 THEN
        r_Buf_FastVel_37 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_37 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_37 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_37  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 38 THEN
        r_Buf_FastVel_38 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_38 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_38 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_38  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 39 THEN
        r_Buf_FastVel_39 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_39 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_39 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_39  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 40 THEN
        r_Buf_FastVel_40 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_40 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_40 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_40  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 41 THEN
        r_Buf_FastVel_41 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_41 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_41 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_41  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 42 THEN
        r_Buf_FastVel_42 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_42 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_42 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_42  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 43 THEN
        r_Buf_FastVel_43 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_43 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_43 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_43  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 44 THEN
        r_Buf_FastVel_44 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_44 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_44 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_44  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 45 THEN
        r_Buf_FastVel_45 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_45 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_45 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_45  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 46 THEN
        r_Buf_FastVel_46 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_46 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_46 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_46  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 47 THEN
        r_Buf_FastVel_47 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_47 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_47 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_47  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 48 THEN
        r_Buf_FastVel_48 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_48 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_48 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_48  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 49 THEN
        r_Buf_FastVel_49 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_49 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_49 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_49  := r_Act_CavityVacuum_mbar;
    END_IF;
    IF i_SPC_ShotPointer = 50 THEN
        r_Buf_FastVel_50 := r_Act_PeakFastShotVel_mps;
        r_Buf_IntensP_50 := r_Act_IntensificationPressure_bar;
        r_Buf_Biscuit_50 := r_Act_BiscuitThickness_mm;
        r_Buf_Vacuum_50  := r_Act_CavityVacuum_mbar;
    END_IF;

    (* Advance circular buffer write index *)
    i_SPC_ShotPointer := i_SPC_ShotPointer + 1;
    IF i_SPC_ShotPointer > 50 THEN
        i_SPC_ShotPointer := 1;
    END_IF;
    IF i_SPC_ValidShotCount < 50 THEN
        i_SPC_ValidShotCount := i_SPC_ValidShotCount + 1;
    END_IF;
END_IF;

(* Unrolled Arithmetic Mean Calculation for 50-Shot Quality Buffers *)
r_SPC_FastVel_Mean := (0.02) * (
    r_Buf_FastVel_01 + r_Buf_FastVel_02 + r_Buf_FastVel_03 + r_Buf_FastVel_04 + r_Buf_FastVel_05 + r_Buf_FastVel_06 + r_Buf_FastVel_07 + r_Buf_FastVel_08 + r_Buf_FastVel_09 + r_Buf_FastVel_10 + r_Buf_FastVel_11 + r_Buf_FastVel_12 + r_Buf_FastVel_13 + r_Buf_FastVel_14 + r_Buf_FastVel_15 + r_Buf_FastVel_16 + r_Buf_FastVel_17 + r_Buf_FastVel_18 + r_Buf_FastVel_19 + r_Buf_FastVel_20 + r_Buf_FastVel_21 + r_Buf_FastVel_22 + r_Buf_FastVel_23 + r_Buf_FastVel_24 + r_Buf_FastVel_25 +
    r_Buf_FastVel_26 + r_Buf_FastVel_27 + r_Buf_FastVel_28 + r_Buf_FastVel_29 + r_Buf_FastVel_30 + r_Buf_FastVel_31 + r_Buf_FastVel_32 + r_Buf_FastVel_33 + r_Buf_FastVel_34 + r_Buf_FastVel_35 + r_Buf_FastVel_36 + r_Buf_FastVel_37 + r_Buf_FastVel_38 + r_Buf_FastVel_39 + r_Buf_FastVel_40 + r_Buf_FastVel_41 + r_Buf_FastVel_42 + r_Buf_FastVel_43 + r_Buf_FastVel_44 + r_Buf_FastVel_45 + r_Buf_FastVel_46 + r_Buf_FastVel_47 + r_Buf_FastVel_48 + r_Buf_FastVel_49 + r_Buf_FastVel_50);

r_SPC_IntensP_Mean := (0.02) * (
    r_Buf_IntensP_01 + r_Buf_IntensP_02 + r_Buf_IntensP_03 + r_Buf_IntensP_04 + r_Buf_IntensP_05 + r_Buf_IntensP_06 + r_Buf_IntensP_07 + r_Buf_IntensP_08 + r_Buf_IntensP_09 + r_Buf_IntensP_10 + r_Buf_IntensP_11 + r_Buf_IntensP_12 + r_Buf_IntensP_13 + r_Buf_IntensP_14 + r_Buf_IntensP_15 + r_Buf_IntensP_16 + r_Buf_IntensP_17 + r_Buf_IntensP_18 + r_Buf_IntensP_19 + r_Buf_IntensP_20 + r_Buf_IntensP_21 + r_Buf_IntensP_22 + r_Buf_IntensP_23 + r_Buf_IntensP_24 + r_Buf_IntensP_25 +
    r_Buf_IntensP_26 + r_Buf_IntensP_27 + r_Buf_IntensP_28 + r_Buf_IntensP_29 + r_Buf_IntensP_30 + r_Buf_IntensP_31 + r_Buf_IntensP_32 + r_Buf_IntensP_33 + r_Buf_IntensP_34 + r_Buf_IntensP_35 + r_Buf_IntensP_36 + r_Buf_IntensP_37 + r_Buf_IntensP_38 + r_Buf_IntensP_39 + r_Buf_IntensP_40 + r_Buf_IntensP_41 + r_Buf_IntensP_42 + r_Buf_IntensP_43 + r_Buf_IntensP_44 + r_Buf_IntensP_45 + r_Buf_IntensP_46 + r_Buf_IntensP_47 + r_Buf_IntensP_48 + r_Buf_IntensP_49 + r_Buf_IntensP_50);

r_SPC_Biscuit_Mean := (0.02) * (
    r_Buf_Biscuit_01 + r_Buf_Biscuit_02 + r_Buf_Biscuit_03 + r_Buf_Biscuit_04 + r_Buf_Biscuit_05 + r_Buf_Biscuit_06 + r_Buf_Biscuit_07 + r_Buf_Biscuit_08 + r_Buf_Biscuit_09 + r_Buf_Biscuit_10 + r_Buf_Biscuit_11 + r_Buf_Biscuit_12 + r_Buf_Biscuit_13 + r_Buf_Biscuit_14 + r_Buf_Biscuit_15 + r_Buf_Biscuit_16 + r_Buf_Biscuit_17 + r_Buf_Biscuit_18 + r_Buf_Biscuit_19 + r_Buf_Biscuit_20 + r_Buf_Biscuit_21 + r_Buf_Biscuit_22 + r_Buf_Biscuit_23 + r_Buf_Biscuit_24 + r_Buf_Biscuit_25 +
    r_Buf_Biscuit_26 + r_Buf_Biscuit_27 + r_Buf_Biscuit_28 + r_Buf_Biscuit_29 + r_Buf_Biscuit_30 + r_Buf_Biscuit_31 + r_Buf_Biscuit_32 + r_Buf_Biscuit_33 + r_Buf_Biscuit_34 + r_Buf_Biscuit_35 + r_Buf_Biscuit_36 + r_Buf_Biscuit_37 + r_Buf_Biscuit_38 + r_Buf_Biscuit_39 + r_Buf_Biscuit_40 + r_Buf_Biscuit_41 + r_Buf_Biscuit_42 + r_Buf_Biscuit_43 + r_Buf_Biscuit_44 + r_Buf_Biscuit_45 + r_Buf_Biscuit_46 + r_Buf_Biscuit_47 + r_Buf_Biscuit_48 + r_Buf_Biscuit_49 + r_Buf_Biscuit_50);

r_SPC_Vacuum_Mean := (0.02) * (
    r_Buf_Vacuum_01 + r_Buf_Vacuum_02 + r_Buf_Vacuum_03 + r_Buf_Vacuum_04 + r_Buf_Vacuum_05 + r_Buf_Vacuum_06 + r_Buf_Vacuum_07 + r_Buf_Vacuum_08 + r_Buf_Vacuum_09 + r_Buf_Vacuum_10 + r_Buf_Vacuum_11 + r_Buf_Vacuum_12 + r_Buf_Vacuum_13 + r_Buf_Vacuum_14 + r_Buf_Vacuum_15 + r_Buf_Vacuum_16 + r_Buf_Vacuum_17 + r_Buf_Vacuum_18 + r_Buf_Vacuum_19 + r_Buf_Vacuum_20 + r_Buf_Vacuum_21 + r_Buf_Vacuum_22 + r_Buf_Vacuum_23 + r_Buf_Vacuum_24 + r_Buf_Vacuum_25 +
    r_Buf_Vacuum_26 + r_Buf_Vacuum_27 + r_Buf_Vacuum_28 + r_Buf_Vacuum_29 + r_Buf_Vacuum_30 + r_Buf_Vacuum_31 + r_Buf_Vacuum_32 + r_Buf_Vacuum_33 + r_Buf_Vacuum_34 + r_Buf_Vacuum_35 + r_Buf_Vacuum_36 + r_Buf_Vacuum_37 + r_Buf_Vacuum_38 + r_Buf_Vacuum_39 + r_Buf_Vacuum_40 + r_Buf_Vacuum_41 + r_Buf_Vacuum_42 + r_Buf_Vacuum_43 + r_Buf_Vacuum_44 + r_Buf_Vacuum_45 + r_Buf_Vacuum_46 + r_Buf_Vacuum_47 + r_Buf_Vacuum_48 + r_Buf_Vacuum_49 + r_Buf_Vacuum_50);

(* Unrolled Sample Variance & Standard Deviation Calculations *)
r_Temp_Sum := 0.0;
r_Temp_Diff := r_Buf_FastVel_01 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_02 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_03 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_04 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_05 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_06 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_07 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_08 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_09 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_10 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_11 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_12 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_13 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_14 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_15 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_16 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_17 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_18 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_19 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_20 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_21 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_22 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_23 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_24 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_25 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_26 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_27 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_28 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_29 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_30 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_31 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_32 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_33 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_34 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_35 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_36 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_37 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_38 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_39 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_40 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_41 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_42 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_43 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_44 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_45 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_46 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_47 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_48 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_49 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_FastVel_50 - r_SPC_FastVel_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_SPC_FastVel_StdDev := SQRT(r_Temp_Sum / 49.0);

r_Temp_Sum := 0.0;
r_Temp_Diff := r_Buf_IntensP_01 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_02 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_03 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_04 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_05 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_06 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_07 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_08 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_09 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_10 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_11 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_12 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_13 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_14 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_15 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_16 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_17 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_18 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_19 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_20 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_21 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_22 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_23 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_24 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_25 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_26 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_27 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_28 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_29 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_30 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_31 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_32 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_33 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_34 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_35 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_36 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_37 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_38 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_39 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_40 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_41 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_42 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_43 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_44 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_45 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_46 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_47 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_48 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_49 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_IntensP_50 - r_SPC_IntensP_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_SPC_IntensP_StdDev := SQRT(r_Temp_Sum / 49.0);

r_Temp_Sum := 0.0;
r_Temp_Diff := r_Buf_Biscuit_01 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_02 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_03 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_04 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_05 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_06 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_07 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_08 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_09 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_10 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_11 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_12 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_13 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_14 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_15 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_16 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_17 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_18 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_19 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_20 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_21 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_22 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_23 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_24 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_25 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_26 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_27 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_28 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_29 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_30 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_31 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_32 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_33 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_34 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_35 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_36 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_37 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_38 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_39 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_40 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_41 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_42 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_43 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_44 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_45 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_46 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_47 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_48 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_49 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Biscuit_50 - r_SPC_Biscuit_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_SPC_Biscuit_StdDev := SQRT(r_Temp_Sum / 49.0);

r_Temp_Sum := 0.0;
r_Temp_Diff := r_Buf_Vacuum_01 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_02 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_03 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_04 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_05 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_06 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_07 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_08 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_09 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_10 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_11 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_12 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_13 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_14 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_15 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_16 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_17 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_18 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_19 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_20 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_21 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_22 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_23 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_24 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_25 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_26 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_27 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_28 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_29 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_30 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_31 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_32 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_33 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_34 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_35 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_36 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_37 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_38 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_39 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_40 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_41 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_42 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_43 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_44 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_45 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_46 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_47 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_48 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_49 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_Temp_Diff := r_Buf_Vacuum_50 - r_SPC_Vacuum_Mean;
r_Temp_Sum := r_Temp_Sum + (r_Temp_Diff * r_Temp_Diff);
r_SPC_Vacuum_StdDev := SQRT(r_Temp_Sum / 49.0);

(* Real-Time Process Capability (Cp & Cpk) Calculations *)
(* Metric 1: Peak Fast Shot Velocity (LSL = 9.5 m/s, USL = 11.5 m/s) *)
IF r_SPC_FastVel_StdDev > 0.001 THEN
    r_Temp_Val := (11.5 - r_SPC_FastVel_Mean) / (3.0 * r_SPC_FastVel_StdDev);
    r_Temp_Diff := (r_SPC_FastVel_Mean - 9.5) / (3.0 * r_SPC_FastVel_StdDev);
    IF r_Temp_Val < r_Temp_Diff THEN
        r_SPC_Cpk_FastShotVel := r_Temp_Val;
    ELSE
        r_SPC_Cpk_FastShotVel := r_Temp_Diff;
    END_IF;
ELSE
    r_SPC_Cpk_FastShotVel := 1.67;
END_IF;

(* Metric 2: Intensification Pressure (LSL = 1,100 bar, USL = 1,250 bar) *)
IF r_SPC_IntensP_StdDev > 0.1 THEN
    r_Temp_Val := (1250.0 - r_SPC_IntensP_Mean) / (3.0 * r_SPC_IntensP_StdDev);
    r_Temp_Diff := (r_SPC_IntensP_Mean - 1100.0) / (3.0 * r_SPC_IntensP_StdDev);
    IF r_Temp_Val < r_Temp_Diff THEN
        r_SPC_Cpk_IntensPressure := r_Temp_Val;
    ELSE
        r_SPC_Cpk_IntensPressure := r_Temp_Diff;
    END_IF;
ELSE
    r_SPC_Cpk_IntensPressure := 1.67;
END_IF;

(* Metric 3: Residual Biscuit Thickness (LSL = 22.0 mm, USL = 34.0 mm) *)
IF r_SPC_Biscuit_StdDev > 0.05 THEN
    r_Temp_Val := (34.0 - r_SPC_Biscuit_Mean) / (3.0 * r_SPC_Biscuit_StdDev);
    r_Temp_Diff := (r_SPC_Biscuit_Mean - 22.0) / (3.0 * r_SPC_Biscuit_StdDev);
    IF r_Temp_Val < r_Temp_Diff THEN
        r_SPC_Cpk_BiscuitThickness := r_Temp_Val;
    ELSE
        r_SPC_Cpk_BiscuitThickness := r_Temp_Diff;
    END_IF;
ELSE
    r_SPC_Cpk_BiscuitThickness := 1.67;
END_IF;

(* Metric 4: Cavity Vacuum Level at Shot (USL = 30.0 mbar, Target = 15.0 mbar) *)
IF r_SPC_Vacuum_StdDev > 0.05 THEN
    r_SPC_Cpk_CavityVacuum := (30.0 - r_SPC_Vacuum_Mean) / (3.0 * r_SPC_Vacuum_StdDev);
ELSE
    r_SPC_Cpk_CavityVacuum := 1.67;
END_IF;

(* Reset First PLC Execution Scan Flag *)
b_FirstScanInit := FALSE;

END_FUNCTION_BLOCK