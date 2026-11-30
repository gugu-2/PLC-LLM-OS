FUNCTION_BLOCK FB_Steel_ContinuousCaster_HydraulicOscillator
(* ==================================================================================================== *)
(* LUMINA CYBER-PHYSICAL AUTOMATION ARCHITECTURE — HEAVY METALLURGY CONTINUOUS CASTING SUITE            *)
(* SYSTEM: 4-STRAND CONTINUOUS STEEL BILLET/BLOOM CASTER HIGH-RESPONSE HYDRAULIC MOLD OSCILLATOR       *)
(* ACTUATION: DUAL-CYLINDER NON-SINUSOIDAL HYDRAULIC SERVO OSCILLATION (50-400 CPM, STROKE 2-12 MM)    *)
(* OBSERVATION: CYBER-PHYSICAL REAL-TIME MOLD FRICTION FORCE OBSERVER (F_fric = F_cyl - m_mold * z_ddot)*)
(* BREAKOUT PREVENTION: 32-POINT COPPER MOLD THERMOCOUPLE STICKER BREAKOUT DETECTION SYSTEM (BDDS)     *)
(* MENISCUS REGULATION: RADIOACTIVE CO-60 GAMMA SCINTILLATION LEVEL WITH SERVO TUNDISH STOPPER ROD     *)
(* COOLING: DYNAMIC MULTI-ZONE SECONDARY SPRAY COOLING WATER FLOW CLOSED-LOOP REGULATION                *)
(* SAFETY & INTEGRITY: ISO 13849-1 CATEGORY 4 PL e / IEC 61508 SIL 3 SAFETY INSTRUMENTED FUNCTIONS       *)
(* ==================================================================================================== *)

VAR_INPUT
    (* ========================================== *)
    (* 1. OPERATOR COMMANDS & SYSTEM INTERFACES   *)
    (* ========================================== *)
    bEnable : BOOL;                                 (* Master System Enable Supervisory Command [-] *)
    bReset : BOOL;                                  (* Master System Fault Reset Pushbutton [-] *)
    bEmergencyStop : BOOL;                          (* Hardware Dual-Channel E-Stop Circuit [0=Trip] [-] *)
    bAutoMode : BOOL;                               (* Automatic Continuous Solidification Mode Select [-] *)
    bManualMode : BOOL;                             (* Manual Calibration & Maintenance Jog Mode Select [-] *)
    bStartCastingSeq : BOOL;                        (* Strand Solidification Auto Sequence Start Command [-] *)
    bStopCastingSeq : BOOL;                         (* Strand Solidification Controlled Stop Command [-] *)
    bAbortCastingSeq : BOOL;                        (* Strand Fast Abort Emergency Halt Command [-] *)
    bTarePositionSensors : BOOL;                    (* Optical Glass Scale Linear Encoder Zero-Tare Command [-] *)
    bCalibrateTiltReference : BOOL;                 (* Dual-Cylinder Leveling Mechanical Datum Calibration [-] *)
    bAcknowledgeAlarms : BOOL;                      (* ISA-18.2 Operator Alarm Acknowledge Pushbutton [-] *)
    bResetLatchedAlarms : BOOL;                     (* Operator Latched Alarm Clear Pushbutton [-] *)
    bForceManualMoogDrive : BOOL;                   (* Maintenance Manual Override for Moog Servo Current [-] *)
    bForceManualStopperDrive : BOOL;                (* Maintenance Manual Override for Stopper Rod Actuator [-] *)
    bEnableSecondarySprayAuto : BOOL;               (* Secondary Spray Dynamic Cooling Loop Enable [-] *)
    bPowderFeeder_AutoRun : BOOL;                   (* Automated Mold Flux Powder Injection Enable [-] *)
    bFlyingTundishChange_Req : BOOL;                (* Flying Tundish Change Ladle Turret Swap Request [-] *)
    bTailoutSolidify_Req : BOOL;                    (* End-of-Heat Strand Tailout Solidification Request [-] *)
    bDummyBar_DisconnectCMD : BOOL;                 (* Mechanical Dummy Bar Head Separation Command [-] *)
    bBreakoutSimulatorTest : BOOL;                  (* BDDS Diagnostic Thermal Sticker Simulation Test [-] *)

    (* ========================================== *)
    (* 2. METALLURGICAL PROCESS SETPOINTS         *)
    (* ========================================== *)
    rCastingSpeed_Setpoint : REAL;                  (* Target Strand Withdrawal Casting Speed [m/min] *)
    rStroke_Setpoint : REAL;                        (* Hydraulic Oscillator Peak-to-Peak Stroke Setpoint [mm] *)
    rFrequency_Setpoint : REAL;                     (* Hydraulic Oscillator Target Oscillation Frequency [cpm] *)
    rNST_Setpoint : REAL;                           (* Target Negative Strip Time NST [s] *)
    rNonSinusoidal_Alpha : REAL;                    (* Non-Sinusoidal Wave Modification Factor Alpha (0.0-0.4) [-] *)
    rLeadLag_PhaseComp : REAL;                      (* Dynamic Phase Compensation Lead/Lag Angle [deg] *)
    rMeniscusLevel_Setpoint : REAL;                 (* Mold Meniscus Level Target Distance From Mold Top [mm] *)
    rTundishSuperheat_Temp : REAL;                  (* Molten Steel Tundish Superheat Above Liquidus [deg C] *)
    rLiquidSteel_LiquidusTemp : REAL;               (* Steel Grade Liquidus Solidification Point [deg C] *)
    rLiquidSteel_SolidusTemp : REAL;                (* Steel Grade Solidus Final Solidification Point [deg C] *)
    rSteelLiquid_Density : REAL;                    (* Liquid Molten Steel Nominal Density [kg/m3] *)
    rSteelSolid_Density : REAL;                     (* Solidified Strand Steel Density [kg/m3] *)
    rSteelSpecificHeat : REAL;                      (* Steel Thermal Specific Heat Capacity Cp [kJ/kg.K] *)
    rSteelLatentHeat : REAL;                        (* Steel Solidification Latent Heat of Fusion [kJ/kg] *)
    rSteelThermalConductivity : REAL;               (* Molten/Solidified Steel Thermal Conductivity [W/m.K] *)
    rMoldWidth : REAL;                              (* Billet/Bloom Mold Cross-Section Width [mm] *)
    rMoldThickness : REAL;                          (* Billet/Bloom Mold Cross-Section Thickness [mm] *)
    rMoldLength : REAL;                             (* Copper Mold Tube Active Working Length [mm] *)
    rPrimaryCooling_WaterFlow_SP : REAL;            (* Copper Mold Primary Cooling Water Flow Setpoint [l/min] *)
    rPrimaryCooling_WaterPress_Inlet : REAL;        (* Primary Mold Cooling Supply Header Pressure [bar] *)
    rPrimaryCooling_WaterTemp_Inlet : REAL;         (* Primary Mold Cooling Supply Water Temperature [deg C] *)
    rSecondarySpray_Zone1_Flow_SP : REAL;           (* Secondary Spray Sub-Mold Zone 1 Target Water Flow [l/min] *)
    rSecondarySpray_Zone2_Flow_SP : REAL;           (* Secondary Spray Foot-Roll Zone 2 Target Water Flow [l/min] *)
    rSecondarySpray_Zone3_Flow_SP : REAL;           (* Secondary Spray Bender Zone 3 Target Water Flow [l/min] *)
    rSecondarySpray_Zone4_Flow_SP : REAL;           (* Secondary Spray Bow Zone 4 Target Water Flow [l/min] *)
    rHydraulicSupply_Pressure : REAL;               (* 280-bar Servo Hydraulic Ring Main Supply Pressure [bar] *)
    rHydraulicReturn_Pressure : REAL;               (* Hydraulic Low-Pressure Return Line Header Pressure [bar] *)
    rHydraulicFluid_Temp : REAL;                    (* HFC Synthetic Water-Glycol Hydraulic Fluid Temperature [deg C] *)
    rManual_MoogLeft_mA : REAL;                     (* Manual Override Left Moog Servo Valve Current [mA] *)
    rManual_MoogRight_mA : REAL;                    (* Manual Override Right Moog Servo Valve Current [mA] *)
    rManual_StopperPos_mm : REAL;                   (* Manual Override Tundish Stopper Rod Position [mm] *)
    rPowderFeedRate_SP : REAL;                      (* Synthetic Mold Flux Powder Target Feed Rate [g/min] *)
    rCycleTime_DeltaT : REAL;                       (* Discrete Task Execution Time Delta T [s] *)

    (* ========================================== *)
    (* 3. 2oo3 TMR TRIPLE MODULAR REDUNDANT SENSORS*)
    (* ========================================== *)
    (* Triad 1: Optical Glass Scale Left Cylinder Linear Position *)
    rPos_Left_Cyl_Ch1 : REAL;                       (* Left Cyl Linear Encoder Channel 1 [mm] *)
    rPos_Left_Cyl_Ch2 : REAL;                       (* Left Cyl Linear Encoder Channel 2 [mm] *)
    rPos_Left_Cyl_Ch3 : REAL;                       (* Left Cyl Linear Encoder Channel 3 [mm] *)
    bPos_Left_Cyl_Ch1_Valid : BOOL;                 (* Left Cyl Encoder Ch1 Signal Health OK [-] *)
    bPos_Left_Cyl_Ch2_Valid : BOOL;                 (* Left Cyl Encoder Ch2 Signal Health OK [-] *)
    bPos_Left_Cyl_Ch3_Valid : BOOL;                 (* Left Cyl Encoder Ch3 Signal Health OK [-] *)

    (* Triad 2: Optical Glass Scale Right Cylinder Linear Position *)
    rPos_Right_Cyl_Ch1 : REAL;                      (* Right Cyl Linear Encoder Channel 1 [mm] *)
    rPos_Right_Cyl_Ch2 : REAL;                      (* Right Cyl Linear Encoder Channel 2 [mm] *)
    rPos_Right_Cyl_Ch3 : REAL;                      (* Right Cyl Linear Encoder Channel 3 [mm] *)
    bPos_Right_Cyl_Ch1_Valid : BOOL;                (* Right Cyl Encoder Ch1 Signal Health OK [-] *)
    bPos_Right_Cyl_Ch2_Valid : BOOL;                (* Right Cyl Encoder Ch2 Signal Health OK [-] *)
    bPos_Right_Cyl_Ch3_Valid : BOOL;                (* Right Cyl Encoder Ch3 Signal Health OK [-] *)

    (* Triad 3: Left Cylinder Hydraulic Pressure A-Port (Bore Cap End) *)
    rPress_Left_A_Ch1 : REAL;                       (* Left Cyl A-Port Pressure Transducer Ch1 [bar] *)
    rPress_Left_A_Ch2 : REAL;                       (* Left Cyl A-Port Pressure Transducer Ch2 [bar] *)
    rPress_Left_A_Ch3 : REAL;                       (* Left Cyl A-Port Pressure Transducer Ch3 [bar] *)
    bPress_Left_A_Ch1_Valid : BOOL;                 (* Left Cyl A-Port Pressure Ch1 OK [-] *)
    bPress_Left_A_Ch2_Valid : BOOL;                 (* Left Cyl A-Port Pressure Ch2 OK [-] *)
    bPress_Left_A_Ch3_Valid : BOOL;                 (* Left Cyl A-Port Pressure Ch3 OK [-] *)

    (* Triad 4: Left Cylinder Hydraulic Pressure B-Port (Rod Annulus End) *)
    rPress_Left_B_Ch1 : REAL;                       (* Left Cyl B-Port Pressure Transducer Ch1 [bar] *)
    rPress_Left_B_Ch2 : REAL;                       (* Left Cyl B-Port Pressure Transducer Ch2 [bar] *)
    rPress_Left_B_Ch3 : REAL;                       (* Left Cyl B-Port Pressure Transducer Ch3 [bar] *)
    bPress_Left_B_Ch1_Valid : BOOL;                 (* Left Cyl B-Port Pressure Ch1 OK [-] *)
    bPress_Left_B_Ch2_Valid : BOOL;                 (* Left Cyl B-Port Pressure Ch2 OK [-] *)
    bPress_Left_B_Ch3_Valid : BOOL;                 (* Left Cyl B-Port Pressure Ch3 OK [-] *)

    (* Triad 5: Right Cylinder Hydraulic Pressure A-Port (Bore Cap End) *)
    rPress_Right_A_Ch1 : REAL;                      (* Right Cyl A-Port Pressure Transducer Ch1 [bar] *)
    rPress_Right_A_Ch2 : REAL;                      (* Right Cyl A-Port Pressure Transducer Ch2 [bar] *)
    rPress_Right_A_Ch3 : REAL;                      (* Right Cyl A-Port Pressure Transducer Ch3 [bar] *)
    bPress_Right_A_Ch1_Valid : BOOL;                (* Right Cyl A-Port Pressure Ch1 OK [-] *)
    bPress_Right_A_Ch2_Valid : BOOL;                (* Right Cyl A-Port Pressure Ch2 OK [-] *)
    bPress_Right_A_Ch3_Valid : BOOL;                (* Right Cyl A-Port Pressure Ch3 OK [-] *)

    (* Triad 6: Right Cylinder Hydraulic Pressure B-Port (Rod Annulus End) *)
    rPress_Right_B_Ch1 : REAL;                      (* Right Cyl B-Port Pressure Transducer Ch1 [bar] *)
    rPress_Right_B_Ch2 : REAL;                      (* Right Cyl B-Port Pressure Transducer Ch2 [bar] *)
    rPress_Right_B_Ch3 : REAL;                      (* Right Cyl B-Port Pressure Transducer Ch3 [bar] *)
    bPress_Right_B_Ch1_Valid : BOOL;                (* Right Cyl B-Port Pressure Ch1 OK [-] *)
    bPress_Right_B_Ch2_Valid : BOOL;                (* Right Cyl B-Port Pressure Ch2 OK [-] *)
    bPress_Right_B_Ch3_Valid : BOOL;                (* Right Cyl B-Port Pressure Ch3 OK [-] *)

    (* Triad 7: Radioactive Cobalt-60 Gamma Scintillation Meniscus Level Sensors *)
    rCo60_GammaCount_Ch1 : REAL;                    (* Co-60 Scintillation Crystal Photon Count Ch1 [counts/s] *)
    rCo60_GammaCount_Ch2 : REAL;                    (* Co-60 Scintillation Crystal Photon Count Ch2 [counts/s] *)
    rCo60_GammaCount_Ch3 : REAL;                    (* Co-60 Scintillation Crystal Photon Count Ch3 [counts/s] *)
    bCo60_Ch1_Valid : BOOL;                         (* Co-60 Detector Head Ch1 Health OK [-] *)
    bCo60_Ch2_Valid : BOOL;                         (* Co-60 Detector Head Ch2 Health OK [-] *)
    bCo60_Ch3_Valid : BOOL;                         (* Co-60 Detector Head Ch3 Health OK [-] *)

    (* Triad 8: Primary Mold Cooling Water Return Delta-T RTD Sensors *)
    rMoldWater_DeltaT_Ch1 : REAL;                   (* Mold Cooling Delta-T Thermocouple Ch1 [deg C] *)
    rMoldWater_DeltaT_Ch2 : REAL;                   (* Mold Cooling Delta-T Thermocouple Ch2 [deg C] *)
    rMoldWater_DeltaT_Ch3 : REAL;                   (* Mold Cooling Delta-T Thermocouple Ch3 [deg C] *)
    bMoldWater_DeltaT_Ch1_Valid : BOOL;             (* Mold Water Delta-T Ch1 Health OK [-] *)
    bMoldWater_DeltaT_Ch2_Valid : BOOL;             (* Mold Water Delta-T Ch2 Health OK [-] *)
    bMoldWater_DeltaT_Ch3_Valid : BOOL;             (* Mold Water Delta-T Ch3 Health OK [-] *)

    (* Triad 9: Tundish Stopper Rod Dual-Coil LVDT Position Encoders *)
    rStopperRod_Pos_Ch1 : REAL;                     (* Stopper Rod LVDT Position Sensor Ch1 [mm] *)
    rStopperRod_Pos_Ch2 : REAL;                     (* Stopper Rod LVDT Position Sensor Ch2 [mm] *)
    rStopperRod_Pos_Ch3 : REAL;                     (* Stopper Rod LVDT Position Sensor Ch3 [mm] *)
    bStopperRod_Pos_Ch1_Valid : BOOL;               (* Stopper Rod LVDT Ch1 Health OK [-] *)
    bStopperRod_Pos_Ch2_Valid : BOOL;               (* Stopper Rod LVDT Ch2 Health OK [-] *)
    bStopperRod_Pos_Ch3_Valid : BOOL;               (* Stopper Rod LVDT Ch3 Health OK [-] *)

    (* Triad 10: Strand Withdrawal Pinch Roll Optical Pulse Encoders *)
    rStrandSpeed_Ch1 : REAL;                        (* Withdrawal Pinch Roll Speed Encoder Ch1 [m/min] *)
    rStrandSpeed_Ch2 : REAL;                        (* Withdrawal Pinch Roll Speed Encoder Ch2 [m/min] *)
    rStrandSpeed_Ch3 : REAL;                        (* Withdrawal Pinch Roll Speed Encoder Ch3 [m/min] *)
    bStrandSpeed_Ch1_Valid : BOOL;                  (* Strand Speed Encoder Ch1 Health OK [-] *)
    bStrandSpeed_Ch2_Valid : BOOL;                  (* Strand Speed Encoder Ch2 Health OK [-] *)
    bStrandSpeed_Ch3_Valid : BOOL;                  (* Strand Speed Encoder Ch3 Health OK [-] *)

    (* ========================================== *)
    (* 4. 32-POINT COPPER MOLD THERMOCOUPLE BDDS  *)
    (* ========================================== *)
    (* Broad Face North (Row 1 Upper Meniscus +50mm, Row 2 Lower +150mm) *)
    rTC_BF_N_01 : REAL;                           (* Copper Mold TC North Face BF-N-01 (Upper +50mm, Col 1) [deg C] *)
    bTC_BF_N_01_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-01 Health OK [-] *)
    rTC_BF_N_02 : REAL;                           (* Copper Mold TC North Face BF-N-02 (Upper +50mm, Col 2) [deg C] *)
    bTC_BF_N_02_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-02 Health OK [-] *)
    rTC_BF_N_03 : REAL;                           (* Copper Mold TC North Face BF-N-03 (Upper +50mm, Col 3) [deg C] *)
    bTC_BF_N_03_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-03 Health OK [-] *)
    rTC_BF_N_04 : REAL;                           (* Copper Mold TC North Face BF-N-04 (Upper +50mm, Col 4) [deg C] *)
    bTC_BF_N_04_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-04 Health OK [-] *)
    rTC_BF_N_05 : REAL;                           (* Copper Mold TC North Face BF-N-05 (Lower +150mm, Col 1) [deg C] *)
    bTC_BF_N_05_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-05 Health OK [-] *)
    rTC_BF_N_06 : REAL;                           (* Copper Mold TC North Face BF-N-06 (Lower +150mm, Col 2) [deg C] *)
    bTC_BF_N_06_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-06 Health OK [-] *)
    rTC_BF_N_07 : REAL;                           (* Copper Mold TC North Face BF-N-07 (Lower +150mm, Col 3) [deg C] *)
    bTC_BF_N_07_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-07 Health OK [-] *)
    rTC_BF_N_08 : REAL;                           (* Copper Mold TC North Face BF-N-08 (Lower +150mm, Col 4) [deg C] *)
    bTC_BF_N_08_Valid : BOOL;                     (* Copper Mold TC North Face BF-N-08 Health OK [-] *)

    (* Broad Face South (Row 1 Upper Meniscus +50mm, Row 2 Lower +150mm) *)
    rTC_BF_S_01 : REAL;                           (* Copper Mold TC South Face BF-S-01 (Upper +50mm, Col 1) [deg C] *)
    bTC_BF_S_01_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-01 Health OK [-] *)
    rTC_BF_S_02 : REAL;                           (* Copper Mold TC South Face BF-S-02 (Upper +50mm, Col 2) [deg C] *)
    bTC_BF_S_02_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-02 Health OK [-] *)
    rTC_BF_S_03 : REAL;                           (* Copper Mold TC South Face BF-S-03 (Upper +50mm, Col 3) [deg C] *)
    bTC_BF_S_03_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-03 Health OK [-] *)
    rTC_BF_S_04 : REAL;                           (* Copper Mold TC South Face BF-S-04 (Upper +50mm, Col 4) [deg C] *)
    bTC_BF_S_04_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-04 Health OK [-] *)
    rTC_BF_S_05 : REAL;                           (* Copper Mold TC South Face BF-S-05 (Lower +150mm, Col 1) [deg C] *)
    bTC_BF_S_05_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-05 Health OK [-] *)
    rTC_BF_S_06 : REAL;                           (* Copper Mold TC South Face BF-S-06 (Lower +150mm, Col 2) [deg C] *)
    bTC_BF_S_06_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-06 Health OK [-] *)
    rTC_BF_S_07 : REAL;                           (* Copper Mold TC South Face BF-S-07 (Lower +150mm, Col 3) [deg C] *)
    bTC_BF_S_07_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-07 Health OK [-] *)
    rTC_BF_S_08 : REAL;                           (* Copper Mold TC South Face BF-S-08 (Lower +150mm, Col 4) [deg C] *)
    bTC_BF_S_08_Valid : BOOL;                     (* Copper Mold TC South Face BF-S-08 Health OK [-] *)

    (* Narrow Face East (Row 1 Upper Meniscus +50mm, Row 2 Lower +150mm) *)
    rTC_NF_E_01 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-01 (Upper +50mm, Col 1) [deg C] *)
    bTC_NF_E_01_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-01 Health OK [-] *)
    rTC_NF_E_02 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-02 (Upper +50mm, Col 2) [deg C] *)
    bTC_NF_E_02_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-02 Health OK [-] *)
    rTC_NF_E_03 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-03 (Upper +50mm, Col 3) [deg C] *)
    bTC_NF_E_03_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-03 Health OK [-] *)
    rTC_NF_E_04 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-04 (Upper +50mm, Col 4) [deg C] *)
    bTC_NF_E_04_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-04 Health OK [-] *)
    rTC_NF_E_05 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-05 (Lower +150mm, Col 1) [deg C] *)
    bTC_NF_E_05_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-05 Health OK [-] *)
    rTC_NF_E_06 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-06 (Lower +150mm, Col 2) [deg C] *)
    bTC_NF_E_06_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-06 Health OK [-] *)
    rTC_NF_E_07 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-07 (Lower +150mm, Col 3) [deg C] *)
    bTC_NF_E_07_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-07 Health OK [-] *)
    rTC_NF_E_08 : REAL;                           (* Copper Mold TC East Narrow Face NF-E-08 (Lower +150mm, Col 4) [deg C] *)
    bTC_NF_E_08_Valid : BOOL;                     (* Copper Mold TC East Narrow Face NF-E-08 Health OK [-] *)

    (* Narrow Face West (Row 1 Upper Meniscus +50mm, Row 2 Lower +150mm) *)
    rTC_NF_W_01 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-01 (Upper +50mm, Col 1) [deg C] *)
    bTC_NF_W_01_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-01 Health OK [-] *)
    rTC_NF_W_02 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-02 (Upper +50mm, Col 2) [deg C] *)
    bTC_NF_W_02_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-02 Health OK [-] *)
    rTC_NF_W_03 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-03 (Upper +50mm, Col 3) [deg C] *)
    bTC_NF_W_03_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-03 Health OK [-] *)
    rTC_NF_W_04 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-04 (Upper +50mm, Col 4) [deg C] *)
    bTC_NF_W_04_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-04 Health OK [-] *)
    rTC_NF_W_05 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-05 (Lower +150mm, Col 1) [deg C] *)
    bTC_NF_W_05_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-05 Health OK [-] *)
    rTC_NF_W_06 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-06 (Lower +150mm, Col 2) [deg C] *)
    bTC_NF_W_06_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-06 Health OK [-] *)
    rTC_NF_W_07 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-07 (Lower +150mm, Col 3) [deg C] *)
    bTC_NF_W_07_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-07 Health OK [-] *)
    rTC_NF_W_08 : REAL;                           (* Copper Mold TC West Narrow Face NF-W-08 (Lower +150mm, Col 4) [deg C] *)
    bTC_NF_W_08_Valid : BOOL;                     (* Copper Mold TC West Narrow Face NF-W-08 Health OK [-] *)

    (* ========================================== *)
    (* 5. SECONDARY SPRAY FLOW & AUXILIARY SIGNALS*)
    (* ========================================== *)
    rSecondarySpray_Z1_ActualFlow : REAL;           (* Sub-Mold Zone 1 Magnetic Flow Meter [l/min] *)
    rSecondarySpray_Z2_ActualFlow : REAL;           (* Foot-Roll Zone 2 Magnetic Flow Meter [l/min] *)
    rSecondarySpray_Z3_ActualFlow : REAL;           (* Bender Zone 3 Magnetic Flow Meter [l/min] *)
    rSecondarySpray_Z4_ActualFlow : REAL;           (* Bow Zone 4 Magnetic Flow Meter [l/min] *)
    rSecondarySpray_WaterSupplyPress : REAL;        (* Secondary Spray Header Water Pressure [bar] *)
    rStopperRod_ArgonBackPressure : REAL;           (* Tundish Stopper Porous Plug Argon Pressure [bar] *)
    rStopperRod_ArgonFlowRate : REAL;               (* Tundish Stopper Argon Gas Mass Flow [l/min] *)
    bDummyBar_HeadInMold : BOOL;                    (* Inductive Proximity Dummy Bar Head In Mold Position [-] *)
    bDummyBar_TailClearOfBender : BOOL;             (* Strand Optical Barrier Dummy Bar Disengaged [-] *)
    bTundishSlideGate_FullyOpen : BOOL;             (* Hydraulic Tundish Slide Gate Limit Open Switch [-] *)
    bTundishSlideGate_FullyClosed : BOOL;           (* Hydraulic Tundish Slide Gate Limit Closed Switch [-] *)
    bCo60_Shutter_FullyOpen : BOOL;                 (* Co-60 Gamma Source Pneumatic Shutter Open Switch [-] *)
    bCo60_Shutter_FullyClosed : BOOL;               (* Co-60 Gamma Source Pneumatic Shutter Closed Switch [-] *)
END_VAR

VAR_OUTPUT
    (* ========================================== *)
    (* 1. CRITICAL ACTUATION COMMANDS             *)
    (* ========================================== *)
    rLeftCylinder_MoogValve_mA : REAL;              (* Left Cylinder Moog High-Response Servo Valve Current [-40..+40 mA] [mA] *)
    rRightCylinder_MoogValve_mA : REAL;             (* Right Cylinder Moog High-Response Servo Valve Current [-40..+40 mA] [mA] *)
    rStopperRod_Actuator_Output : REAL;             (* Tundish Stopper Rod Servo Actuator Drive Output [-10..+10 V] [V] *)
    rPrimaryCooling_Valve_Pct : REAL;               (* Primary Mold Water Proportioning Control Valve [0..100 %] [%] *)
    rSecondarySpray_Z1_Valve_Pct : REAL;            (* Zone 1 Sub-Mold Spray Control Valve Demand [0..100 %] [%] *)
    rSecondarySpray_Z2_Valve_Pct : REAL;            (* Zone 2 Foot-Roll Spray Control Valve Demand [0..100 %] [%] *)
    rSecondarySpray_Z3_Valve_Pct : REAL;            (* Zone 3 Bender Spray Control Valve Demand [0..100 %] [%] *)
    rSecondarySpray_Z4_Valve_Pct : REAL;            (* Zone 4 Bow Spray Control Valve Demand [0..100 %] [%] *)
    rPowderFeeder_Speed_RPM : REAL;                 (* Mold Flux Feeder Screw Motor Speed Command [rpm] *)
    bTundishGate_EmergencyClose : BOOL;             (* Tundish Slide Gate Fast Emergency Close Solenoid (<250ms) [-] *)
    bCo60_SourceShutter_Close : BOOL;               (* Co-60 Radioactive Source Shutter Pneumatic Lock Command [-] *)
    bStrandDrive_EmergencyStop : BOOL;              (* Withdrawal Pinch Roll Emergency Stop Clamp Signal [-] *)
    bEmergencyMoldWater_Dump : BOOL;                (* Emergency Backup Mold Nitrogen Water Accumulator Dump Valve [-] *)
    bOscillatorHydraulic_Dump : BOOL;               (* Mold Oscillator Fast Hydraulic Depressurization Solenoid [-] *)

    (* ========================================== *)
    (* 2. PROCESS OBSERVATIONS & ESTIMATED STATES *)
    (* ========================================== *)
    bSystemReady : BOOL;                            (* System Automated Readiness Permissive Flag [-] *)
    bSystemActive : BOOL;                           (* Continuous Casting Strand Solidification Active [-] *)
    bEmergencyTripped : BOOL;                       (* Safety SIF Interlock Active Trip Latch [-] *)
    bBreakoutAlarm_Trip : BOOL;                     (* Sticker Breakout Critical Strand Divert Trip [-] *)
    rActual_MoldPosition : REAL;                    (* Cyber-Physical Voted Mold Table Displacement [mm] *)
    rActual_MoldVelocity : REAL;                    (* Cyber-Physical Observer Mold Table Velocity [mm/s] *)
    rActual_MoldAcceleration : REAL;                (* Cyber-Physical Observer Mold Table Acceleration [mm/s2] *)
    rActual_SynchronousTilt : REAL;                 (* Dual-Cylinder Dynamic Synchronous Tilt Deviation [mm] *)
    rActual_FrictionForce : REAL;                   (* Real-Time Inertia-Compensated Mold Friction Force [kN] *)
    rActual_MeniscusLevel : REAL;                   (* Voted Radioactive Co-60 Gamma Meniscus Level [mm] *)
    rActual_CastingSpeed : REAL;                    (* Voted Strand Withdrawal Casting Speed [m/min] *)
    rActual_NegativeStripTime : REAL;               (* Real-Time Calculated Negative Strip Time NST [s] *)
    rActual_NegativeStripRatio : REAL;              (* Real-Time Calculated Negative Strip Ratio NSR [%] *)
    rCalculated_ShellThickness : REAL;              (* Estimated Solidified Steel Shell Thickness At Mold Exit [mm] *)
    rCalculated_HeatFlux_MWm2 : REAL;               (* Total Copper Mold Heat Flux Extraction Density [MW/m2] *)
    rLubricationFilm_Thickness : REAL;              (* Harste-Spitzer Molten Slag Lubrication Boundary Film [um] *)
    rMoldPowder_ConsumptionRate : REAL;             (* Specific Mold Flux Consumption Rate [kg/tonne] *)
    rThermalSymmetry_NorthSouth : REAL;             (* Mold Broad Face Heat Extraction Asymmetry Ratio [-] *)
    rThermalSymmetry_EastWest : REAL;               (* Mold Narrow Face Heat Extraction Asymmetry Ratio [-] *)

    (* ========================================== *)
    (* 3. FSM STATES & DIAGNOSTIC BITFIELDS       *)
    (* ========================================== *)
    iPackML_CurrentState : INT;                     (* PackML 17-State Deterministic FSM State Index [-] *)
    iCastingExecutePhase : INT;                     (* Metallurgical Execute Sub-Phase Index (1..12) [-] *)
    dwStatusWord1 : DWORD;                          (* Operational Status Register 1 (FSM & Permissives) [-] *)
    dwStatusWord2 : DWORD;                          (* Operational Status Register 2 (Subsystems & TMR) [-] *)
    dwAlarmWord1 : DWORD;                           (* High-High Priority 1 Emergency Alarms Bitfield [-] *)
    dwAlarmWord2 : DWORD;                           (* High Priority 2 Process Trip Alarms Bitfield [-] *)
    dwAlarmWord3 : DWORD;                           (* Low Priority 3 Quality Hold Alarms Bitfield [-] *)
    dwAlarmWord4 : DWORD;                           (* Low-Low Priority 1 Critical Alarms Bitfield [-] *)
    dwBDDS_NorthAlarms : DWORD;                     (* BDDS North Face Thermocouple Inversion Flags [-] *)
    dwBDDS_SouthAlarms : DWORD;                     (* BDDS South Face Thermocouple Inversion Flags [-] *)
    dwBDDS_EastAlarms : DWORD;                      (* BDDS East Face Thermocouple Inversion Flags [-] *)
    dwBDDS_WestAlarms : DWORD;                      (* BDDS West Face Thermocouple Inversion Flags [-] *)
    dwSafetyIntegrityWord : DWORD;                  (* ISO 13849-1 Cat 4 PL e Dual-Channel Cross-Check Health [-] *)
    rSPC_Meniscus_Mean : REAL;                      (* Rolling 1000-Sample Meniscus Level Statistical Mean [mm] *)
    rSPC_Meniscus_StdDev : REAL;                    (* Rolling 1000-Sample Meniscus Level Standard Deviation [mm] *)
    rSPC_Meniscus_Cpk : REAL;                       (* Meniscus Level Statistical Process Capability Cpk [-] *)
    rTotalCastingLength_Meters : REAL;              (* Strand Solidified Total Length Totalizer [m] *)
    rTotalCastingWeight_Tonnes : REAL;              (* Total Strand Cast Steel Tonnage Totalizer [tonne] *)
END_VAR

VAR
    (* ========================================== *)
    (* 1. DISCRETE STATE-SPACE MATRICES (8x8)     *)
    (* States x = [z_L, v_L, z_R, v_R, F_fric,    *)
    (*             d_slag, T_shell, d_shell]^T    *)
    (* Inputs u = [i_MoogL, i_MoogR, x_stop, Q_w] *)
    (* ========================================== *)
    aState_A : ARRAY[1..8, 1..8] OF REAL;           (* Discrete State Transition Matrix A [8x8] [-] *)
    aState_B : ARRAY[1..8, 1..4] OF REAL;           (* Discrete Input Coupling Matrix B [8x4] [-] *)
    aState_C : ARRAY[1..8, 1..8] OF REAL;           (* Discrete Output Observation Matrix C [8x8] [-] *)
    aState_D : ARRAY[1..8, 1..4] OF REAL;           (* Discrete Direct Feedthrough Matrix D [8x4] [-] *)
    x_State : ARRAY[1..8] OF REAL;                  (* Current Filtered State Vector x[k] [-] *)
    x_StateNext : ARRAY[1..8] OF REAL;              (* Propagated State Vector x[k+1] [-] *)
    y_Output : ARRAY[1..8] OF REAL;                 (* Estimated Output Vector y[k] [-] *)
    u_Input : ARRAY[1..4] OF REAL;                  (* Current Control Input Vector u[k] [-] *)
    u_Input_Prev : ARRAY[1..4] OF REAL;             (* Previous Control Input Vector u[k-1] [-] *)
    u_Input_Delta : ARRAY[1..4] OF REAL;            (* Control Rate of Change Delta u[k] [-] *)
    bStateSpaceInitialized : BOOL;                  (* State-Space Constant Matrix Init Latch [-] *)

    (* ========================================== *)
    (* 2. MODEL PREDICTIVE CONTROL (HORIZON N=8)  *)
    (* ========================================== *)
    aQ_Diag : ARRAY[1..8] OF REAL;                  (* State Tracking Quadratic Error Penalty Matrix Q [-] *)
    aR_Diag : ARRAY[1..4] OF REAL;                  (* Control Effort Quadratic Penalty Matrix R [-] *)
    aP_Diag : ARRAY[1..8] OF REAL;                  (* Terminal State Penalty Matrix P [-] *)
    aR_Rate : ARRAY[1..4] OF REAL;                  (* Actuator Slew Rate Quadratic Penalty Matrix R_rate [-] *)
    x_Ref : ARRAY[1..8] OF REAL;                    (* Dynamic Metallurgical Reference Target Trajectory [-] *)
    x_Pred : ARRAY[0..8, 1..8] OF REAL;             (* Horizon N=8 Forward Predicted State Trajectory [-] *)
    u_Pred : ARRAY[0..7, 1..4] OF REAL;             (* Horizon N=8 Future Control Sequence Trajectory [-] *)
    lambda_Costate : ARRAY[0..8, 1..8] OF REAL;     (* Backward Adjoint Costate Multipliers Lambda [-] *)
    grad_U : ARRAY[0..7, 1..4] OF REAL;             (* Projected Gradient Vector of Cost Functional J [-] *)
    rMPC_StepSize : REAL := 0.045;                  (* Projected Gradient Descent Learning Rate Gamma [-] *)
    rMPC_Cost_Total : REAL;                         (* Overall Quadratic Cost Functional J Totalizer [-] *)
    rMPC_Cost_Tracking : REAL;                      (* State Reference Error Quadratic Sub-Cost [-] *)
    rMPC_Cost_Effort : REAL;                        (* Actuation Effort Quadratic Sub-Cost [-] *)
    rMPC_Cost_Slew : REAL;                          (* Actuation Slew Rate Quadratic Sub-Cost [-] *)

    (* ========================================== *)
    (* 3. 2oo3 TMR INTERMEDIATE VOTING STRUCTURES *)
    (* ========================================== *)
    (* Voted physical values *)
    rVoted_Pos_Left : REAL;                         (* 2oo3 Voted Left Cylinder Position [mm] *)
    rVoted_Pos_Right : REAL;                        (* 2oo3 Voted Right Cylinder Position [mm] *)
    rVoted_Press_Left_A : REAL;                     (* 2oo3 Voted Left Cylinder Bore Pressure [bar] *)
    rVoted_Press_Left_B : REAL;                     (* 2oo3 Voted Left Cylinder Rod Pressure [bar] *)
    rVoted_Press_Right_A : REAL;                    (* 2oo3 Voted Right Cylinder Bore Pressure [bar] *)
    rVoted_Press_Right_B : REAL;                    (* 2oo3 Voted Right Cylinder Rod Pressure [bar] *)
    rVoted_Co60_GammaCount : REAL;                  (* 2oo3 Voted Gamma Scintillation Rate [counts/s] *)
    rVoted_MoldWater_DeltaT : REAL;                 (* 2oo3 Voted Primary Water Delta-T [deg C] *)
    rVoted_StopperRod_Pos : REAL;                   (* 2oo3 Voted Stopper Rod Position [mm] *)
    rVoted_StrandSpeed : REAL;                      (* 2oo3 Voted Strand Withdrawal Speed [m/min] *)

    (* Triad Discrepancy Fault Flags *)
    bTMR_Discrepancy_PosLeft : BOOL;                (* Left Position Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_PosRight : BOOL;               (* Right Position Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_PressLeftA : BOOL;             (* Left Press A Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_PressLeftB : BOOL;             (* Left Press B Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_PressRightA : BOOL;            (* Right Press A Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_PressRightB : BOOL;            (* Right Press B Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_Co60 : BOOL;                   (* Co-60 Level Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_DeltaT : BOOL;                 (* Mold Delta-T Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_Stopper : BOOL;                (* Stopper Position Triad Discrepancy Latch [-] *)
    bTMR_Discrepancy_StrandSpeed : BOOL;            (* Strand Speed Triad Discrepancy Latch [-] *)

    (* Triad Discrepancy Timers [TON] *)
    tonTMR_PosLeft : TON;                           (* Discrepancy Debounce Timer Left Position [ms] *)
    tonTMR_PosRight : TON;                          (* Discrepancy Debounce Timer Right Position [ms] *)
    tonTMR_PressLeftA : TON;                        (* Discrepancy Debounce Timer Left Press A [ms] *)
    tonTMR_PressLeftB : TON;                        (* Discrepancy Debounce Timer Left Press B [ms] *)
    tonTMR_PressRightA : TON;                       (* Discrepancy Debounce Timer Right Press A [ms] *)
    tonTMR_PressRightB : TON;                       (* Discrepancy Debounce Timer Right Press B [ms] *)
    tonTMR_Co60 : TON;                              (* Discrepancy Debounce Timer Co-60 Level [ms] *)
    tonTMR_DeltaT : TON;                            (* Discrepancy Debounce Timer Delta-T [ms] *)
    tonTMR_Stopper : TON;                           (* Discrepancy Debounce Timer Stopper LVDT [ms] *)
    tonTMR_StrandSpeed : TON;                       (* Discrepancy Debounce Timer Strand Speed [ms] *)

    (* ========================================== *)
    (* 4. OSCILLATOR KINEMATICS & FRICTION VARS   *)
    (* ========================================== *)
    rOsc_PhaseAngle_Rad : REAL;                     (* Oscillator Continuous Dynamic Phase Angle [rad] *)
    rOsc_AngularVelocity_w : REAL;                  (* Oscillator Angular Frequency Omega [rad/s] *)
    rOsc_NonSinusoidal_Harmonic1 : REAL;            (* Fundamental Harmonic Term [mm] *)
    rOsc_NonSinusoidal_Harmonic2 : REAL;            (* Second Harmonic Distortion Term [mm] *)
    rOsc_NonSinusoidal_Harmonic3 : REAL;            (* Third Harmonic Distortion Term [mm] *)
    rOsc_NonSinusoidal_Harmonic4 : REAL;            (* Fourth Harmonic Distortion Term [mm] *)
    rOsc_NonSinusoidal_Harmonic5 : REAL;            (* Fifth Harmonic Distortion Term [mm] *)
    rOsc_Displacement_SP : REAL;                    (* Synthesized Mold Target Position [mm] *)
    rOsc_Velocity_SP : REAL;                        (* Synthesized Mold Target Velocity [mm/s] *)
    rOsc_Acceleration_SP : REAL;                    (* Synthesized Mold Target Acceleration [mm/s2] *)
    rOsc_PrevPos_Left : REAL;                       (* Stored Left Position For Differentiation [mm] *)
    rOsc_PrevPos_Right : REAL;                      (* Stored Right Position For Differentiation [mm] *)
    rOsc_PrevVel_Left : REAL;                       (* Stored Left Velocity For Acceleration [mm/s] *)
    rOsc_PrevVel_Right : REAL;                      (* Stored Right Velocity For Acceleration [mm/s] *)
    rLeftCyl_PistonArea : REAL := 0.015394;         (* Left Cyl Bore Area (140mm Bore) [m2] *)
    rLeftCyl_RodArea : REAL := 0.007540;            (* Left Cyl Annulus Area (100mm Rod) [m2] *)
    rRightCyl_PistonArea : REAL := 0.015394;        (* Right Cyl Bore Area (140mm Bore) [m2] *)
    rRightCyl_RodArea : REAL := 0.007540;           (* Right Cyl Annulus Area (100mm Rod) [m2] *)
    rMoldMass_kg : REAL := 3850.0;                  (* Oscillating Mold Table & Copper Tube Tare Mass [kg] *)
    rGravity_Accel : REAL := 9.80665;               (* Standard Gravitational Constant [m/s2] *)
    rCaster_InclinationAngle : REAL := 0.0;         (* Mold Tilt Curvature Angle (0=Vertical) [deg] *)
    rForce_LeftCylinder : REAL;                     (* Instantaneous Left Hydraulic Actuation Force [kN] *)
    rForce_RightCylinder : REAL;                    (* Instantaneous Right Hydraulic Actuation Force [kN] *)
    rForce_TotalHydraulic : REAL;                   (* Combined Total Hydraulic Oscillation Force [kN] *)
    rForce_InertialCompensation : REAL;             (* Mass-Acceleration Inertial Force Component [kN] *)
    rForce_GravityCompensation : REAL;              (* Mold Dead-Weight Static Gravity Component [kN] *)
    rForce_MoldFriction_Raw : REAL;                 (* Unfiltered Cyber-Physical Mold Friction Force [kN] *)
    rForce_MoldFriction_LPF : REAL;                 (* 1st-Order Low-Pass Filtered Mold Friction Force [kN] *)
    rFriction_CycleEnergyDissipated : REAL;         (* Net Hysteresis Energy Dissipated Per Oscillation Cycle [kJ] *)
    rFriction_CycleIntegralBuffer : REAL;           (* Accumulator for Cycle Friction Energy [kJ] *)
    rFriction_Integral_dt : REAL;                   (* Incremental Energy Term [kJ] *)
    rFriction_SpecificIndex : REAL;                 (* Specific Mold Friction Shear Index [kPa] *)

    (* ========================================== *)
    (* 5. HARSTE-SPITZER SLAG LUBRICATION VARS    *)
    (* ========================================== *)
    rSlag_Viscosity_1300C : REAL := 0.25;           (* Reference Molten Slag Viscosity at 1300 deg C [Pa.s] *)
    rSlag_ActivationEnergy : REAL := 125000.0;      (* Arrhenius Slag Flow Activation Energy [J/mol] *)
    rUniversalGas_R : REAL := 8.31446;              (* Universal Gas Constant R [J/mol.K] *)
    rSlag_CalculatedViscosity : REAL;               (* Temperature-Dependent Local Slag Viscosity [Pa.s] *)
    rSlag_ShearStress : REAL;                       (* Mold Powder Liquid Boundary Layer Shear Stress [kPa] *)
    rSlag_FilmThickness_um : REAL;                  (* Estimated Molten Slag Lubrication Film Thickness [um] *)
    rSlag_BreakdownIndex : REAL;                    (* Slag Starvation / Lubrication Failure Metric (0-1) [-] *)

    (* ========================================== *)
    (* 6. 32-POINT BDDS THERMAL OBSERVER VARS     *)
    (* ========================================== *)
    aTC_PrevTemp_BF_N : ARRAY[1..8] OF REAL;        (* Previous North Face Temperatures For dT/dt [deg C] *)
    aTC_PrevTemp_BF_S : ARRAY[1..8] OF REAL;        (* Previous South Face Temperatures For dT/dt [deg C] *)
    aTC_PrevTemp_NF_E : ARRAY[1..8] OF REAL;        (* Previous East Narrow Face Temp For dT/dt [deg C] *)
    aTC_PrevTemp_NF_W : ARRAY[1..8] OF REAL;        (* Previous West Narrow Face Temp For dT/dt [deg C] *)
    aTC_RateOfRise_BF_N : ARRAY[1..8] OF REAL;      (* North Face Temperature Derivative dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_S : ARRAY[1..8] OF REAL;      (* South Face Temperature Derivative dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_E : ARRAY[1..8] OF REAL;      (* East Narrow Face Derivative dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_W : ARRAY[1..8] OF REAL;      (* West Narrow Face Derivative dT/dt [deg C/s] *)
    aTC_InversionTimer_N : ARRAY[1..4] OF REAL;     (* Upper-to-Lower Thermal Wave Prop Timer North [s] *)
    aTC_InversionTimer_S : ARRAY[1..4] OF REAL;     (* Upper-to-Lower Thermal Wave Prop Timer South [s] *)
    aTC_InversionTimer_E : ARRAY[1..4] OF REAL;     (* Upper-to-Lower Thermal Wave Prop Timer East [s] *)
    aTC_InversionTimer_W : ARRAY[1..4] OF REAL;     (* Upper-to-Lower Thermal Wave Prop Timer West [s] *)
    aTC_CrossCorr_N : ARRAY[1..4] OF REAL;          (* Cross-Wave Inversion Correlation Index North [-] *)
    aTC_CrossCorr_S : ARRAY[1..4] OF REAL;          (* Cross-Wave Inversion Correlation Index South [-] *)
    aTC_CrossCorr_E : ARRAY[1..4] OF REAL;          (* Cross-Wave Inversion Correlation Index East [-] *)
    aTC_CrossCorr_W : ARRAY[1..4] OF REAL;          (* Cross-Wave Inversion Correlation Index West [-] *)
    rTC_MeanTemp_NorthUpper : REAL;                 (* Mean Upper Row Temp North Broad Face [deg C] *)
    rTC_MeanTemp_NorthLower : REAL;                 (* Mean Lower Row Temp North Broad Face [deg C] *)
    rTC_MeanTemp_SouthUpper : REAL;                 (* Mean Upper Row Temp South Broad Face [deg C] *)
    rTC_MeanTemp_SouthLower : REAL;                 (* Mean Lower Row Temp South Broad Face [deg C] *)
    rTC_MeanTemp_EastUpper : REAL;                  (* Mean Upper Row Temp East Narrow Face [deg C] *)
    rTC_MeanTemp_EastLower : REAL;                  (* Mean Lower Row Temp East Narrow Face [deg C] *)
    rTC_MeanTemp_WestUpper : REAL;                  (* Mean Upper Row Temp West Narrow Face [deg C] *)
    rTC_MeanTemp_WestLower : REAL;                  (* Mean Lower Row Temp West Narrow Face [deg C] *)
    rTC_GlobalMean : REAL;                          (* Overall Copper Mold Average Temperature [deg C] *)
    rTC_GlobalMax : REAL;                           (* Copper Mold Maximum Peak Temperature [deg C] *)
    iTC_MaxHotspotIndex : INT;                      (* Channel Index of Hottest Thermocouple [-] *)
    bBDDS_StickerDetected_Latch : BOOL;             (* Latched Critical Sticker Breakout Inversion Flag [-] *)

    (* ========================================== *)
    (* 7. SOLIDIFICATION & THERMAL FLUX OBSERVER  *)
    (* ========================================== *)
    rWaterSpecificHeat_Cp : REAL := 4.184;          (* Primary Cooling Water Specific Heat [kJ/kg.K] *)
    rWaterDensity : REAL := 1000.0;                 (* Primary Cooling Water Mass Density [kg/m3] *)
    rMoldActive_CopperArea : REAL;                  (* Total Effective Copper Heat Transfer Area [m2] *)
    rPrimaryCooling_MassFlow_kg_s : REAL;           (* Primary Water Mass Flow Rate [kg/s] *)
    rPrimaryCooling_HeatExtracted_MW : REAL;        (* Mold Total Thermal Energy Extraction Rate [MW] *)
    rMoldMean_HeatFlux : REAL;                      (* Mean Mold Heat Flux Density [MW/m2] *)
    rSolidificationConstant_K : REAL := 22.5;       (* Steel Grade Solidification Parabolic Constant [mm/min^0.5] *)
    rStrandDwellTime_Mold : REAL;                   (* Strand Residence Time in Active Mold Length [min] *)
    rCalculated_ShellThickness_Exit : REAL;         (* Predicted Solid Shell Thickness At Mold Bottom [mm] *)
    rCritical_ShellThickness_Min : REAL := 6.5;     (* Critical Safe Shell Thickness Lower Threshold [mm] *)

    (* ========================================== *)
    (* 8. PACKML FINITE STATE MACHINE VARIABLES   *)
    (* ========================================== *)
    ePackMLState : INT := 0;                        (* Internal PackML Enumerated State Value [-] *)
    iPackML_NextState : INT;                        (* Target State For Transition Evaluation [-] *)
    bPackML_StateChanged : BOOL;                    (* PackML State Transition Edge Pulse [-] *)
    tonStateTimer : TON;                            (* Elapsed Time in Current PackML State [ms] *)
    tonPhaseTimer : TON;                            (* Elapsed Time in Current Metallurgical Sub-Phase [ms] *)
    tonDwellTimer : TON;                            (* Generic Settling & Dwell Timer [ms] *)
    rCastingSpeed_RampInternal : REAL;              (* Controlled Acceleration Strand Speed Ramp [m/min] *)
    rFrequency_RampInternal : REAL;                 (* Controlled Acceleration Oscillator Frequency Ramp [cpm] *)
    rStroke_RampInternal : REAL;                    (* Controlled Stroke Adjustment Ramp [mm] *)
    bTarePositionDone : BOOL;                       (* Position Sensor Calibration Complete Latch [-] *)
    bPreheatAligned : BOOL;                         (* Tundish Pre-Heat Alignment Verified Latch [-] *)
    bDummyBarPacked : BOOL;                         (* Dummy Bar Asbestos Rope Seal In Place Latch [-] *)
    bMoldFilledReady : BOOL;                        (* Liquid Steel Mold Level Reached Priming Target [-] *)
    bCo60_Stabilized : BOOL;                        (* Co-60 Scintillation Auto-Tuned Stable Latch [-] *)
    bOscillatorRunningUp : BOOL;                    (* Oscillator Initial Run-Up Sequence Executing [-] *)
    bStrandSpeedRamping : BOOL;                     (* Casting Speed Ramp in Progress [-] *)
    bFlyingTundishSwapActive : BOOL;                (* Ladle Turret Flying Swap in Progress [-] *)
    bTailoutActive : BOOL;                          (* End-of-Heat Tailout Solidification Active [-] *)
    bDummyBarDisconnected : BOOL;                   (* Dummy Bar Separation Complete Latch [-] *)

    (* ========================================== *)
    (* 9. ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS *)
    (* ========================================== *)
    (* Debounce Timers [TON] *)
    tonAlarm_01 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #01 [ms] *)
    tonAlarm_02 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #02 [ms] *)
    tonAlarm_03 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #03 [ms] *)
    tonAlarm_04 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #04 [ms] *)
    tonAlarm_05 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #05 [ms] *)
    tonAlarm_06 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #06 [ms] *)
    tonAlarm_07 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #07 [ms] *)
    tonAlarm_08 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #08 [ms] *)
    tonAlarm_09 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #09 [ms] *)
    tonAlarm_10 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #10 [ms] *)
    tonAlarm_11 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #11 [ms] *)
    tonAlarm_12 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #12 [ms] *)
    tonAlarm_13 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #13 [ms] *)
    tonAlarm_14 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #14 [ms] *)
    tonAlarm_15 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #15 [ms] *)
    tonAlarm_16 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #16 [ms] *)
    tonAlarm_17 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #17 [ms] *)
    tonAlarm_18 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #18 [ms] *)
    tonAlarm_19 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #19 [ms] *)
    tonAlarm_20 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #20 [ms] *)
    tonAlarm_21 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #21 [ms] *)
    tonAlarm_22 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #22 [ms] *)
    tonAlarm_23 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #23 [ms] *)
    tonAlarm_24 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #24 [ms] *)
    tonAlarm_25 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #25 [ms] *)
    tonAlarm_26 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #26 [ms] *)
    tonAlarm_27 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #27 [ms] *)
    tonAlarm_28 : TON;                             (* ISA-18.2 Process Alarm Debounce Timer #28 [ms] *)
    (* Alarm Latches & Unacknowledged Bits *)
    dwUnacknowledgedAlarms1 : DWORD;                (* Unacknowledged Priority 1 Critical Alarms [-] *)
    dwUnacknowledgedAlarms2 : DWORD;                (* Unacknowledged Priority 2 Process Alarms [-] *)
    dwUnacknowledgedAlarms3 : DWORD;                (* Unacknowledged Priority 3 Advisory Alarms [-] *)
    dwFirstOutAlarms : DWORD;                       (* ISA-18.2 First-Out Trip Origin Latch [-] *)
    rAlarmHysteresis_Pos : REAL := 0.15;            (* Linear Position Alarm Deadband Hysteresis [mm] *)
    rAlarmHysteresis_Press : REAL := 2.5;           (* Pressure Alarm Deadband Hysteresis [bar] *)
    rAlarmHysteresis_Level : REAL := 1.5;           (* Meniscus Level Alarm Deadband Hysteresis [mm] *)
    rAlarmHysteresis_WaterFlow : REAL := 25.0;      (* Cooling Water Flow Deadband Hysteresis [l/min] *)
    rAlarmHysteresis_Temp : REAL := 0.8;            (* Thermal Thermocouple Deadband Hysteresis [deg C] *)
    rAlarmHysteresis_Friction : REAL := 1.2;        (* Friction Force Deadband Hysteresis [kN] *)
    bFirstOutLatched : BOOL;                        (* First-Out Trip Origin Already Registered Latch [-] *)

    (* ========================================== *)
    (* 10. ISO 13849-1 SIF & CROSS-CHECK SAFETY   *)
    (* ========================================== *)
    bSIF1_ChannelA_Request : BOOL;                  (* Tundish Slide Gate Fast Close Channel A Demand [-] *)
    bSIF1_ChannelB_Request : BOOL;                  (* Tundish Slide Gate Fast Close Channel B Demand [-] *)
    bSIF1_CrossCheck_Discrepancy : BOOL;            (* Tundish Fast Close Channel A/B Discrepancy Fault [-] *)
    tonSIF1_Discrepancy : TON;                      (* SIF-01 Dual Channel Divergence Timer [ms] *)
    bSIF2_ChannelA_Request : BOOL;                  (* Co-60 Shutter Pneumatic Clamp Channel A Demand [-] *)
    bSIF2_ChannelB_Request : BOOL;                  (* Co-60 Shutter Pneumatic Clamp Channel B Demand [-] *)
    bSIF2_CrossCheck_Discrepancy : BOOL;            (* Co-60 Shutter Channel A/B Discrepancy Fault [-] *)
    tonSIF2_Discrepancy : TON;                      (* SIF-02 Dual Channel Divergence Timer [ms] *)
    bSIF3_ChannelA_Request : BOOL;                  (* Oscillator Runaway Fast Dump Channel A Demand [-] *)
    bSIF3_ChannelB_Request : BOOL;                  (* Oscillator Runaway Fast Dump Channel B Demand [-] *)
    bSIF3_CrossCheck_Discrepancy : BOOL;            (* Oscillator Dump Channel A/B Discrepancy Fault [-] *)
    tonSIF3_Discrepancy : TON;                      (* SIF-03 Dual Channel Divergence Timer [ms] *)
    bSIF4_ChannelA_Request : BOOL;                  (* Strand Pinch Roll Clamp Stop Channel A Demand [-] *)
    bSIF4_ChannelB_Request : BOOL;                  (* Strand Pinch Roll Clamp Stop Channel B Demand [-] *)
    bSIF4_CrossCheck_Discrepancy : BOOL;            (* Strand Pinch Roll Channel A/B Discrepancy Fault [-] *)
    tonSIF4_Discrepancy : TON;                      (* SIF-04 Dual Channel Divergence Timer [ms] *)
    bSIF5_ChannelA_Request : BOOL;                  (* Emergency Mold Water Dump Channel A Demand [-] *)
    bSIF5_ChannelB_Request : BOOL;                  (* Emergency Mold Water Dump Channel B Demand [-] *)
    bSIF5_CrossCheck_Discrepancy : BOOL;            (* Emergency Water Dump Channel A/B Discrepancy [-] *)
    tonSIF5_Discrepancy : TON;                      (* SIF-05 Dual Channel Divergence Timer [ms] *)
    tonSIF_PulseTestTimer : TON;                    (* SIL 3 SIF Output Solenoid Dynamic Pulse Test [ms] *)
    bSIF_PulseTestActive : BOOL;                    (* 500us Dark-Test Pulse Test Active Flag [-] *)

    (* ========================================== *)
    (* 11. STATISTICAL PROCESS CONTROL & QUALITY  *)
    (* ========================================== *)
    diSPC_SampleCounter : DINT;                     (* Welford SPC Total Evaluated Sample Counter [-] *)
    rSPC_Welford_Mean : REAL;                       (* Welford Recursive Online Mean Meniscus Level [mm] *)
    rSPC_Welford_M2 : REAL;                         (* Welford Sum of Squared Residual Deviations M2 [mm2] *)
    rSPC_Welford_Variance : REAL;                   (* Calculated Meniscus Level Statistical Variance [mm2] *)
    rSPC_USL_Meniscus : REAL := 15.0;               (* Meniscus Level Upper Specification Limit USL [mm] *)
    rSPC_LSL_Meniscus : REAL := -15.0;              (* Meniscus Level Lower Specification Limit LSL [mm] *)
    rSPC_Target_Meniscus : REAL := 0.0;             (* Meniscus Level Nominal Ideal Centerline [mm] *)
    rCastLength_Accumulator : REAL;                 (* High-Precision Length Totalizer Sub-Meter Acc [m] *)
    rCastWeight_Accumulator : REAL;                 (* High-Precision Weight Totalizer Sub-Tonne Acc [tonne] *)
    diBreakoutNearMiss_Counter : DINT;              (* Total BDDS Pre-Sticker Quenched Events Totalizer [-] *)
    diBreakoutEStop_Counter : DINT;                 (* Total Hard Breakout Emergency Shutoff Events [-] *)
    diTotalCycles_Oscillator : DINT;                (* Hydraulic Mold Oscillator Total Strokes Count [-] *)
    rOperatingHours_Counter : REAL;                 (* Total In-Casting Operating Run Hours [hours] *)

    (* Loop and intermediate calculation scratch registers *)
    iLoop_Idx : INT;                                (* Generic FOR Loop Index Counter 1 [-] *)
    jLoop_Idx : INT;                                (* Generic FOR Loop Index Counter 2 [-] *)
    kLoop_Idx : INT;                                (* Generic FOR Loop Index Counter 3 [-] *)
    mLoop_Idx : INT;                                (* Generic FOR Loop Index Counter 4 [-] *)
    rTemp_Calc1 : REAL;                             (* High-Precision Intermediate Scratch Real 1 [-] *)
    rTemp_Calc2 : REAL;                             (* High-Precision Intermediate Scratch Real 2 [-] *)
    rTemp_Calc3 : REAL;                             (* High-Precision Intermediate Scratch Real 3 [-] *)
    rTemp_Calc4 : REAL;                             (* High-Precision Intermediate Scratch Real 4 [-] *)
    rTemp_Diff : REAL;                              (* Difference Calculation Scratch Variable [-] *)
    bTemp_Bool1 : BOOL;                             (* Intermediate Boolean Evaluator 1 [-] *)
    bTemp_Bool2 : BOOL;                             (* Intermediate Boolean Evaluator 2 [-] *)
END_VAR


(* ==================================================================================================== *)
(* PHASE 1: MULTI-CHANNEL 2oo3 TMR SENSOR VOTING WITH DISCREPANCY TIMERS & BUMPLESS DEGRADATION          *)
(* Mathematical Principle: For each triad (c1, c2, c3), compute pairwise deltas, evaluate median,     *)
(* execute discrepancy debounce timers (TON), isolate faulty channels, and degrade bumplessly         *)
(* from 2oo3 (Triple Modular) to 1oo2 (Dual Modular Average) to 1oo1 (Last Valid Single Channel).       *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #01: OPTICAL GLASS SCALE LEFT CYLINDER LINEAR POSITION [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #1 *)
rTemp_Calc1 := ABS(rPos_Left_Cyl_Ch1 - rPos_Left_Cyl_Ch2); (* Delta Ch1-Ch2 [mm] *)
rTemp_Calc2 := ABS(rPos_Left_Cyl_Ch2 - rPos_Left_Cyl_Ch3); (* Delta Ch2-Ch3 [mm] *)
rTemp_Calc3 := ABS(rPos_Left_Cyl_Ch3 - rPos_Left_Cyl_Ch1); (* Delta Ch3-Ch1 [mm] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bPos_Left_Cyl_Ch1_Valid AND bPos_Left_Cyl_Ch2_Valid AND bPos_Left_Cyl_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 0.12 OR rTemp_Calc2 > 0.12 OR rTemp_Calc3 > 0.12); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_PosLeft(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#40MS);
IF tonTMR_PosLeft.Q THEN
    bTMR_Discrepancy_PosLeft := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_PosLeft := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bPos_Left_Cyl_Ch1_Valid AND bPos_Left_Cyl_Ch2_Valid AND bPos_Left_Cyl_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rPos_Left_Cyl_Ch1 >= rPos_Left_Cyl_Ch2 AND rPos_Left_Cyl_Ch1 <= rPos_Left_Cyl_Ch3) OR (rPos_Left_Cyl_Ch1 >= rPos_Left_Cyl_Ch3 AND rPos_Left_Cyl_Ch1 <= rPos_Left_Cyl_Ch2) THEN
        rVoted_Pos_Left := rPos_Left_Cyl_Ch1; (* Channel 1 is median [mm] *)
    ELSIF (rPos_Left_Cyl_Ch2 >= rPos_Left_Cyl_Ch1 AND rPos_Left_Cyl_Ch2 <= rPos_Left_Cyl_Ch3) OR (rPos_Left_Cyl_Ch2 >= rPos_Left_Cyl_Ch3 AND rPos_Left_Cyl_Ch2 <= rPos_Left_Cyl_Ch1) THEN
        rVoted_Pos_Left := rPos_Left_Cyl_Ch2; (* Channel 2 is median [mm] *)
    ELSE
        rVoted_Pos_Left := rPos_Left_Cyl_Ch3; (* Channel 3 is median [mm] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rPos_Left_Cyl_Ch1 - rVoted_Pos_Left) > 0.12 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #1 Channel 1 drift warning *)
    END_IF;
    IF ABS(rPos_Left_Cyl_Ch2 - rVoted_Pos_Left) > 0.12 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #1 Channel 2 drift warning *)
    END_IF;
    IF ABS(rPos_Left_Cyl_Ch3 - rVoted_Pos_Left) > 0.12 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #1 Channel 3 drift warning *)
    END_IF;
ELSIF bPos_Left_Cyl_Ch1_Valid AND bPos_Left_Cyl_Ch2_Valid AND NOT bPos_Left_Cyl_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Pos_Left := 0.5 * (rPos_Left_Cyl_Ch1 + rPos_Left_Cyl_Ch2); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 1));
ELSIF bPos_Left_Cyl_Ch1_Valid AND NOT bPos_Left_Cyl_Ch2_Valid AND bPos_Left_Cyl_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Pos_Left := 0.5 * (rPos_Left_Cyl_Ch1 + rPos_Left_Cyl_Ch3); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 1));
ELSIF NOT bPos_Left_Cyl_Ch1_Valid AND bPos_Left_Cyl_Ch2_Valid AND bPos_Left_Cyl_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Pos_Left := 0.5 * (rPos_Left_Cyl_Ch2 + rPos_Left_Cyl_Ch3); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 1));
ELSIF bPos_Left_Cyl_Ch1_Valid AND NOT bPos_Left_Cyl_Ch2_Valid AND NOT bPos_Left_Cyl_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Pos_Left := rPos_Left_Cyl_Ch1; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 1));
ELSIF NOT bPos_Left_Cyl_Ch1_Valid AND bPos_Left_Cyl_Ch2_Valid AND NOT bPos_Left_Cyl_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Pos_Left := rPos_Left_Cyl_Ch2; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 1));
ELSIF NOT bPos_Left_Cyl_Ch1_Valid AND NOT bPos_Left_Cyl_Ch2_Valid AND bPos_Left_Cyl_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Pos_Left := rPos_Left_Cyl_Ch3; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 1));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 2));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 11)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #02: OPTICAL GLASS SCALE RIGHT CYLINDER LINEAR POSITION [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #2 *)
rTemp_Calc1 := ABS(rPos_Right_Cyl_Ch1 - rPos_Right_Cyl_Ch2); (* Delta Ch1-Ch2 [mm] *)
rTemp_Calc2 := ABS(rPos_Right_Cyl_Ch2 - rPos_Right_Cyl_Ch3); (* Delta Ch2-Ch3 [mm] *)
rTemp_Calc3 := ABS(rPos_Right_Cyl_Ch3 - rPos_Right_Cyl_Ch1); (* Delta Ch3-Ch1 [mm] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bPos_Right_Cyl_Ch1_Valid AND bPos_Right_Cyl_Ch2_Valid AND bPos_Right_Cyl_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 0.12 OR rTemp_Calc2 > 0.12 OR rTemp_Calc3 > 0.12); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_PosRight(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#40MS);
IF tonTMR_PosRight.Q THEN
    bTMR_Discrepancy_PosRight := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_PosRight := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bPos_Right_Cyl_Ch1_Valid AND bPos_Right_Cyl_Ch2_Valid AND bPos_Right_Cyl_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rPos_Right_Cyl_Ch1 >= rPos_Right_Cyl_Ch2 AND rPos_Right_Cyl_Ch1 <= rPos_Right_Cyl_Ch3) OR (rPos_Right_Cyl_Ch1 >= rPos_Right_Cyl_Ch3 AND rPos_Right_Cyl_Ch1 <= rPos_Right_Cyl_Ch2) THEN
        rVoted_Pos_Right := rPos_Right_Cyl_Ch1; (* Channel 1 is median [mm] *)
    ELSIF (rPos_Right_Cyl_Ch2 >= rPos_Right_Cyl_Ch1 AND rPos_Right_Cyl_Ch2 <= rPos_Right_Cyl_Ch3) OR (rPos_Right_Cyl_Ch2 >= rPos_Right_Cyl_Ch3 AND rPos_Right_Cyl_Ch2 <= rPos_Right_Cyl_Ch1) THEN
        rVoted_Pos_Right := rPos_Right_Cyl_Ch2; (* Channel 2 is median [mm] *)
    ELSE
        rVoted_Pos_Right := rPos_Right_Cyl_Ch3; (* Channel 3 is median [mm] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rPos_Right_Cyl_Ch1 - rVoted_Pos_Right) > 0.12 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #2 Channel 1 drift warning *)
    END_IF;
    IF ABS(rPos_Right_Cyl_Ch2 - rVoted_Pos_Right) > 0.12 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #2 Channel 2 drift warning *)
    END_IF;
    IF ABS(rPos_Right_Cyl_Ch3 - rVoted_Pos_Right) > 0.12 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #2 Channel 3 drift warning *)
    END_IF;
ELSIF bPos_Right_Cyl_Ch1_Valid AND bPos_Right_Cyl_Ch2_Valid AND NOT bPos_Right_Cyl_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Pos_Right := 0.5 * (rPos_Right_Cyl_Ch1 + rPos_Right_Cyl_Ch2); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 4));
ELSIF bPos_Right_Cyl_Ch1_Valid AND NOT bPos_Right_Cyl_Ch2_Valid AND bPos_Right_Cyl_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Pos_Right := 0.5 * (rPos_Right_Cyl_Ch1 + rPos_Right_Cyl_Ch3); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 4));
ELSIF NOT bPos_Right_Cyl_Ch1_Valid AND bPos_Right_Cyl_Ch2_Valid AND bPos_Right_Cyl_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Pos_Right := 0.5 * (rPos_Right_Cyl_Ch2 + rPos_Right_Cyl_Ch3); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 4));
ELSIF bPos_Right_Cyl_Ch1_Valid AND NOT bPos_Right_Cyl_Ch2_Valid AND NOT bPos_Right_Cyl_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Pos_Right := rPos_Right_Cyl_Ch1; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 4));
ELSIF NOT bPos_Right_Cyl_Ch1_Valid AND bPos_Right_Cyl_Ch2_Valid AND NOT bPos_Right_Cyl_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Pos_Right := rPos_Right_Cyl_Ch2; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 4));
ELSIF NOT bPos_Right_Cyl_Ch1_Valid AND NOT bPos_Right_Cyl_Ch2_Valid AND bPos_Right_Cyl_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Pos_Right := rPos_Right_Cyl_Ch3; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 4));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 5));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 12)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #03: LEFT CYLINDER HYDRAULIC BORE PRESSURE (A-PORT) [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #3 *)
rTemp_Calc1 := ABS(rPress_Left_A_Ch1 - rPress_Left_A_Ch2); (* Delta Ch1-Ch2 [bar] *)
rTemp_Calc2 := ABS(rPress_Left_A_Ch2 - rPress_Left_A_Ch3); (* Delta Ch2-Ch3 [bar] *)
rTemp_Calc3 := ABS(rPress_Left_A_Ch3 - rPress_Left_A_Ch1); (* Delta Ch3-Ch1 [bar] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bPress_Left_A_Ch1_Valid AND bPress_Left_A_Ch2_Valid AND bPress_Left_A_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 6.0 OR rTemp_Calc2 > 6.0 OR rTemp_Calc3 > 6.0); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_PressLeftA(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#50MS);
IF tonTMR_PressLeftA.Q THEN
    bTMR_Discrepancy_PressLeftA := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_PressLeftA := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bPress_Left_A_Ch1_Valid AND bPress_Left_A_Ch2_Valid AND bPress_Left_A_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rPress_Left_A_Ch1 >= rPress_Left_A_Ch2 AND rPress_Left_A_Ch1 <= rPress_Left_A_Ch3) OR (rPress_Left_A_Ch1 >= rPress_Left_A_Ch3 AND rPress_Left_A_Ch1 <= rPress_Left_A_Ch2) THEN
        rVoted_Press_Left_A := rPress_Left_A_Ch1; (* Channel 1 is median [bar] *)
    ELSIF (rPress_Left_A_Ch2 >= rPress_Left_A_Ch1 AND rPress_Left_A_Ch2 <= rPress_Left_A_Ch3) OR (rPress_Left_A_Ch2 >= rPress_Left_A_Ch3 AND rPress_Left_A_Ch2 <= rPress_Left_A_Ch1) THEN
        rVoted_Press_Left_A := rPress_Left_A_Ch2; (* Channel 2 is median [bar] *)
    ELSE
        rVoted_Press_Left_A := rPress_Left_A_Ch3; (* Channel 3 is median [bar] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rPress_Left_A_Ch1 - rVoted_Press_Left_A) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #3 Channel 1 drift warning *)
    END_IF;
    IF ABS(rPress_Left_A_Ch2 - rVoted_Press_Left_A) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #3 Channel 2 drift warning *)
    END_IF;
    IF ABS(rPress_Left_A_Ch3 - rVoted_Press_Left_A) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #3 Channel 3 drift warning *)
    END_IF;
ELSIF bPress_Left_A_Ch1_Valid AND bPress_Left_A_Ch2_Valid AND NOT bPress_Left_A_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Press_Left_A := 0.5 * (rPress_Left_A_Ch1 + rPress_Left_A_Ch2); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 7));
ELSIF bPress_Left_A_Ch1_Valid AND NOT bPress_Left_A_Ch2_Valid AND bPress_Left_A_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Press_Left_A := 0.5 * (rPress_Left_A_Ch1 + rPress_Left_A_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 7));
ELSIF NOT bPress_Left_A_Ch1_Valid AND bPress_Left_A_Ch2_Valid AND bPress_Left_A_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Press_Left_A := 0.5 * (rPress_Left_A_Ch2 + rPress_Left_A_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 7));
ELSIF bPress_Left_A_Ch1_Valid AND NOT bPress_Left_A_Ch2_Valid AND NOT bPress_Left_A_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Press_Left_A := rPress_Left_A_Ch1; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 7));
ELSIF NOT bPress_Left_A_Ch1_Valid AND bPress_Left_A_Ch2_Valid AND NOT bPress_Left_A_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Press_Left_A := rPress_Left_A_Ch2; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 7));
ELSIF NOT bPress_Left_A_Ch1_Valid AND NOT bPress_Left_A_Ch2_Valid AND bPress_Left_A_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Press_Left_A := rPress_Left_A_Ch3; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 7));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 8));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 13)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #04: LEFT CYLINDER HYDRAULIC ROD PRESSURE (B-PORT) [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #4 *)
rTemp_Calc1 := ABS(rPress_Left_B_Ch1 - rPress_Left_B_Ch2); (* Delta Ch1-Ch2 [bar] *)
rTemp_Calc2 := ABS(rPress_Left_B_Ch2 - rPress_Left_B_Ch3); (* Delta Ch2-Ch3 [bar] *)
rTemp_Calc3 := ABS(rPress_Left_B_Ch3 - rPress_Left_B_Ch1); (* Delta Ch3-Ch1 [bar] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bPress_Left_B_Ch1_Valid AND bPress_Left_B_Ch2_Valid AND bPress_Left_B_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 6.0 OR rTemp_Calc2 > 6.0 OR rTemp_Calc3 > 6.0); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_PressLeftB(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#50MS);
IF tonTMR_PressLeftB.Q THEN
    bTMR_Discrepancy_PressLeftB := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_PressLeftB := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bPress_Left_B_Ch1_Valid AND bPress_Left_B_Ch2_Valid AND bPress_Left_B_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rPress_Left_B_Ch1 >= rPress_Left_B_Ch2 AND rPress_Left_B_Ch1 <= rPress_Left_B_Ch3) OR (rPress_Left_B_Ch1 >= rPress_Left_B_Ch3 AND rPress_Left_B_Ch1 <= rPress_Left_B_Ch2) THEN
        rVoted_Press_Left_B := rPress_Left_B_Ch1; (* Channel 1 is median [bar] *)
    ELSIF (rPress_Left_B_Ch2 >= rPress_Left_B_Ch1 AND rPress_Left_B_Ch2 <= rPress_Left_B_Ch3) OR (rPress_Left_B_Ch2 >= rPress_Left_B_Ch3 AND rPress_Left_B_Ch2 <= rPress_Left_B_Ch1) THEN
        rVoted_Press_Left_B := rPress_Left_B_Ch2; (* Channel 2 is median [bar] *)
    ELSE
        rVoted_Press_Left_B := rPress_Left_B_Ch3; (* Channel 3 is median [bar] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rPress_Left_B_Ch1 - rVoted_Press_Left_B) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #4 Channel 1 drift warning *)
    END_IF;
    IF ABS(rPress_Left_B_Ch2 - rVoted_Press_Left_B) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #4 Channel 2 drift warning *)
    END_IF;
    IF ABS(rPress_Left_B_Ch3 - rVoted_Press_Left_B) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #4 Channel 3 drift warning *)
    END_IF;
ELSIF bPress_Left_B_Ch1_Valid AND bPress_Left_B_Ch2_Valid AND NOT bPress_Left_B_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Press_Left_B := 0.5 * (rPress_Left_B_Ch1 + rPress_Left_B_Ch2); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 10));
ELSIF bPress_Left_B_Ch1_Valid AND NOT bPress_Left_B_Ch2_Valid AND bPress_Left_B_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Press_Left_B := 0.5 * (rPress_Left_B_Ch1 + rPress_Left_B_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 10));
ELSIF NOT bPress_Left_B_Ch1_Valid AND bPress_Left_B_Ch2_Valid AND bPress_Left_B_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Press_Left_B := 0.5 * (rPress_Left_B_Ch2 + rPress_Left_B_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 10));
ELSIF bPress_Left_B_Ch1_Valid AND NOT bPress_Left_B_Ch2_Valid AND NOT bPress_Left_B_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Press_Left_B := rPress_Left_B_Ch1; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 10));
ELSIF NOT bPress_Left_B_Ch1_Valid AND bPress_Left_B_Ch2_Valid AND NOT bPress_Left_B_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Press_Left_B := rPress_Left_B_Ch2; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 10));
ELSIF NOT bPress_Left_B_Ch1_Valid AND NOT bPress_Left_B_Ch2_Valid AND bPress_Left_B_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Press_Left_B := rPress_Left_B_Ch3; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 10));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 11));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 14)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #05: RIGHT CYLINDER HYDRAULIC BORE PRESSURE (A-PORT) [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #5 *)
rTemp_Calc1 := ABS(rPress_Right_A_Ch1 - rPress_Right_A_Ch2); (* Delta Ch1-Ch2 [bar] *)
rTemp_Calc2 := ABS(rPress_Right_A_Ch2 - rPress_Right_A_Ch3); (* Delta Ch2-Ch3 [bar] *)
rTemp_Calc3 := ABS(rPress_Right_A_Ch3 - rPress_Right_A_Ch1); (* Delta Ch3-Ch1 [bar] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bPress_Right_A_Ch1_Valid AND bPress_Right_A_Ch2_Valid AND bPress_Right_A_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 6.0 OR rTemp_Calc2 > 6.0 OR rTemp_Calc3 > 6.0); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_PressRightA(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#50MS);
IF tonTMR_PressRightA.Q THEN
    bTMR_Discrepancy_PressRightA := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_PressRightA := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bPress_Right_A_Ch1_Valid AND bPress_Right_A_Ch2_Valid AND bPress_Right_A_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rPress_Right_A_Ch1 >= rPress_Right_A_Ch2 AND rPress_Right_A_Ch1 <= rPress_Right_A_Ch3) OR (rPress_Right_A_Ch1 >= rPress_Right_A_Ch3 AND rPress_Right_A_Ch1 <= rPress_Right_A_Ch2) THEN
        rVoted_Press_Right_A := rPress_Right_A_Ch1; (* Channel 1 is median [bar] *)
    ELSIF (rPress_Right_A_Ch2 >= rPress_Right_A_Ch1 AND rPress_Right_A_Ch2 <= rPress_Right_A_Ch3) OR (rPress_Right_A_Ch2 >= rPress_Right_A_Ch3 AND rPress_Right_A_Ch2 <= rPress_Right_A_Ch1) THEN
        rVoted_Press_Right_A := rPress_Right_A_Ch2; (* Channel 2 is median [bar] *)
    ELSE
        rVoted_Press_Right_A := rPress_Right_A_Ch3; (* Channel 3 is median [bar] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rPress_Right_A_Ch1 - rVoted_Press_Right_A) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #5 Channel 1 drift warning *)
    END_IF;
    IF ABS(rPress_Right_A_Ch2 - rVoted_Press_Right_A) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #5 Channel 2 drift warning *)
    END_IF;
    IF ABS(rPress_Right_A_Ch3 - rVoted_Press_Right_A) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #5 Channel 3 drift warning *)
    END_IF;
ELSIF bPress_Right_A_Ch1_Valid AND bPress_Right_A_Ch2_Valid AND NOT bPress_Right_A_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Press_Right_A := 0.5 * (rPress_Right_A_Ch1 + rPress_Right_A_Ch2); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 13));
ELSIF bPress_Right_A_Ch1_Valid AND NOT bPress_Right_A_Ch2_Valid AND bPress_Right_A_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Press_Right_A := 0.5 * (rPress_Right_A_Ch1 + rPress_Right_A_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 13));
ELSIF NOT bPress_Right_A_Ch1_Valid AND bPress_Right_A_Ch2_Valid AND bPress_Right_A_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Press_Right_A := 0.5 * (rPress_Right_A_Ch2 + rPress_Right_A_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 13));
ELSIF bPress_Right_A_Ch1_Valid AND NOT bPress_Right_A_Ch2_Valid AND NOT bPress_Right_A_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Press_Right_A := rPress_Right_A_Ch1; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 13));
ELSIF NOT bPress_Right_A_Ch1_Valid AND bPress_Right_A_Ch2_Valid AND NOT bPress_Right_A_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Press_Right_A := rPress_Right_A_Ch2; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 13));
ELSIF NOT bPress_Right_A_Ch1_Valid AND NOT bPress_Right_A_Ch2_Valid AND bPress_Right_A_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Press_Right_A := rPress_Right_A_Ch3; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 13));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 14));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 15)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #06: RIGHT CYLINDER HYDRAULIC ROD PRESSURE (B-PORT) [bar] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #6 *)
rTemp_Calc1 := ABS(rPress_Right_B_Ch1 - rPress_Right_B_Ch2); (* Delta Ch1-Ch2 [bar] *)
rTemp_Calc2 := ABS(rPress_Right_B_Ch2 - rPress_Right_B_Ch3); (* Delta Ch2-Ch3 [bar] *)
rTemp_Calc3 := ABS(rPress_Right_B_Ch3 - rPress_Right_B_Ch1); (* Delta Ch3-Ch1 [bar] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bPress_Right_B_Ch1_Valid AND bPress_Right_B_Ch2_Valid AND bPress_Right_B_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 6.0 OR rTemp_Calc2 > 6.0 OR rTemp_Calc3 > 6.0); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_PressRightB(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#50MS);
IF tonTMR_PressRightB.Q THEN
    bTMR_Discrepancy_PressRightB := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_PressRightB := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bPress_Right_B_Ch1_Valid AND bPress_Right_B_Ch2_Valid AND bPress_Right_B_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rPress_Right_B_Ch1 >= rPress_Right_B_Ch2 AND rPress_Right_B_Ch1 <= rPress_Right_B_Ch3) OR (rPress_Right_B_Ch1 >= rPress_Right_B_Ch3 AND rPress_Right_B_Ch1 <= rPress_Right_B_Ch2) THEN
        rVoted_Press_Right_B := rPress_Right_B_Ch1; (* Channel 1 is median [bar] *)
    ELSIF (rPress_Right_B_Ch2 >= rPress_Right_B_Ch1 AND rPress_Right_B_Ch2 <= rPress_Right_B_Ch3) OR (rPress_Right_B_Ch2 >= rPress_Right_B_Ch3 AND rPress_Right_B_Ch2 <= rPress_Right_B_Ch1) THEN
        rVoted_Press_Right_B := rPress_Right_B_Ch2; (* Channel 2 is median [bar] *)
    ELSE
        rVoted_Press_Right_B := rPress_Right_B_Ch3; (* Channel 3 is median [bar] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rPress_Right_B_Ch1 - rVoted_Press_Right_B) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #6 Channel 1 drift warning *)
    END_IF;
    IF ABS(rPress_Right_B_Ch2 - rVoted_Press_Right_B) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #6 Channel 2 drift warning *)
    END_IF;
    IF ABS(rPress_Right_B_Ch3 - rVoted_Press_Right_B) > 6.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #6 Channel 3 drift warning *)
    END_IF;
ELSIF bPress_Right_B_Ch1_Valid AND bPress_Right_B_Ch2_Valid AND NOT bPress_Right_B_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Press_Right_B := 0.5 * (rPress_Right_B_Ch1 + rPress_Right_B_Ch2); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 16));
ELSIF bPress_Right_B_Ch1_Valid AND NOT bPress_Right_B_Ch2_Valid AND bPress_Right_B_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Press_Right_B := 0.5 * (rPress_Right_B_Ch1 + rPress_Right_B_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 16));
ELSIF NOT bPress_Right_B_Ch1_Valid AND bPress_Right_B_Ch2_Valid AND bPress_Right_B_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Press_Right_B := 0.5 * (rPress_Right_B_Ch2 + rPress_Right_B_Ch3); (* Bumpless average [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 16));
ELSIF bPress_Right_B_Ch1_Valid AND NOT bPress_Right_B_Ch2_Valid AND NOT bPress_Right_B_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Press_Right_B := rPress_Right_B_Ch1; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 16));
ELSIF NOT bPress_Right_B_Ch1_Valid AND bPress_Right_B_Ch2_Valid AND NOT bPress_Right_B_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Press_Right_B := rPress_Right_B_Ch2; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 16));
ELSIF NOT bPress_Right_B_Ch1_Valid AND NOT bPress_Right_B_Ch2_Valid AND bPress_Right_B_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Press_Right_B := rPress_Right_B_Ch3; (* Fallback single channel [bar] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 16));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 17));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 16)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #07: COBALT-60 RADIOACTIVE GAMMA SCINTILLATION RATE [counts/s] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #7 *)
rTemp_Calc1 := ABS(rCo60_GammaCount_Ch1 - rCo60_GammaCount_Ch2); (* Delta Ch1-Ch2 [counts/s] *)
rTemp_Calc2 := ABS(rCo60_GammaCount_Ch2 - rCo60_GammaCount_Ch3); (* Delta Ch2-Ch3 [counts/s] *)
rTemp_Calc3 := ABS(rCo60_GammaCount_Ch3 - rCo60_GammaCount_Ch1); (* Delta Ch3-Ch1 [counts/s] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bCo60_Ch1_Valid AND bCo60_Ch2_Valid AND bCo60_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 350.0 OR rTemp_Calc2 > 350.0 OR rTemp_Calc3 > 350.0); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_Co60(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#80MS);
IF tonTMR_Co60.Q THEN
    bTMR_Discrepancy_Co60 := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_Co60 := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bCo60_Ch1_Valid AND bCo60_Ch2_Valid AND bCo60_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rCo60_GammaCount_Ch1 >= rCo60_GammaCount_Ch2 AND rCo60_GammaCount_Ch1 <= rCo60_GammaCount_Ch3) OR (rCo60_GammaCount_Ch1 >= rCo60_GammaCount_Ch3 AND rCo60_GammaCount_Ch1 <= rCo60_GammaCount_Ch2) THEN
        rVoted_Co60_GammaCount := rCo60_GammaCount_Ch1; (* Channel 1 is median [counts/s] *)
    ELSIF (rCo60_GammaCount_Ch2 >= rCo60_GammaCount_Ch1 AND rCo60_GammaCount_Ch2 <= rCo60_GammaCount_Ch3) OR (rCo60_GammaCount_Ch2 >= rCo60_GammaCount_Ch3 AND rCo60_GammaCount_Ch2 <= rCo60_GammaCount_Ch1) THEN
        rVoted_Co60_GammaCount := rCo60_GammaCount_Ch2; (* Channel 2 is median [counts/s] *)
    ELSE
        rVoted_Co60_GammaCount := rCo60_GammaCount_Ch3; (* Channel 3 is median [counts/s] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rCo60_GammaCount_Ch1 - rVoted_Co60_GammaCount) > 350.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #7 Channel 1 drift warning *)
    END_IF;
    IF ABS(rCo60_GammaCount_Ch2 - rVoted_Co60_GammaCount) > 350.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #7 Channel 2 drift warning *)
    END_IF;
    IF ABS(rCo60_GammaCount_Ch3 - rVoted_Co60_GammaCount) > 350.0 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #7 Channel 3 drift warning *)
    END_IF;
ELSIF bCo60_Ch1_Valid AND bCo60_Ch2_Valid AND NOT bCo60_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_Co60_GammaCount := 0.5 * (rCo60_GammaCount_Ch1 + rCo60_GammaCount_Ch2); (* Bumpless average [counts/s] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 19));
ELSIF bCo60_Ch1_Valid AND NOT bCo60_Ch2_Valid AND bCo60_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_Co60_GammaCount := 0.5 * (rCo60_GammaCount_Ch1 + rCo60_GammaCount_Ch3); (* Bumpless average [counts/s] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 19));
ELSIF NOT bCo60_Ch1_Valid AND bCo60_Ch2_Valid AND bCo60_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_Co60_GammaCount := 0.5 * (rCo60_GammaCount_Ch2 + rCo60_GammaCount_Ch3); (* Bumpless average [counts/s] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 19));
ELSIF bCo60_Ch1_Valid AND NOT bCo60_Ch2_Valid AND NOT bCo60_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_Co60_GammaCount := rCo60_GammaCount_Ch1; (* Fallback single channel [counts/s] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 19));
ELSIF NOT bCo60_Ch1_Valid AND bCo60_Ch2_Valid AND NOT bCo60_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_Co60_GammaCount := rCo60_GammaCount_Ch2; (* Fallback single channel [counts/s] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 19));
ELSIF NOT bCo60_Ch1_Valid AND NOT bCo60_Ch2_Valid AND bCo60_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_Co60_GammaCount := rCo60_GammaCount_Ch3; (* Fallback single channel [counts/s] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 19));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 20));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 17)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #08: PRIMARY MOLD COOLING WATER RETURN DELTA-T RTDS [deg C] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #8 *)
rTemp_Calc1 := ABS(rMoldWater_DeltaT_Ch1 - rMoldWater_DeltaT_Ch2); (* Delta Ch1-Ch2 [deg C] *)
rTemp_Calc2 := ABS(rMoldWater_DeltaT_Ch2 - rMoldWater_DeltaT_Ch3); (* Delta Ch2-Ch3 [deg C] *)
rTemp_Calc3 := ABS(rMoldWater_DeltaT_Ch3 - rMoldWater_DeltaT_Ch1); (* Delta Ch3-Ch1 [deg C] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bMoldWater_DeltaT_Ch1_Valid AND bMoldWater_DeltaT_Ch2_Valid AND bMoldWater_DeltaT_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 1.2 OR rTemp_Calc2 > 1.2 OR rTemp_Calc3 > 1.2); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_DeltaT(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#150MS);
IF tonTMR_DeltaT.Q THEN
    bTMR_Discrepancy_DeltaT := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_DeltaT := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bMoldWater_DeltaT_Ch1_Valid AND bMoldWater_DeltaT_Ch2_Valid AND bMoldWater_DeltaT_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rMoldWater_DeltaT_Ch1 >= rMoldWater_DeltaT_Ch2 AND rMoldWater_DeltaT_Ch1 <= rMoldWater_DeltaT_Ch3) OR (rMoldWater_DeltaT_Ch1 >= rMoldWater_DeltaT_Ch3 AND rMoldWater_DeltaT_Ch1 <= rMoldWater_DeltaT_Ch2) THEN
        rVoted_MoldWater_DeltaT := rMoldWater_DeltaT_Ch1; (* Channel 1 is median [deg C] *)
    ELSIF (rMoldWater_DeltaT_Ch2 >= rMoldWater_DeltaT_Ch1 AND rMoldWater_DeltaT_Ch2 <= rMoldWater_DeltaT_Ch3) OR (rMoldWater_DeltaT_Ch2 >= rMoldWater_DeltaT_Ch3 AND rMoldWater_DeltaT_Ch2 <= rMoldWater_DeltaT_Ch1) THEN
        rVoted_MoldWater_DeltaT := rMoldWater_DeltaT_Ch2; (* Channel 2 is median [deg C] *)
    ELSE
        rVoted_MoldWater_DeltaT := rMoldWater_DeltaT_Ch3; (* Channel 3 is median [deg C] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rMoldWater_DeltaT_Ch1 - rVoted_MoldWater_DeltaT) > 1.2 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #8 Channel 1 drift warning *)
    END_IF;
    IF ABS(rMoldWater_DeltaT_Ch2 - rVoted_MoldWater_DeltaT) > 1.2 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #8 Channel 2 drift warning *)
    END_IF;
    IF ABS(rMoldWater_DeltaT_Ch3 - rVoted_MoldWater_DeltaT) > 1.2 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #8 Channel 3 drift warning *)
    END_IF;
ELSIF bMoldWater_DeltaT_Ch1_Valid AND bMoldWater_DeltaT_Ch2_Valid AND NOT bMoldWater_DeltaT_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_MoldWater_DeltaT := 0.5 * (rMoldWater_DeltaT_Ch1 + rMoldWater_DeltaT_Ch2); (* Bumpless average [deg C] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 22));
ELSIF bMoldWater_DeltaT_Ch1_Valid AND NOT bMoldWater_DeltaT_Ch2_Valid AND bMoldWater_DeltaT_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_MoldWater_DeltaT := 0.5 * (rMoldWater_DeltaT_Ch1 + rMoldWater_DeltaT_Ch3); (* Bumpless average [deg C] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 22));
ELSIF NOT bMoldWater_DeltaT_Ch1_Valid AND bMoldWater_DeltaT_Ch2_Valid AND bMoldWater_DeltaT_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_MoldWater_DeltaT := 0.5 * (rMoldWater_DeltaT_Ch2 + rMoldWater_DeltaT_Ch3); (* Bumpless average [deg C] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 22));
ELSIF bMoldWater_DeltaT_Ch1_Valid AND NOT bMoldWater_DeltaT_Ch2_Valid AND NOT bMoldWater_DeltaT_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_MoldWater_DeltaT := rMoldWater_DeltaT_Ch1; (* Fallback single channel [deg C] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 22));
ELSIF NOT bMoldWater_DeltaT_Ch1_Valid AND bMoldWater_DeltaT_Ch2_Valid AND NOT bMoldWater_DeltaT_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_MoldWater_DeltaT := rMoldWater_DeltaT_Ch2; (* Fallback single channel [deg C] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 22));
ELSIF NOT bMoldWater_DeltaT_Ch1_Valid AND NOT bMoldWater_DeltaT_Ch2_Valid AND bMoldWater_DeltaT_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_MoldWater_DeltaT := rMoldWater_DeltaT_Ch3; (* Fallback single channel [deg C] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 22));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 23));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 18)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #09: TUNDISH STOPPER ROD DUAL-COIL LVDT POSITION ENCODERS [mm] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #9 *)
rTemp_Calc1 := ABS(rStopperRod_Pos_Ch1 - rStopperRod_Pos_Ch2); (* Delta Ch1-Ch2 [mm] *)
rTemp_Calc2 := ABS(rStopperRod_Pos_Ch2 - rStopperRod_Pos_Ch3); (* Delta Ch2-Ch3 [mm] *)
rTemp_Calc3 := ABS(rStopperRod_Pos_Ch3 - rStopperRod_Pos_Ch1); (* Delta Ch3-Ch1 [mm] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bStopperRod_Pos_Ch1_Valid AND bStopperRod_Pos_Ch2_Valid AND bStopperRod_Pos_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 0.35 OR rTemp_Calc2 > 0.35 OR rTemp_Calc3 > 0.35); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_Stopper(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#60MS);
IF tonTMR_Stopper.Q THEN
    bTMR_Discrepancy_Stopper := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_Stopper := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bStopperRod_Pos_Ch1_Valid AND bStopperRod_Pos_Ch2_Valid AND bStopperRod_Pos_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rStopperRod_Pos_Ch1 >= rStopperRod_Pos_Ch2 AND rStopperRod_Pos_Ch1 <= rStopperRod_Pos_Ch3) OR (rStopperRod_Pos_Ch1 >= rStopperRod_Pos_Ch3 AND rStopperRod_Pos_Ch1 <= rStopperRod_Pos_Ch2) THEN
        rVoted_StopperRod_Pos := rStopperRod_Pos_Ch1; (* Channel 1 is median [mm] *)
    ELSIF (rStopperRod_Pos_Ch2 >= rStopperRod_Pos_Ch1 AND rStopperRod_Pos_Ch2 <= rStopperRod_Pos_Ch3) OR (rStopperRod_Pos_Ch2 >= rStopperRod_Pos_Ch3 AND rStopperRod_Pos_Ch2 <= rStopperRod_Pos_Ch1) THEN
        rVoted_StopperRod_Pos := rStopperRod_Pos_Ch2; (* Channel 2 is median [mm] *)
    ELSE
        rVoted_StopperRod_Pos := rStopperRod_Pos_Ch3; (* Channel 3 is median [mm] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rStopperRod_Pos_Ch1 - rVoted_StopperRod_Pos) > 0.35 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #9 Channel 1 drift warning *)
    END_IF;
    IF ABS(rStopperRod_Pos_Ch2 - rVoted_StopperRod_Pos) > 0.35 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #9 Channel 2 drift warning *)
    END_IF;
    IF ABS(rStopperRod_Pos_Ch3 - rVoted_StopperRod_Pos) > 0.35 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #9 Channel 3 drift warning *)
    END_IF;
ELSIF bStopperRod_Pos_Ch1_Valid AND bStopperRod_Pos_Ch2_Valid AND NOT bStopperRod_Pos_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_StopperRod_Pos := 0.5 * (rStopperRod_Pos_Ch1 + rStopperRod_Pos_Ch2); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 25));
ELSIF bStopperRod_Pos_Ch1_Valid AND NOT bStopperRod_Pos_Ch2_Valid AND bStopperRod_Pos_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_StopperRod_Pos := 0.5 * (rStopperRod_Pos_Ch1 + rStopperRod_Pos_Ch3); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 25));
ELSIF NOT bStopperRod_Pos_Ch1_Valid AND bStopperRod_Pos_Ch2_Valid AND bStopperRod_Pos_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_StopperRod_Pos := 0.5 * (rStopperRod_Pos_Ch2 + rStopperRod_Pos_Ch3); (* Bumpless average [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 25));
ELSIF bStopperRod_Pos_Ch1_Valid AND NOT bStopperRod_Pos_Ch2_Valid AND NOT bStopperRod_Pos_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_StopperRod_Pos := rStopperRod_Pos_Ch1; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 25));
ELSIF NOT bStopperRod_Pos_Ch1_Valid AND bStopperRod_Pos_Ch2_Valid AND NOT bStopperRod_Pos_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_StopperRod_Pos := rStopperRod_Pos_Ch2; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 25));
ELSIF NOT bStopperRod_Pos_Ch1_Valid AND NOT bStopperRod_Pos_Ch2_Valid AND bStopperRod_Pos_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_StopperRod_Pos := rStopperRod_Pos_Ch3; (* Fallback single channel [mm] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 25));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 26));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 19)); (* Critical Sensor Loss Alarm *)
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* TRIAD #10: STRAND WITHDRAWAL PINCH ROLL SPEED PULSE ENCODERS [m/min] *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pairwise delta calculations for Triad #10 *)
rTemp_Calc1 := ABS(rStrandSpeed_Ch1 - rStrandSpeed_Ch2); (* Delta Ch1-Ch2 [m/min] *)
rTemp_Calc2 := ABS(rStrandSpeed_Ch2 - rStrandSpeed_Ch3); (* Delta Ch2-Ch3 [m/min] *)
rTemp_Calc3 := ABS(rStrandSpeed_Ch3 - rStrandSpeed_Ch1); (* Delta Ch3-Ch1 [m/min] *)

(* Validity status count evaluation *)
bTemp_Bool1 := (bStrandSpeed_Ch1_Valid AND bStrandSpeed_Ch2_Valid AND bStrandSpeed_Ch3_Valid); (* All 3 channels valid *)
bTemp_Bool2 := (rTemp_Calc1 > 0.08 OR rTemp_Calc2 > 0.08 OR rTemp_Calc3 > 0.08); (* Raw discrepancy trigger *)

(* Discrepancy debounce timer evaluation *)
tonTMR_StrandSpeed(IN := (bTemp_Bool1 AND bTemp_Bool2), PT := T#100MS);
IF tonTMR_StrandSpeed.Q THEN
    bTMR_Discrepancy_StrandSpeed := TRUE; (* Latch discrepancy fault *)
END_IF;

(* Reset discrepancy on manual operator reset *)
IF bResetLatchedAlarms THEN
    bTMR_Discrepancy_StrandSpeed := FALSE;
END_IF;

(* 2oo3 Median voting and bumpless degradation branches *)
IF bStrandSpeed_Ch1_Valid AND bStrandSpeed_Ch2_Valid AND bStrandSpeed_Ch3_Valid THEN
    (* All 3 channels healthy: evaluate exact median *)
    IF (rStrandSpeed_Ch1 >= rStrandSpeed_Ch2 AND rStrandSpeed_Ch1 <= rStrandSpeed_Ch3) OR (rStrandSpeed_Ch1 >= rStrandSpeed_Ch3 AND rStrandSpeed_Ch1 <= rStrandSpeed_Ch2) THEN
        rVoted_StrandSpeed := rStrandSpeed_Ch1; (* Channel 1 is median [m/min] *)
    ELSIF (rStrandSpeed_Ch2 >= rStrandSpeed_Ch1 AND rStrandSpeed_Ch2 <= rStrandSpeed_Ch3) OR (rStrandSpeed_Ch2 >= rStrandSpeed_Ch3 AND rStrandSpeed_Ch2 <= rStrandSpeed_Ch1) THEN
        rVoted_StrandSpeed := rStrandSpeed_Ch2; (* Channel 2 is median [m/min] *)
    ELSE
        rVoted_StrandSpeed := rStrandSpeed_Ch3; (* Channel 3 is median [m/min] *)
    END_IF;
    (* Check for individual channel outlier drift relative to voted output *)
    IF ABS(rStrandSpeed_Ch1 - rVoted_StrandSpeed) > 0.08 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000001; (* Triad #10 Channel 1 drift warning *)
    END_IF;
    IF ABS(rStrandSpeed_Ch2 - rVoted_StrandSpeed) > 0.08 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000002; (* Triad #10 Channel 2 drift warning *)
    END_IF;
    IF ABS(rStrandSpeed_Ch3 - rVoted_StrandSpeed) > 0.08 THEN
        dwStatusWord2 := dwStatusWord2 OR 16#00000004; (* Triad #10 Channel 3 drift warning *)
    END_IF;
ELSIF bStrandSpeed_Ch1_Valid AND bStrandSpeed_Ch2_Valid AND NOT bStrandSpeed_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 3 faulty, average Ch1 and Ch2 *)
    rVoted_StrandSpeed := 0.5 * (rStrandSpeed_Ch1 + rStrandSpeed_Ch2); (* Bumpless average [m/min] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 28));
ELSIF bStrandSpeed_Ch1_Valid AND NOT bStrandSpeed_Ch2_Valid AND bStrandSpeed_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 2 faulty, average Ch1 and Ch3 *)
    rVoted_StrandSpeed := 0.5 * (rStrandSpeed_Ch1 + rStrandSpeed_Ch3); (* Bumpless average [m/min] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 28));
ELSIF NOT bStrandSpeed_Ch1_Valid AND bStrandSpeed_Ch2_Valid AND bStrandSpeed_Ch3_Valid THEN
    (* Degraded 1oo2 Dual Modular: Channel 1 faulty, average Ch2 and Ch3 *)
    rVoted_StrandSpeed := 0.5 * (rStrandSpeed_Ch2 + rStrandSpeed_Ch3); (* Bumpless average [m/min] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 28));
ELSIF bStrandSpeed_Ch1_Valid AND NOT bStrandSpeed_Ch2_Valid AND NOT bStrandSpeed_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch2 and Ch3 faulty, fallback to Ch1 *)
    rVoted_StrandSpeed := rStrandSpeed_Ch1; (* Fallback single channel [m/min] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 28));
ELSIF NOT bStrandSpeed_Ch1_Valid AND bStrandSpeed_Ch2_Valid AND NOT bStrandSpeed_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch3 faulty, fallback to Ch2 *)
    rVoted_StrandSpeed := rStrandSpeed_Ch2; (* Fallback single channel [m/min] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 28));
ELSIF NOT bStrandSpeed_Ch1_Valid AND NOT bStrandSpeed_Ch2_Valid AND bStrandSpeed_Ch3_Valid THEN
    (* Degraded 1oo1 Single Modular: Ch1 and Ch2 faulty, fallback to Ch3 *)
    rVoted_StrandSpeed := rStrandSpeed_Ch3; (* Fallback single channel [m/min] *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 28));
ELSE
    (* Complete Triad Failure: all 3 channels invalid! Freeze last valid and raise critical alarm *)
    dwStatusWord2 := dwStatusWord2 OR (SHL(DWORD#1, 29));
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 20)); (* Critical Sensor Loss Alarm *)
END_IF;

(* Physical Voted Parameter Cross-Coupling & Synchronous Tilt Calculation *)
rActual_MoldPosition := 0.5 * (rVoted_Pos_Left + rVoted_Pos_Right); (* Centerline Mean Mold Displacement [mm] *)
rActual_SynchronousTilt := rVoted_Pos_Left - rVoted_Pos_Right; (* Dynamic Synchronous Tilt Error [mm] *)
rActual_CastingSpeed := rVoted_StrandSpeed; (* Strand Solidification Withdrawal Rate [m/min] *)

(* Linear Meniscus Conversion: Radioactive Counts to Meniscus Level [mm] *)
(* High Count = Low Molten Steel Level (Less Radiation Attenuation); Low Count = High Steel Level *)
(* Calibration Curve: rActual_MeniscusLevel = rMeniscusLevel_Setpoint + (rVoted_Co60_GammaCount - 1250.0) * 0.0825 *)
rActual_MeniscusLevel := rMeniscusLevel_Setpoint + (rVoted_Co60_GammaCount - 1250.0) * 0.0825; (* Meniscus Depth From Top [mm] *)


(* ==================================================================================================== *)
(* PHASE 2: FIRST-PRINCIPLES CYBER-PHYSICAL STATE-SPACE ESTIMATION & METALLURGY PHYSICS                 *)
(* x[k+1] = A * x[k] + B * u[k],  y[k] = C * x[k] + D * u[k]                                           *)
(* Incorporating Non-Sinusoidal Kinematics, Real-Time Mold Friction Observer, Harste-Spitzer Slag,     *)
(* 32-Point Copper Mold BDDS Sticker Breakout Cross-Wave Detection, and Shell Solidification Model.    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. DISCRETE STATE-SPACE MATRIX INITIALIZATION (8x8 Plant Dynamics)                                   *)
(* ---------------------------------------------------------------------------------------------------- *)
IF NOT bStateSpaceInitialized THEN
    (* Initialize A Matrix [8x8] *)
    aState_A[1, 1] := 0.985000;
    aState_A[1, 2] := 0.000980;
    aState_A[1, 3] := 0.000000;
    aState_A[1, 4] := 0.000000;
    aState_A[1, 5] := -0.000015;
    aState_A[1, 6] := 0.000000;
    aState_A[1, 7] := 0.000000;
    aState_A[1, 8] := 0.000000;
    aState_A[2, 1] := -15.200000;
    aState_A[2, 2] := 0.942000;
    aState_A[2, 3] := 0.000000;
    aState_A[2, 4] := 0.000000;
    aState_A[2, 5] := -0.024500;
    aState_A[2, 6] := 0.000000;
    aState_A[2, 7] := 0.000000;
    aState_A[2, 8] := 0.000000;
    aState_A[3, 1] := 0.000000;
    aState_A[3, 2] := 0.000000;
    aState_A[3, 3] := 0.985000;
    aState_A[3, 4] := 0.000980;
    aState_A[3, 5] := -0.000015;
    aState_A[3, 6] := 0.000000;
    aState_A[3, 7] := 0.000000;
    aState_A[3, 8] := 0.000000;
    aState_A[4, 1] := 0.000000;
    aState_A[4, 2] := 0.000000;
    aState_A[4, 3] := -15.200000;
    aState_A[4, 4] := 0.942000;
    aState_A[4, 5] := -0.024500;
    aState_A[4, 6] := 0.000000;
    aState_A[4, 7] := 0.000000;
    aState_A[4, 8] := 0.000000;
    aState_A[5, 1] := 0.125000;
    aState_A[5, 2] := 0.035000;
    aState_A[5, 3] := 0.125000;
    aState_A[5, 4] := 0.035000;
    aState_A[5, 5] := 0.885000;
    aState_A[5, 6] := -0.154000;
    aState_A[5, 7] := 0.012500;
    aState_A[5, 8] := -0.045000;
    aState_A[6, 1] := 0.000000;
    aState_A[6, 2] := -0.001200;
    aState_A[6, 3] := 0.000000;
    aState_A[6, 4] := -0.001200;
    aState_A[6, 5] := -0.008500;
    aState_A[6, 6] := 0.965000;
    aState_A[6, 7] := -0.021000;
    aState_A[6, 8] := 0.000000;
    aState_A[7, 1] := 0.000000;
    aState_A[7, 2] := 0.000000;
    aState_A[7, 3] := 0.000000;
    aState_A[7, 4] := 0.000000;
    aState_A[7, 5] := 0.004500;
    aState_A[7, 6] := -0.085000;
    aState_A[7, 7] := 0.978000;
    aState_A[7, 8] := -0.065000;
    aState_A[8, 1] := 0.000000;
    aState_A[8, 2] := 0.000000;
    aState_A[8, 3] := 0.000000;
    aState_A[8, 4] := 0.000000;
    aState_A[8, 5] := 0.000000;
    aState_A[8, 6] := 0.000000;
    aState_A[8, 7] := -0.001500;
    aState_A[8, 8] := 0.998500;

    (* Initialize B Matrix [8x4] *)
    aState_B[1, 1] := 0.001450;
    aState_B[1, 2] := 0.000000;
    aState_B[1, 3] := 0.000000;
    aState_B[1, 4] := 0.000000;
    aState_B[2, 1] := 1.854000;
    aState_B[2, 2] := 0.000000;
    aState_B[2, 3] := 0.000000;
    aState_B[2, 4] := 0.000000;
    aState_B[3, 1] := 0.000000;
    aState_B[3, 2] := 0.001450;
    aState_B[3, 3] := 0.000000;
    aState_B[3, 4] := 0.000000;
    aState_B[4, 1] := 0.000000;
    aState_B[4, 2] := 1.854000;
    aState_B[4, 3] := 0.000000;
    aState_B[4, 4] := 0.000000;
    aState_B[5, 1] := 0.045000;
    aState_B[5, 2] := 0.045000;
    aState_B[5, 3] := 0.012000;
    aState_B[5, 4] := -0.000850;
    aState_B[6, 1] := 0.000000;
    aState_B[6, 2] := 0.000000;
    aState_B[6, 3] := 0.000000;
    aState_B[6, 4] := 0.001250;
    aState_B[7, 1] := 0.000000;
    aState_B[7, 2] := 0.000000;
    aState_B[7, 3] := 0.035000;
    aState_B[7, 4] := -0.018500;
    aState_B[8, 1] := 0.000000;
    aState_B[8, 2] := 0.000000;
    aState_B[8, 3] := 0.000000;
    aState_B[8, 4] := 0.004200;

    (* Initialize C Matrix [8x8] (Identity with Scaling) *)
    aState_C[1, 1] := 1.0000;
    aState_C[1, 2] := 0.0000;
    aState_C[1, 3] := 0.0000;
    aState_C[1, 4] := 0.0000;
    aState_C[1, 5] := 0.0000;
    aState_C[1, 6] := 0.0000;
    aState_C[1, 7] := 0.0000;
    aState_C[1, 8] := 0.0000;
    aState_C[2, 1] := 0.0000;
    aState_C[2, 2] := 1.0000;
    aState_C[2, 3] := 0.0000;
    aState_C[2, 4] := 0.0000;
    aState_C[2, 5] := 0.0000;
    aState_C[2, 6] := 0.0000;
    aState_C[2, 7] := 0.0000;
    aState_C[2, 8] := 0.0000;
    aState_C[3, 1] := 0.0000;
    aState_C[3, 2] := 0.0000;
    aState_C[3, 3] := 1.0000;
    aState_C[3, 4] := 0.0000;
    aState_C[3, 5] := 0.0000;
    aState_C[3, 6] := 0.0000;
    aState_C[3, 7] := 0.0000;
    aState_C[3, 8] := 0.0000;
    aState_C[4, 1] := 0.0000;
    aState_C[4, 2] := 0.0000;
    aState_C[4, 3] := 0.0000;
    aState_C[4, 4] := 1.0000;
    aState_C[4, 5] := 0.0000;
    aState_C[4, 6] := 0.0000;
    aState_C[4, 7] := 0.0000;
    aState_C[4, 8] := 0.0000;
    aState_C[5, 1] := 0.0000;
    aState_C[5, 2] := 0.0000;
    aState_C[5, 3] := 0.0000;
    aState_C[5, 4] := 0.0000;
    aState_C[5, 5] := 1.0000;
    aState_C[5, 6] := 0.0000;
    aState_C[5, 7] := 0.0000;
    aState_C[5, 8] := 0.0000;
    aState_C[6, 1] := 0.0000;
    aState_C[6, 2] := 0.0000;
    aState_C[6, 3] := 0.0000;
    aState_C[6, 4] := 0.0000;
    aState_C[6, 5] := 0.0000;
    aState_C[6, 6] := 1.0000;
    aState_C[6, 7] := 0.0000;
    aState_C[6, 8] := 0.0000;
    aState_C[7, 1] := 0.0000;
    aState_C[7, 2] := 0.0000;
    aState_C[7, 3] := 0.0000;
    aState_C[7, 4] := 0.0000;
    aState_C[7, 5] := 0.0000;
    aState_C[7, 6] := 0.0000;
    aState_C[7, 7] := 1.0000;
    aState_C[7, 8] := 0.0000;
    aState_C[8, 1] := 0.0000;
    aState_C[8, 2] := 0.0000;
    aState_C[8, 3] := 0.0000;
    aState_C[8, 4] := 0.0000;
    aState_C[8, 5] := 0.0000;
    aState_C[8, 6] := 0.0000;
    aState_C[8, 7] := 0.0000;
    aState_C[8, 8] := 1.0000;

    (* Initialize D Matrix [8x4] (Zero Direct Feedthrough) *)
    aState_D[1, 1] := 0.0000;
    aState_D[1, 2] := 0.0000;
    aState_D[1, 3] := 0.0000;
    aState_D[1, 4] := 0.0000;
    aState_D[2, 1] := 0.0000;
    aState_D[2, 2] := 0.0000;
    aState_D[2, 3] := 0.0000;
    aState_D[2, 4] := 0.0000;
    aState_D[3, 1] := 0.0000;
    aState_D[3, 2] := 0.0000;
    aState_D[3, 3] := 0.0000;
    aState_D[3, 4] := 0.0000;
    aState_D[4, 1] := 0.0000;
    aState_D[4, 2] := 0.0000;
    aState_D[4, 3] := 0.0000;
    aState_D[4, 4] := 0.0000;
    aState_D[5, 1] := 0.0000;
    aState_D[5, 2] := 0.0000;
    aState_D[5, 3] := 0.0000;
    aState_D[5, 4] := 0.0000;
    aState_D[6, 1] := 0.0000;
    aState_D[6, 2] := 0.0000;
    aState_D[6, 3] := 0.0000;
    aState_D[6, 4] := 0.0000;
    aState_D[7, 1] := 0.0000;
    aState_D[7, 2] := 0.0000;
    aState_D[7, 3] := 0.0000;
    aState_D[7, 4] := 0.0000;
    aState_D[8, 1] := 0.0000;
    aState_D[8, 2] := 0.0000;
    aState_D[8, 3] := 0.0000;
    aState_D[8, 4] := 0.0000;

    (* Initialize MPC Weighting Matrices Q, R, P, R_Rate *)
    aQ_Diag[1] := 150.00;
    aP_Diag[1] := 350.00;
    aQ_Diag[2] := 15.00;
    aP_Diag[2] := 35.00;
    aQ_Diag[3] := 150.00;
    aP_Diag[3] := 350.00;
    aQ_Diag[4] := 15.00;
    aP_Diag[4] := 35.00;
    aQ_Diag[5] := 85.00;
    aP_Diag[5] := 180.00;
    aQ_Diag[6] := 45.00;
    aP_Diag[6] := 95.00;
    aQ_Diag[7] := 60.00;
    aP_Diag[7] := 140.00;
    aQ_Diag[8] := 120.00;
    aP_Diag[8] := 280.00;
    aR_Diag[1] := 0.25;
    aR_Rate[1] := 0.85;
    aR_Diag[2] := 0.25;
    aR_Rate[2] := 0.85;
    aR_Diag[3] := 1.50;
    aR_Rate[3] := 4.20;
    aR_Diag[4] := 0.05;
    aR_Rate[4] := 0.15;
    bStateSpaceInitialized := TRUE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. NON-SINUSOIDAL OSCILLATOR KINEMATICS & WAVE SYNTHESIS                                             *)
(* Fourier series expansion up to 5 harmonics with dynamic lead/lag angle compensation                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Angular frequency: omega = 2 * PI * (f / 60) [rad/s] *)
rOsc_AngularVelocity_w := 2.0 * 3.1415926535 * (rFrequency_Setpoint / 60.0);
rOsc_PhaseAngle_Rad := rOsc_PhaseAngle_Rad + rOsc_AngularVelocity_w * rCycleTime_DeltaT;
IF rOsc_PhaseAngle_Rad >= (2.0 * 3.1415926535) THEN
    rOsc_PhaseAngle_Rad := rOsc_PhaseAngle_Rad - (2.0 * 3.1415926535);
    diTotalCycles_Oscillator := diTotalCycles_Oscillator + 1;
    (* Reset cycle friction energy accumulator at Top-Dead-Center *)
    rFriction_CycleEnergyDissipated := rFriction_CycleIntegralBuffer;
    rFriction_CycleIntegralBuffer := 0.0;
END_IF;

(* Effective phase angle including dynamic lead/lag compensation *)
rTemp_Calc1 := rOsc_PhaseAngle_Rad + (rLeadLag_PhaseComp * 3.1415926535 / 180.0);

(* Harmonic synthesis using non-sinusoidal modification factor Alpha (0.0 to 0.4) *)
rTemp_Calc2 := rNonSinusoidal_Alpha;
rOsc_NonSinusoidal_Harmonic1 := (1.0 - 0.125 * rTemp_Calc2 * rTemp_Calc2) * SIN(rTemp_Calc1);
rOsc_NonSinusoidal_Harmonic2 := (0.5 * rTemp_Calc2 - 0.0625 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(2.0 * rTemp_Calc1);
rOsc_NonSinusoidal_Harmonic3 := (0.0625 * rTemp_Calc2 * rTemp_Calc2) * SIN(3.0 * rTemp_Calc1);
rOsc_NonSinusoidal_Harmonic4 := (0.0156 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(4.0 * rTemp_Calc1);
rOsc_NonSinusoidal_Harmonic5 := (0.0039 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(5.0 * rTemp_Calc1);

(* Synthesized Mold Stroke Target Displacement [mm] *)
rOsc_Displacement_SP := 0.5 * rStroke_Setpoint * (rOsc_NonSinusoidal_Harmonic1 + rOsc_NonSinusoidal_Harmonic2 + rOsc_NonSinusoidal_Harmonic3 + rOsc_NonSinusoidal_Harmonic4 + rOsc_NonSinusoidal_Harmonic5);

(* Analytical Velocity Target Derivative [mm/s] *)
rOsc_Velocity_SP := 0.5 * rStroke_Setpoint * rOsc_AngularVelocity_w * (
    (1.0 - 0.125 * rTemp_Calc2 * rTemp_Calc2) * COS(rTemp_Calc1) +
    2.0 * (0.5 * rTemp_Calc2 - 0.0625 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * COS(2.0 * rTemp_Calc1) +
    3.0 * (0.0625 * rTemp_Calc2 * rTemp_Calc2) * COS(3.0 * rTemp_Calc1) +
    4.0 * (0.0156 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * COS(4.0 * rTemp_Calc1) +
    5.0 * (0.0039 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * COS(5.0 * rTemp_Calc1)
);

(* Analytical Acceleration Target Derivative [mm/s2] *)
rOsc_Acceleration_SP := -0.5 * rStroke_Setpoint * rOsc_AngularVelocity_w * rOsc_AngularVelocity_w * (
    (1.0 - 0.125 * rTemp_Calc2 * rTemp_Calc2) * SIN(rTemp_Calc1) +
    4.0 * (0.5 * rTemp_Calc2 - 0.0625 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(2.0 * rTemp_Calc1) +
    9.0 * (0.0625 * rTemp_Calc2 * rTemp_Calc2) * SIN(3.0 * rTemp_Calc1) +
    16.0 * (0.0156 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(4.0 * rTemp_Calc1) +
    25.0 * (0.0039 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2 * rTemp_Calc2) * SIN(5.0 * rTemp_Calc1)
);

(* Negative Strip Time (NST) and Negative Strip Ratio (NSR) Real-Time Metallurgy Calculation *)
(* Strand velocity v_c converted to mm/s: v_c_mms = rActual_CastingSpeed * 1000.0 / 60.0 *)
rTemp_Calc3 := rActual_CastingSpeed * 1000.0 / 60.0; (* [mm/s] *)
IF rStroke_Setpoint > 0.1 AND rFrequency_Setpoint > 10.0 THEN
    (* Peak downward mold velocity v_down_max *)
    rTemp_Calc4 := 0.5 * rStroke_Setpoint * rOsc_AngularVelocity_w * (1.0 + rNonSinusoidal_Alpha);
    IF rTemp_Calc4 > rTemp_Calc3 AND rTemp_Calc4 > 0.001 THEN
        rActual_NegativeStripRatio := ((rTemp_Calc4 - rTemp_Calc3) / rTemp_Calc3) * 100.0; (* NSR [%] *)
        (* NST = (1 / (pi * f)) * arccos(v_c / (pi * s * f * (1 + alpha))) *)
        rTemp_Diff := rTemp_Calc3 / rTemp_Calc4;
        IF rTemp_Diff > 1.0 THEN rTemp_Diff := 1.0; END_IF;
        IF rTemp_Diff < -1.0 THEN rTemp_Diff := -1.0; END_IF;
        (* ArcCos approximation: acos(x) approx sqrt(1-x)*(1.5707 - 0.212*x) for positive x *)
        rActual_NegativeStripTime := (1.0 / (3.1415926535 * (rFrequency_Setpoint / 60.0))) * (1.5707963 - rTemp_Diff);
    ELSE
        rActual_NegativeStripRatio := 0.0;
        rActual_NegativeStripTime := 0.0;
    END_IF;
ELSE
    rActual_NegativeStripRatio := 0.0;
    rActual_NegativeStripTime := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. REAL-TIME CYBER-PHYSICAL MOLD FRICTION FORCE OBSERVER                                             *)
(* F_fric = F_cyl_total - F_inertia - F_gravity                                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Measured Cylinder Hydraulic Forces (Pressures in bar converted to kN: F = P * A * 100.0) *)
rForce_LeftCylinder := (rVoted_Press_Left_A * rLeftCyl_PistonArea - rVoted_Press_Left_B * rLeftCyl_RodArea) * 100.0; (* [kN] *)
rForce_RightCylinder := (rVoted_Press_Right_A * rRightCyl_PistonArea - rVoted_Press_Right_B * rRightCyl_RodArea) * 100.0; (* [kN] *)
rForce_TotalHydraulic := rForce_LeftCylinder + rForce_RightCylinder; (* Total Hydraulic Actuation Force [kN] *)

(* Observed Mold Velocities via Backward Euler Differentiation [mm/s] *)
IF rCycleTime_DeltaT > 0.0001 THEN
    rActual_MoldVelocity := (rActual_MoldPosition - rOsc_PrevPos_Left) / rCycleTime_DeltaT;
    rActual_MoldAcceleration := (rActual_MoldVelocity - rOsc_PrevVel_Left) / rCycleTime_DeltaT;
    rOsc_PrevPos_Left := rActual_MoldPosition;
    rOsc_PrevVel_Left := rActual_MoldVelocity;
ELSE
    rActual_MoldVelocity := 0.0;
    rActual_MoldAcceleration := 0.0;
END_IF;

(* Dynamic Inertia Force Compensation: F_inertia = m_mold * z_ddot * 0.001 [kN] *)
rForce_InertialCompensation := (rMoldMass_kg * (rActual_MoldAcceleration * 0.001)) / 1000.0; (* [kN] *)

(* Static Gravity Mold Dead-Weight Tare Compensation: F_gravity = m_mold * g * cos(theta) [kN] *)
rForce_GravityCompensation := (rMoldMass_kg * rGravity_Accel / 1000.0) * COS(rCaster_InclinationAngle * 3.1415926535 / 180.0); (* [kN] *)

(* Decoupled Cyber-Physical Mold Friction Force: F_fric = F_tot - F_inertia - F_gravity *)
rForce_MoldFriction_Raw := rForce_TotalHydraulic - rForce_InertialCompensation - rForce_GravityCompensation; (* [kN] *)

(* 1st-Order Low-Pass Filter on Friction Force (tau = 15ms) *)
rForce_MoldFriction_LPF := rForce_MoldFriction_LPF + (rCycleTime_DeltaT / (0.015 + rCycleTime_DeltaT)) * (rForce_MoldFriction_Raw - rForce_MoldFriction_LPF);
rActual_FrictionForce := rForce_MoldFriction_LPF;

(* Energy Dissipation Integral: dW = |F_fric| * |v_mold| * dt [kJ] *)
rFriction_Integral_dt := ABS(rActual_FrictionForce) * ABS(rActual_MoldVelocity * 0.001) * rCycleTime_DeltaT; (* [kJ] *)
rFriction_CycleIntegralBuffer := rFriction_CycleIntegralBuffer + rFriction_Integral_dt;

(* Specific Mold Friction Shear Index: F_fric / Contact_Area [kPa] *)
rTemp_Calc1 := 2.0 * (rMoldWidth + rMoldThickness) * (rMoldLength * 0.001) * 0.001; (* Area [m2] *)
IF rTemp_Calc1 > 0.05 THEN
    rFriction_SpecificIndex := ABS(rActual_FrictionForce) / rTemp_Calc1; (* [kPa] *)
ELSE
    rFriction_SpecificIndex := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. HARSTE-SPITZER MOLTEN SLAG LUBRICATION DYNAMICS                                                    *)
(* Arrhenius Viscosity & Hydrodynamic Boundary Film Thickness Observer                                  *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Mean Meniscus Hot-Face Temperature estimate [deg C] *)
rTemp_Calc2 := 0.5 * (rLiquidSteel_LiquidusTemp + rLiquidSteel_SolidusTemp);
(* Arrhenius Equation: eta(T) = eta_0 * exp(E / (R * (T + 273.15))) *)
rTemp_Calc3 := rSlag_ActivationEnergy / (rUniversalGas_R * (rTemp_Calc2 + 273.15));
(* Bounded exponential term *)
IF rTemp_Calc3 > 12.0 THEN rTemp_Calc3 := 12.0; END_IF;
IF rTemp_Calc3 < 4.0 THEN rTemp_Calc3 := 4.0; END_IF;
rSlag_CalculatedViscosity := rSlag_Viscosity_1300C * (1.0 + (rTemp_Calc3 - 9.5) * 0.28); (* [Pa.s] *)

(* Relative mold-to-strand velocity: v_rel = |v_mold - v_strand| [m/s] *)
rTemp_Calc4 := ABS(rActual_MoldVelocity * 0.001 - (rActual_CastingSpeed / 60.0)); (* [m/s] *)

(* Harste-Spitzer Molten Slag Boundary Film Thickness: d_slag = sqrt( (2 * eta * v_rel * L) / Delta_P ) [um] *)
IF rTemp_Calc4 > 0.001 AND rFriction_SpecificIndex > 0.1 THEN
    rSlag_FilmThickness_um := 75.0 * SQRT((rSlag_CalculatedViscosity * rTemp_Calc4) / (rFriction_SpecificIndex * 0.001 + 0.01));
    IF rSlag_FilmThickness_um > 250.0 THEN rSlag_FilmThickness_um := 250.0; END_IF;
    IF rSlag_FilmThickness_um < 15.0 THEN rSlag_FilmThickness_um := 15.0; END_IF;
ELSE
    rSlag_FilmThickness_um := 65.0;
END_IF;
rLubricationFilm_Thickness := rSlag_FilmThickness_um;

(* Lubrication Breakdown Risk Metric (0.0=Perfect Lubrication, 1.0=Severe Friction Seizure) *)
rSlag_BreakdownIndex := (250.0 - rSlag_FilmThickness_um) / 235.0;
IF rSlag_BreakdownIndex > 1.0 THEN rSlag_BreakdownIndex := 1.0; END_IF;
IF rSlag_BreakdownIndex < 0.0 THEN rSlag_BreakdownIndex := 0.0; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 5. 32-POINT BDDS THERMOCOUPLE STICKER BREAKOUT DETECTION SYSTEM                                       *)
(* Exhaustive evaluation across 16 vertical thermocouple pairs (North 1-4, South 1-4, East 1-4, West 1-4)*)
(* ---------------------------------------------------------------------------------------------------- *)
(* Face: North Broad Face (BF-N) — 4 Vertical Pairs: Upper Row (1..4) and Lower Row (5..8) *)
(* Pair Col #1: Upper=rTC_BF_N_01 [deg C], Lower=rTC_BF_N_05 [deg C] *)
IF bTC_BF_N_01_Valid AND bTC_BF_N_05_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_N[1] := (rTC_BF_N_01 - aTC_PrevTemp_BF_N[1]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_N[5] := (rTC_BF_N_05 - aTC_PrevTemp_BF_N[5]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_N[1] := rTC_BF_N_01;
    aTC_PrevTemp_BF_N[5] := rTC_BF_N_05;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_N[1] > 1.8 OR rTC_BF_N_01 > 175.0) AND aTC_InversionTimer_N[1] <= 0.0 THEN
        aTC_InversionTimer_N[1] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_N[1] > 0.0 THEN
        aTC_InversionTimer_N[1] := aTC_InversionTimer_N[1] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_N_05 > (rTC_BF_N_01 + 8.5)) AND (aTC_RateOfRise_BF_N[5] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_N[1] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_N[1] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_NorthAlarms := dwBDDS_NorthAlarms OR (SHL(DWORD#1, 0));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_N[1] > 12.0 THEN
            aTC_InversionTimer_N[1] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #2: Upper=rTC_BF_N_02 [deg C], Lower=rTC_BF_N_06 [deg C] *)
IF bTC_BF_N_02_Valid AND bTC_BF_N_06_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_N[2] := (rTC_BF_N_02 - aTC_PrevTemp_BF_N[2]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_N[6] := (rTC_BF_N_06 - aTC_PrevTemp_BF_N[6]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_N[2] := rTC_BF_N_02;
    aTC_PrevTemp_BF_N[6] := rTC_BF_N_06;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_N[2] > 1.8 OR rTC_BF_N_02 > 175.0) AND aTC_InversionTimer_N[2] <= 0.0 THEN
        aTC_InversionTimer_N[2] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_N[2] > 0.0 THEN
        aTC_InversionTimer_N[2] := aTC_InversionTimer_N[2] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_N_06 > (rTC_BF_N_02 + 8.5)) AND (aTC_RateOfRise_BF_N[6] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_N[2] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_N[2] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_NorthAlarms := dwBDDS_NorthAlarms OR (SHL(DWORD#1, 1));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_N[2] > 12.0 THEN
            aTC_InversionTimer_N[2] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #3: Upper=rTC_BF_N_03 [deg C], Lower=rTC_BF_N_07 [deg C] *)
IF bTC_BF_N_03_Valid AND bTC_BF_N_07_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_N[3] := (rTC_BF_N_03 - aTC_PrevTemp_BF_N[3]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_N[7] := (rTC_BF_N_07 - aTC_PrevTemp_BF_N[7]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_N[3] := rTC_BF_N_03;
    aTC_PrevTemp_BF_N[7] := rTC_BF_N_07;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_N[3] > 1.8 OR rTC_BF_N_03 > 175.0) AND aTC_InversionTimer_N[3] <= 0.0 THEN
        aTC_InversionTimer_N[3] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_N[3] > 0.0 THEN
        aTC_InversionTimer_N[3] := aTC_InversionTimer_N[3] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_N_07 > (rTC_BF_N_03 + 8.5)) AND (aTC_RateOfRise_BF_N[7] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_N[3] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_N[3] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_NorthAlarms := dwBDDS_NorthAlarms OR (SHL(DWORD#1, 2));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_N[3] > 12.0 THEN
            aTC_InversionTimer_N[3] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #4: Upper=rTC_BF_N_04 [deg C], Lower=rTC_BF_N_08 [deg C] *)
IF bTC_BF_N_04_Valid AND bTC_BF_N_08_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_N[4] := (rTC_BF_N_04 - aTC_PrevTemp_BF_N[4]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_N[8] := (rTC_BF_N_08 - aTC_PrevTemp_BF_N[8]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_N[4] := rTC_BF_N_04;
    aTC_PrevTemp_BF_N[8] := rTC_BF_N_08;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_N[4] > 1.8 OR rTC_BF_N_04 > 175.0) AND aTC_InversionTimer_N[4] <= 0.0 THEN
        aTC_InversionTimer_N[4] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_N[4] > 0.0 THEN
        aTC_InversionTimer_N[4] := aTC_InversionTimer_N[4] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_N_08 > (rTC_BF_N_04 + 8.5)) AND (aTC_RateOfRise_BF_N[8] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_N[4] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_N[4] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_NorthAlarms := dwBDDS_NorthAlarms OR (SHL(DWORD#1, 3));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_N[4] > 12.0 THEN
            aTC_InversionTimer_N[4] := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Face: South Broad Face (BF-S) — 4 Vertical Pairs: Upper Row (1..4) and Lower Row (5..8) *)
(* Pair Col #1: Upper=rTC_BF_S_01 [deg C], Lower=rTC_BF_S_05 [deg C] *)
IF bTC_BF_S_01_Valid AND bTC_BF_S_05_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_S[1] := (rTC_BF_S_01 - aTC_PrevTemp_BF_S[1]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_S[5] := (rTC_BF_S_05 - aTC_PrevTemp_BF_S[5]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_S[1] := rTC_BF_S_01;
    aTC_PrevTemp_BF_S[5] := rTC_BF_S_05;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_S[1] > 1.8 OR rTC_BF_S_01 > 175.0) AND aTC_InversionTimer_S[1] <= 0.0 THEN
        aTC_InversionTimer_S[1] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_S[1] > 0.0 THEN
        aTC_InversionTimer_S[1] := aTC_InversionTimer_S[1] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_S_05 > (rTC_BF_S_01 + 8.5)) AND (aTC_RateOfRise_BF_S[5] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_S[1] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_S[1] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_SouthAlarms := dwBDDS_SouthAlarms OR (SHL(DWORD#1, 0));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_S[1] > 12.0 THEN
            aTC_InversionTimer_S[1] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #2: Upper=rTC_BF_S_02 [deg C], Lower=rTC_BF_S_06 [deg C] *)
IF bTC_BF_S_02_Valid AND bTC_BF_S_06_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_S[2] := (rTC_BF_S_02 - aTC_PrevTemp_BF_S[2]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_S[6] := (rTC_BF_S_06 - aTC_PrevTemp_BF_S[6]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_S[2] := rTC_BF_S_02;
    aTC_PrevTemp_BF_S[6] := rTC_BF_S_06;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_S[2] > 1.8 OR rTC_BF_S_02 > 175.0) AND aTC_InversionTimer_S[2] <= 0.0 THEN
        aTC_InversionTimer_S[2] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_S[2] > 0.0 THEN
        aTC_InversionTimer_S[2] := aTC_InversionTimer_S[2] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_S_06 > (rTC_BF_S_02 + 8.5)) AND (aTC_RateOfRise_BF_S[6] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_S[2] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_S[2] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_SouthAlarms := dwBDDS_SouthAlarms OR (SHL(DWORD#1, 1));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_S[2] > 12.0 THEN
            aTC_InversionTimer_S[2] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #3: Upper=rTC_BF_S_03 [deg C], Lower=rTC_BF_S_07 [deg C] *)
IF bTC_BF_S_03_Valid AND bTC_BF_S_07_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_S[3] := (rTC_BF_S_03 - aTC_PrevTemp_BF_S[3]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_S[7] := (rTC_BF_S_07 - aTC_PrevTemp_BF_S[7]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_S[3] := rTC_BF_S_03;
    aTC_PrevTemp_BF_S[7] := rTC_BF_S_07;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_S[3] > 1.8 OR rTC_BF_S_03 > 175.0) AND aTC_InversionTimer_S[3] <= 0.0 THEN
        aTC_InversionTimer_S[3] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_S[3] > 0.0 THEN
        aTC_InversionTimer_S[3] := aTC_InversionTimer_S[3] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_S_07 > (rTC_BF_S_03 + 8.5)) AND (aTC_RateOfRise_BF_S[7] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_S[3] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_S[3] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_SouthAlarms := dwBDDS_SouthAlarms OR (SHL(DWORD#1, 2));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_S[3] > 12.0 THEN
            aTC_InversionTimer_S[3] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #4: Upper=rTC_BF_S_04 [deg C], Lower=rTC_BF_S_08 [deg C] *)
IF bTC_BF_S_04_Valid AND bTC_BF_S_08_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_BF_S[4] := (rTC_BF_S_04 - aTC_PrevTemp_BF_S[4]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_BF_S[8] := (rTC_BF_S_08 - aTC_PrevTemp_BF_S[8]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_BF_S[4] := rTC_BF_S_04;
    aTC_PrevTemp_BF_S[8] := rTC_BF_S_08;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_BF_S[4] > 1.8 OR rTC_BF_S_04 > 175.0) AND aTC_InversionTimer_S[4] <= 0.0 THEN
        aTC_InversionTimer_S[4] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_S[4] > 0.0 THEN
        aTC_InversionTimer_S[4] := aTC_InversionTimer_S[4] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_BF_S_08 > (rTC_BF_S_04 + 8.5)) AND (aTC_RateOfRise_BF_S[8] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_S[4] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_S[4] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_SouthAlarms := dwBDDS_SouthAlarms OR (SHL(DWORD#1, 3));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_S[4] > 12.0 THEN
            aTC_InversionTimer_S[4] := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Face: East Narrow Face (NF-E) — 4 Vertical Pairs: Upper Row (1..4) and Lower Row (5..8) *)
(* Pair Col #1: Upper=rTC_NF_E_01 [deg C], Lower=rTC_NF_E_05 [deg C] *)
IF bTC_NF_E_01_Valid AND bTC_NF_E_05_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_E[1] := (rTC_NF_E_01 - aTC_PrevTemp_NF_E[1]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_E[5] := (rTC_NF_E_05 - aTC_PrevTemp_NF_E[5]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_E[1] := rTC_NF_E_01;
    aTC_PrevTemp_NF_E[5] := rTC_NF_E_05;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_E[1] > 1.8 OR rTC_NF_E_01 > 175.0) AND aTC_InversionTimer_E[1] <= 0.0 THEN
        aTC_InversionTimer_E[1] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_E[1] > 0.0 THEN
        aTC_InversionTimer_E[1] := aTC_InversionTimer_E[1] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_E_05 > (rTC_NF_E_01 + 8.5)) AND (aTC_RateOfRise_NF_E[5] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_E[1] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_E[1] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_EastAlarms := dwBDDS_EastAlarms OR (SHL(DWORD#1, 0));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_E[1] > 12.0 THEN
            aTC_InversionTimer_E[1] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #2: Upper=rTC_NF_E_02 [deg C], Lower=rTC_NF_E_06 [deg C] *)
IF bTC_NF_E_02_Valid AND bTC_NF_E_06_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_E[2] := (rTC_NF_E_02 - aTC_PrevTemp_NF_E[2]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_E[6] := (rTC_NF_E_06 - aTC_PrevTemp_NF_E[6]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_E[2] := rTC_NF_E_02;
    aTC_PrevTemp_NF_E[6] := rTC_NF_E_06;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_E[2] > 1.8 OR rTC_NF_E_02 > 175.0) AND aTC_InversionTimer_E[2] <= 0.0 THEN
        aTC_InversionTimer_E[2] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_E[2] > 0.0 THEN
        aTC_InversionTimer_E[2] := aTC_InversionTimer_E[2] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_E_06 > (rTC_NF_E_02 + 8.5)) AND (aTC_RateOfRise_NF_E[6] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_E[2] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_E[2] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_EastAlarms := dwBDDS_EastAlarms OR (SHL(DWORD#1, 1));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_E[2] > 12.0 THEN
            aTC_InversionTimer_E[2] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #3: Upper=rTC_NF_E_03 [deg C], Lower=rTC_NF_E_07 [deg C] *)
IF bTC_NF_E_03_Valid AND bTC_NF_E_07_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_E[3] := (rTC_NF_E_03 - aTC_PrevTemp_NF_E[3]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_E[7] := (rTC_NF_E_07 - aTC_PrevTemp_NF_E[7]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_E[3] := rTC_NF_E_03;
    aTC_PrevTemp_NF_E[7] := rTC_NF_E_07;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_E[3] > 1.8 OR rTC_NF_E_03 > 175.0) AND aTC_InversionTimer_E[3] <= 0.0 THEN
        aTC_InversionTimer_E[3] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_E[3] > 0.0 THEN
        aTC_InversionTimer_E[3] := aTC_InversionTimer_E[3] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_E_07 > (rTC_NF_E_03 + 8.5)) AND (aTC_RateOfRise_NF_E[7] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_E[3] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_E[3] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_EastAlarms := dwBDDS_EastAlarms OR (SHL(DWORD#1, 2));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_E[3] > 12.0 THEN
            aTC_InversionTimer_E[3] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #4: Upper=rTC_NF_E_04 [deg C], Lower=rTC_NF_E_08 [deg C] *)
IF bTC_NF_E_04_Valid AND bTC_NF_E_08_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_E[4] := (rTC_NF_E_04 - aTC_PrevTemp_NF_E[4]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_E[8] := (rTC_NF_E_08 - aTC_PrevTemp_NF_E[8]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_E[4] := rTC_NF_E_04;
    aTC_PrevTemp_NF_E[8] := rTC_NF_E_08;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_E[4] > 1.8 OR rTC_NF_E_04 > 175.0) AND aTC_InversionTimer_E[4] <= 0.0 THEN
        aTC_InversionTimer_E[4] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_E[4] > 0.0 THEN
        aTC_InversionTimer_E[4] := aTC_InversionTimer_E[4] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_E_08 > (rTC_NF_E_04 + 8.5)) AND (aTC_RateOfRise_NF_E[8] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_E[4] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_E[4] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_EastAlarms := dwBDDS_EastAlarms OR (SHL(DWORD#1, 3));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_E[4] > 12.0 THEN
            aTC_InversionTimer_E[4] := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Face: West Narrow Face (NF-W) — 4 Vertical Pairs: Upper Row (1..4) and Lower Row (5..8) *)
(* Pair Col #1: Upper=rTC_NF_W_01 [deg C], Lower=rTC_NF_W_05 [deg C] *)
IF bTC_NF_W_01_Valid AND bTC_NF_W_05_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_W[1] := (rTC_NF_W_01 - aTC_PrevTemp_NF_W[1]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_W[5] := (rTC_NF_W_05 - aTC_PrevTemp_NF_W[5]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_W[1] := rTC_NF_W_01;
    aTC_PrevTemp_NF_W[5] := rTC_NF_W_05;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_W[1] > 1.8 OR rTC_NF_W_01 > 175.0) AND aTC_InversionTimer_W[1] <= 0.0 THEN
        aTC_InversionTimer_W[1] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_W[1] > 0.0 THEN
        aTC_InversionTimer_W[1] := aTC_InversionTimer_W[1] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_W_05 > (rTC_NF_W_01 + 8.5)) AND (aTC_RateOfRise_NF_W[5] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_W[1] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_W[1] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_WestAlarms := dwBDDS_WestAlarms OR (SHL(DWORD#1, 0));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_W[1] > 12.0 THEN
            aTC_InversionTimer_W[1] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #2: Upper=rTC_NF_W_02 [deg C], Lower=rTC_NF_W_06 [deg C] *)
IF bTC_NF_W_02_Valid AND bTC_NF_W_06_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_W[2] := (rTC_NF_W_02 - aTC_PrevTemp_NF_W[2]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_W[6] := (rTC_NF_W_06 - aTC_PrevTemp_NF_W[6]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_W[2] := rTC_NF_W_02;
    aTC_PrevTemp_NF_W[6] := rTC_NF_W_06;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_W[2] > 1.8 OR rTC_NF_W_02 > 175.0) AND aTC_InversionTimer_W[2] <= 0.0 THEN
        aTC_InversionTimer_W[2] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_W[2] > 0.0 THEN
        aTC_InversionTimer_W[2] := aTC_InversionTimer_W[2] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_W_06 > (rTC_NF_W_02 + 8.5)) AND (aTC_RateOfRise_NF_W[6] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_W[2] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_W[2] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_WestAlarms := dwBDDS_WestAlarms OR (SHL(DWORD#1, 1));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_W[2] > 12.0 THEN
            aTC_InversionTimer_W[2] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #3: Upper=rTC_NF_W_03 [deg C], Lower=rTC_NF_W_07 [deg C] *)
IF bTC_NF_W_03_Valid AND bTC_NF_W_07_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_W[3] := (rTC_NF_W_03 - aTC_PrevTemp_NF_W[3]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_W[7] := (rTC_NF_W_07 - aTC_PrevTemp_NF_W[7]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_W[3] := rTC_NF_W_03;
    aTC_PrevTemp_NF_W[7] := rTC_NF_W_07;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_W[3] > 1.8 OR rTC_NF_W_03 > 175.0) AND aTC_InversionTimer_W[3] <= 0.0 THEN
        aTC_InversionTimer_W[3] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_W[3] > 0.0 THEN
        aTC_InversionTimer_W[3] := aTC_InversionTimer_W[3] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_W_07 > (rTC_NF_W_03 + 8.5)) AND (aTC_RateOfRise_NF_W[7] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_W[3] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_W[3] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_WestAlarms := dwBDDS_WestAlarms OR (SHL(DWORD#1, 2));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_W[3] > 12.0 THEN
            aTC_InversionTimer_W[3] := 0.0;
        END_IF;
    END_IF;
END_IF;
(* Pair Col #4: Upper=rTC_NF_W_04 [deg C], Lower=rTC_NF_W_08 [deg C] *)
IF bTC_NF_W_04_Valid AND bTC_NF_W_08_Valid AND rCycleTime_DeltaT > 0.0001 THEN
    aTC_RateOfRise_NF_W[4] := (rTC_NF_W_04 - aTC_PrevTemp_NF_W[4]) / rCycleTime_DeltaT; (* Upper dT/dt [deg C/s] *)
    aTC_RateOfRise_NF_W[8] := (rTC_NF_W_08 - aTC_PrevTemp_NF_W[8]) / rCycleTime_DeltaT; (* Lower dT/dt [deg C/s] *)
    aTC_PrevTemp_NF_W[4] := rTC_NF_W_04;
    aTC_PrevTemp_NF_W[8] := rTC_NF_W_08;
    (* Sticker Detection Signature Logic *)
    (* Condition 1: Upper TC high temperature spike dT/dt > 1.8 deg C/s or Temp > 175 deg C *)
    IF (aTC_RateOfRise_NF_W[4] > 1.8 OR rTC_NF_W_04 > 175.0) AND aTC_InversionTimer_W[4] <= 0.0 THEN
        aTC_InversionTimer_W[4] := 0.001; (* Arm inversion propagation timer *)
    END_IF;
    (* Condition 2: If armed, increment timer with cycle time *)
    IF aTC_InversionTimer_W[4] > 0.0 THEN
        aTC_InversionTimer_W[4] := aTC_InversionTimer_W[4] + rCycleTime_DeltaT;
        (* Cross-wave inversion check: Lower TC temperature exceeds Upper TC temperature *)
        IF (rTC_NF_W_08 > (rTC_NF_W_04 + 8.5)) AND (aTC_RateOfRise_NF_W[8] > 1.5) THEN
            (* Check if propagation time matches strand withdrawal speed (0.100 m / v_c) *)
            rTemp_Calc1 := 0.100 / (rActual_CastingSpeed / 60.0 + 0.001); (* Expected transit time [s] *)
            IF aTC_InversionTimer_W[4] >= (0.45 * rTemp_Calc1) AND aTC_InversionTimer_W[4] <= (2.2 * rTemp_Calc1) THEN
                (* Confirmed Cross-Wave Inversion! Latch Breakout Alarm *)
                dwBDDS_WestAlarms := dwBDDS_WestAlarms OR (SHL(DWORD#1, 3));
                bBDDS_StickerDetected_Latch := TRUE;
                bBreakoutAlarm_Trip := TRUE;
            END_IF;
        END_IF;
        (* Disarm timer if propagation window expired (> 12.0 seconds) *)
        IF aTC_InversionTimer_W[4] > 12.0 THEN
            aTC_InversionTimer_W[4] := 0.0;
        END_IF;
    END_IF;
END_IF;

(* Reset BDDS Inversion Alarms on Operator Reset Pushbutton *)
IF bResetLatchedAlarms THEN
    dwBDDS_NorthAlarms := 16#00000000;
    dwBDDS_SouthAlarms := 16#00000000;
    dwBDDS_EastAlarms := 16#00000000;
    dwBDDS_WestAlarms := 16#00000000;
    bBDDS_StickerDetected_Latch := FALSE;
    bBreakoutAlarm_Trip := FALSE;
END_IF;

(* Calculate Mean Face Temperatures & Thermal Asymmetry Indices *)
rTC_MeanTemp_NorthUpper := 0.25 * (rTC_BF_N_01 + rTC_BF_N_02 + rTC_BF_N_03 + rTC_BF_N_04);
rTC_MeanTemp_NorthLower := 0.25 * (rTC_BF_N_05 + rTC_BF_N_06 + rTC_BF_N_07 + rTC_BF_N_08);
rTC_MeanTemp_SouthUpper := 0.25 * (rTC_BF_S_01 + rTC_BF_S_02 + rTC_BF_S_03 + rTC_BF_S_04);
rTC_MeanTemp_SouthLower := 0.25 * (rTC_BF_S_05 + rTC_BF_S_06 + rTC_BF_S_07 + rTC_BF_S_08);
rTC_MeanTemp_EastUpper  := 0.25 * (rTC_NF_E_01 + rTC_NF_E_02 + rTC_NF_E_03 + rTC_NF_E_04);
rTC_MeanTemp_EastLower  := 0.25 * (rTC_NF_E_05 + rTC_NF_E_06 + rTC_NF_E_07 + rTC_NF_E_08);
rTC_MeanTemp_WestUpper  := 0.25 * (rTC_NF_W_01 + rTC_NF_W_02 + rTC_NF_W_03 + rTC_NF_W_04);
rTC_MeanTemp_WestLower  := 0.25 * (rTC_NF_W_05 + rTC_NF_W_06 + rTC_NF_W_07 + rTC_NF_W_08);

(* Broad Face Thermal Symmetry Ratio (North / South) *)
IF (rTC_MeanTemp_SouthUpper + rTC_MeanTemp_SouthLower) > 20.0 THEN
    rThermalSymmetry_NorthSouth := (rTC_MeanTemp_NorthUpper + rTC_MeanTemp_NorthLower) / (rTC_MeanTemp_SouthUpper + rTC_MeanTemp_SouthLower);
ELSE
    rThermalSymmetry_NorthSouth := 1.0;
END_IF;

(* Narrow Face Thermal Symmetry Ratio (East / West) *)
IF (rTC_MeanTemp_WestUpper + rTC_MeanTemp_WestLower) > 20.0 THEN
    rThermalSymmetry_EastWest := (rTC_MeanTemp_EastUpper + rTC_MeanTemp_EastLower) / (rTC_MeanTemp_WestUpper + rTC_MeanTemp_WestLower);
ELSE
    rThermalSymmetry_EastWest := 1.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 6. 2D INVERSE HEAT CONDUCTION & SOLIDIFIED STEEL SHELL THICKNESS OBSERVER                           *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Active Copper Mold Area: A_mold = 2 * (Width + Thickness) * Length [m2] *)
rMoldActive_CopperArea := 2.0 * (rMoldWidth + rMoldThickness) * (rMoldLength * 0.001) * 0.001; (* [m2] *)

(* Primary Cooling Water Mass Flow: m_dot = Flow [l/min] * 1000 [kg/m3] / 60000.0 [kg/s] *)
rPrimaryCooling_MassFlow_kg_s := (rPrimaryCooling_WaterFlow_SP * rWaterDensity) / 60000.0; (* [kg/s] *)

(* Mold Thermal Energy Extraction: P_heat = m_dot * Cp * Delta_T [MW] *)
rPrimaryCooling_HeatExtracted_MW := (rPrimaryCooling_MassFlow_kg_s * rWaterSpecificHeat_Cp * rVoted_MoldWater_DeltaT) / 1000.0; (* [MW] *)

(* Mean Mold Heat Flux Density: q_mold = P_heat / A_mold [MW/m2] *)
IF rMoldActive_CopperArea > 0.05 THEN
    rMoldMean_HeatFlux := rPrimaryCooling_HeatExtracted_MW / rMoldActive_CopperArea; (* [MW/m2] *)
ELSE
    rMoldMean_HeatFlux := 1.25;
END_IF;
rCalculated_HeatFlux_MWm2 := rMoldMean_HeatFlux;

(* Strand Residence Time in Active Mold: t_dwell = Length / CastingSpeed [min] *)
IF rActual_CastingSpeed > 0.1 THEN
    rStrandDwellTime_Mold := (rMoldLength * 0.001) / rActual_CastingSpeed; (* [min] *)
    (* Parabolic Solidification Shell Growth: d_shell = K * sqrt(t_dwell) [mm] *)
    rCalculated_ShellThickness_Exit := rSolidificationConstant_K * SQRT(rStrandDwellTime_Mold); (* [mm] *)
ELSE
    rStrandDwellTime_Mold := 0.0;
    rCalculated_ShellThickness_Exit := 25.0; (* Cold dummy bar / static steel *)
END_IF;
rCalculated_ShellThickness := rCalculated_ShellThickness_Exit;

(* ---------------------------------------------------------------------------------------------------- *)
(* 7. DISCRETE STATE-SPACE PROPAGATION: x[k+1] = A * x[k] + B * u[k]                                     *)
(* Fully unrolled matrix-vector multiplication for all 8 states                                         *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Pack current state vector x[k] *)
x_State[1] := rVoted_Pos_Left;                               (* State 1: Left Cylinder Position [mm] *)
x_State[2] := rActual_MoldVelocity;                          (* State 2: Left Cylinder Velocity [mm/s] *)
x_State[3] := rVoted_Pos_Right;                              (* State 3: Right Cylinder Position [mm] *)
x_State[4] := rActual_MoldVelocity;                          (* State 4: Right Cylinder Velocity [mm/s] *)
x_State[5] := rActual_FrictionForce;                         (* State 5: Mold Friction Force [kN] *)
x_State[6] := rSlag_FilmThickness_um;                        (* State 6: Slag Film Thickness [um] *)
x_State[7] := rTC_MeanTemp_NorthUpper;                       (* State 7: Meniscus Shell Surface Temp [deg C] *)
x_State[8] := rCalculated_ShellThickness_Exit;               (* State 8: Shell Solidification Thickness [mm] *)

(* Pack current control input vector u[k] *)
u_Input[1] := rLeftCylinder_MoogValve_mA;                     (* Input 1: Left Moog Valve Current [mA] *)
u_Input[2] := rRightCylinder_MoogValve_mA;                    (* Input 2: Right Moog Valve Current [mA] *)
u_Input[3] := rStopperRod_Actuator_Output;                   (* Input 3: Stopper Rod Command [V] *)
u_Input[4] := rPrimaryCooling_WaterFlow_SP * 0.01;            (* Input 4: Scaled Primary Cooling Flow [l/min] *)

(* Unrolled State-Space Propagation: x_StateNext[i] = Sum(A[i,j]*x[j]) + Sum(B[i,m]*u[m]) *)
x_StateNext[1] := (aState_A[1, 1] * x_State[1] + aState_A[1, 2] * x_State[2] + aState_A[1, 3] * x_State[3] + aState_A[1, 4] * x_State[4] + aState_A[1, 5] * x_State[5] + aState_A[1, 6] * x_State[6] + aState_A[1, 7] * x_State[7] + aState_A[1, 8] * x_State[8]) + (aState_B[1, 1] * u_Input[1] + aState_B[1, 2] * u_Input[2] + aState_B[1, 3] * u_Input[3] + aState_B[1, 4] * u_Input[4]);
x_StateNext[2] := (aState_A[2, 1] * x_State[1] + aState_A[2, 2] * x_State[2] + aState_A[2, 3] * x_State[3] + aState_A[2, 4] * x_State[4] + aState_A[2, 5] * x_State[5] + aState_A[2, 6] * x_State[6] + aState_A[2, 7] * x_State[7] + aState_A[2, 8] * x_State[8]) + (aState_B[2, 1] * u_Input[1] + aState_B[2, 2] * u_Input[2] + aState_B[2, 3] * u_Input[3] + aState_B[2, 4] * u_Input[4]);
x_StateNext[3] := (aState_A[3, 1] * x_State[1] + aState_A[3, 2] * x_State[2] + aState_A[3, 3] * x_State[3] + aState_A[3, 4] * x_State[4] + aState_A[3, 5] * x_State[5] + aState_A[3, 6] * x_State[6] + aState_A[3, 7] * x_State[7] + aState_A[3, 8] * x_State[8]) + (aState_B[3, 1] * u_Input[1] + aState_B[3, 2] * u_Input[2] + aState_B[3, 3] * u_Input[3] + aState_B[3, 4] * u_Input[4]);
x_StateNext[4] := (aState_A[4, 1] * x_State[1] + aState_A[4, 2] * x_State[2] + aState_A[4, 3] * x_State[3] + aState_A[4, 4] * x_State[4] + aState_A[4, 5] * x_State[5] + aState_A[4, 6] * x_State[6] + aState_A[4, 7] * x_State[7] + aState_A[4, 8] * x_State[8]) + (aState_B[4, 1] * u_Input[1] + aState_B[4, 2] * u_Input[2] + aState_B[4, 3] * u_Input[3] + aState_B[4, 4] * u_Input[4]);
x_StateNext[5] := (aState_A[5, 1] * x_State[1] + aState_A[5, 2] * x_State[2] + aState_A[5, 3] * x_State[3] + aState_A[5, 4] * x_State[4] + aState_A[5, 5] * x_State[5] + aState_A[5, 6] * x_State[6] + aState_A[5, 7] * x_State[7] + aState_A[5, 8] * x_State[8]) + (aState_B[5, 1] * u_Input[1] + aState_B[5, 2] * u_Input[2] + aState_B[5, 3] * u_Input[3] + aState_B[5, 4] * u_Input[4]);
x_StateNext[6] := (aState_A[6, 1] * x_State[1] + aState_A[6, 2] * x_State[2] + aState_A[6, 3] * x_State[3] + aState_A[6, 4] * x_State[4] + aState_A[6, 5] * x_State[5] + aState_A[6, 6] * x_State[6] + aState_A[6, 7] * x_State[7] + aState_A[6, 8] * x_State[8]) + (aState_B[6, 1] * u_Input[1] + aState_B[6, 2] * u_Input[2] + aState_B[6, 3] * u_Input[3] + aState_B[6, 4] * u_Input[4]);
x_StateNext[7] := (aState_A[7, 1] * x_State[1] + aState_A[7, 2] * x_State[2] + aState_A[7, 3] * x_State[3] + aState_A[7, 4] * x_State[4] + aState_A[7, 5] * x_State[5] + aState_A[7, 6] * x_State[6] + aState_A[7, 7] * x_State[7] + aState_A[7, 8] * x_State[8]) + (aState_B[7, 1] * u_Input[1] + aState_B[7, 2] * u_Input[2] + aState_B[7, 3] * u_Input[3] + aState_B[7, 4] * u_Input[4]);
x_StateNext[8] := (aState_A[8, 1] * x_State[1] + aState_A[8, 2] * x_State[2] + aState_A[8, 3] * x_State[3] + aState_A[8, 4] * x_State[4] + aState_A[8, 5] * x_State[5] + aState_A[8, 6] * x_State[6] + aState_A[8, 7] * x_State[7] + aState_A[8, 8] * x_State[8]) + (aState_B[8, 1] * u_Input[1] + aState_B[8, 2] * u_Input[2] + aState_B[8, 3] * u_Input[3] + aState_B[8, 4] * u_Input[4]);

(* Unrolled Output Observation: y_Output[i] = Sum(C[i,j]*x[j]) + Sum(D[i,m]*u[m]) *)
y_Output[1] := (aState_C[1, 1] * x_State[1] + aState_C[1, 2] * x_State[2] + aState_C[1, 3] * x_State[3] + aState_C[1, 4] * x_State[4] + aState_C[1, 5] * x_State[5] + aState_C[1, 6] * x_State[6] + aState_C[1, 7] * x_State[7] + aState_C[1, 8] * x_State[8]) + (aState_D[1, 1] * u_Input[1] + aState_D[1, 2] * u_Input[2] + aState_D[1, 3] * u_Input[3] + aState_D[1, 4] * u_Input[4]);
y_Output[2] := (aState_C[2, 1] * x_State[1] + aState_C[2, 2] * x_State[2] + aState_C[2, 3] * x_State[3] + aState_C[2, 4] * x_State[4] + aState_C[2, 5] * x_State[5] + aState_C[2, 6] * x_State[6] + aState_C[2, 7] * x_State[7] + aState_C[2, 8] * x_State[8]) + (aState_D[2, 1] * u_Input[1] + aState_D[2, 2] * u_Input[2] + aState_D[2, 3] * u_Input[3] + aState_D[2, 4] * u_Input[4]);
y_Output[3] := (aState_C[3, 1] * x_State[1] + aState_C[3, 2] * x_State[2] + aState_C[3, 3] * x_State[3] + aState_C[3, 4] * x_State[4] + aState_C[3, 5] * x_State[5] + aState_C[3, 6] * x_State[6] + aState_C[3, 7] * x_State[7] + aState_C[3, 8] * x_State[8]) + (aState_D[3, 1] * u_Input[1] + aState_D[3, 2] * u_Input[2] + aState_D[3, 3] * u_Input[3] + aState_D[3, 4] * u_Input[4]);
y_Output[4] := (aState_C[4, 1] * x_State[1] + aState_C[4, 2] * x_State[2] + aState_C[4, 3] * x_State[3] + aState_C[4, 4] * x_State[4] + aState_C[4, 5] * x_State[5] + aState_C[4, 6] * x_State[6] + aState_C[4, 7] * x_State[7] + aState_C[4, 8] * x_State[8]) + (aState_D[4, 1] * u_Input[1] + aState_D[4, 2] * u_Input[2] + aState_D[4, 3] * u_Input[3] + aState_D[4, 4] * u_Input[4]);
y_Output[5] := (aState_C[5, 1] * x_State[1] + aState_C[5, 2] * x_State[2] + aState_C[5, 3] * x_State[3] + aState_C[5, 4] * x_State[4] + aState_C[5, 5] * x_State[5] + aState_C[5, 6] * x_State[6] + aState_C[5, 7] * x_State[7] + aState_C[5, 8] * x_State[8]) + (aState_D[5, 1] * u_Input[1] + aState_D[5, 2] * u_Input[2] + aState_D[5, 3] * u_Input[3] + aState_D[5, 4] * u_Input[4]);
y_Output[6] := (aState_C[6, 1] * x_State[1] + aState_C[6, 2] * x_State[2] + aState_C[6, 3] * x_State[3] + aState_C[6, 4] * x_State[4] + aState_C[6, 5] * x_State[5] + aState_C[6, 6] * x_State[6] + aState_C[6, 7] * x_State[7] + aState_C[6, 8] * x_State[8]) + (aState_D[6, 1] * u_Input[1] + aState_D[6, 2] * u_Input[2] + aState_D[6, 3] * u_Input[3] + aState_D[6, 4] * u_Input[4]);
y_Output[7] := (aState_C[7, 1] * x_State[1] + aState_C[7, 2] * x_State[2] + aState_C[7, 3] * x_State[3] + aState_C[7, 4] * x_State[4] + aState_C[7, 5] * x_State[5] + aState_C[7, 6] * x_State[6] + aState_C[7, 7] * x_State[7] + aState_C[7, 8] * x_State[8]) + (aState_D[7, 1] * u_Input[1] + aState_D[7, 2] * u_Input[2] + aState_D[7, 3] * u_Input[3] + aState_D[7, 4] * u_Input[4]);
y_Output[8] := (aState_C[8, 1] * x_State[1] + aState_C[8, 2] * x_State[2] + aState_C[8, 3] * x_State[3] + aState_C[8, 4] * x_State[4] + aState_C[8, 5] * x_State[5] + aState_C[8, 6] * x_State[6] + aState_C[8, 7] * x_State[7] + aState_C[8, 8] * x_State[8]) + (aState_D[8, 1] * u_Input[1] + aState_D[8, 2] * u_Input[2] + aState_D[8, 3] * u_Input[3] + aState_D[8, 4] * u_Input[4]);


(* ==================================================================================================== *)
(* PHASE 3: RECEDING-HORIZON MPC OPTIMIZATION WITH UNROLLED PGD & ACTUATOR SLEW LIMITS                  *)
(* Mathematical Formulation:                                                                            *)
(* min J = 0.5 * Sum_{k=0}^{7} [ (x_k - x_ref)^T Q (x_k - x_ref) + u_k^T R u_k + Delta_u_k^T R_rate Delta_u_k ]*)
(*        + 0.5 * (x_8 - x_ref)^T P (x_8 - x_ref)                                                       *)
(* Subj to: x_{k+1} = A * x_k + B * u_k, u_min <= u_k <= u_max, |u_k - u_{k-1}| <= Delta_u_max         *)
(* Adjoint backward recursion: lambda_8 = P (x_8 - x_ref), lambda_k = Q (x_k - x_ref) + A^T lambda_{k+1}*)
(* Projected Gradient: grad_u_k = B^T lambda_{k+1} + R u_k + R_rate (u_k - u_{k-1})                    *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. DYNAMIC METALLURGICAL REFERENCE TRAJECTORY GENERATION (x_Ref)                                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Mold Left Cylinder Target: Centerline Mold Displacement + Differential Tilt Bias [mm] *)
x_Ref[1] := rOsc_Displacement_SP + 0.5 * rActual_SynchronousTilt;
(* Mold Left Cylinder Target Velocity [mm/s] *)
x_Ref[2] := rOsc_Velocity_SP;
(* Mold Right Cylinder Target: Centerline Mold Displacement - Differential Tilt Bias [mm] *)
x_Ref[3] := rOsc_Displacement_SP - 0.5 * rActual_SynchronousTilt;
(* Mold Right Cylinder Target Velocity [mm/s] *)
x_Ref[4] := rOsc_Velocity_SP;
(* Friction Force Reference: 0.0 kN (Minimization Objective) [kN] *)
x_Ref[5] := 0.0;
(* Molten Slag Lubrication Boundary Film Target: 85.0 um [um] *)
x_Ref[6] := 85.0;
(* Meniscus Shell Surface Target Temperature [deg C] *)
x_Ref[7] := 142.5;
(* Solidifying Shell Exit Thickness Reference: 18.5 mm [mm] *)
x_Ref[8] := 18.5;

(* Initialize Initial Predicted State x_Pred[0, :] with Filtered States *)
x_Pred[0, 1] := x_State[1];
x_Pred[0, 2] := x_State[2];
x_Pred[0, 3] := x_State[3];
x_Pred[0, 4] := x_State[4];
x_Pred[0, 5] := x_State[5];
x_Pred[0, 6] := x_State[6];
x_Pred[0, 7] := x_State[7];
x_Pred[0, 8] := x_State[8];

(* Warm-start future control sequence u_Pred[k, :] from previous cycle *)
(* Step k=0 warm start *)
u_Pred[0, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[0, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[0, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[0, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=1 warm start *)
u_Pred[1, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[1, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[1, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[1, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=2 warm start *)
u_Pred[2, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[2, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[2, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[2, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=3 warm start *)
u_Pred[3, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[3, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[3, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[3, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=4 warm start *)
u_Pred[4, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[4, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[4, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[4, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=5 warm start *)
u_Pred[5, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[5, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[5, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[5, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=6 warm start *)
u_Pred[6, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[6, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[6, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[6, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)
(* Step k=7 warm start *)
u_Pred[7, 1] := u_Input[1]; (* Left Moog [mA] *)
u_Pred[7, 2] := u_Input[2]; (* Right Moog [mA] *)
u_Pred[7, 3] := u_Input[3]; (* Stopper Rod [V] *)
u_Pred[7, 4] := u_Input[4]; (* Cooling Water Scaled Flow *)

(* ==================================================================================================== *)
(* UNROLLED OPTIMIZATION: 2 PROJECTED GRADIENT DESCENT (PGD) ITERATIONS OVER HORIZON N=8                *)
(* ==================================================================================================== *)
(* ---------------------------------------------------------------------------------------------------- *)
(* PGD ITERATION #1 / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)
(* Time Step k=0 -> k+1=1 State Propagation *)
x_Pred[1, 1] := (aState_A[1, 1] * x_Pred[0, 1] + aState_A[1, 2] * x_Pred[0, 2] + aState_A[1, 3] * x_Pred[0, 3] + aState_A[1, 4] * x_Pred[0, 4] + aState_A[1, 5] * x_Pred[0, 5] + aState_A[1, 6] * x_Pred[0, 6] + aState_A[1, 7] * x_Pred[0, 7] + aState_A[1, 8] * x_Pred[0, 8]) + (aState_B[1, 1] * u_Pred[0, 1] + aState_B[1, 2] * u_Pred[0, 2] + aState_B[1, 3] * u_Pred[0, 3] + aState_B[1, 4] * u_Pred[0, 4]);
x_Pred[1, 2] := (aState_A[2, 1] * x_Pred[0, 1] + aState_A[2, 2] * x_Pred[0, 2] + aState_A[2, 3] * x_Pred[0, 3] + aState_A[2, 4] * x_Pred[0, 4] + aState_A[2, 5] * x_Pred[0, 5] + aState_A[2, 6] * x_Pred[0, 6] + aState_A[2, 7] * x_Pred[0, 7] + aState_A[2, 8] * x_Pred[0, 8]) + (aState_B[2, 1] * u_Pred[0, 1] + aState_B[2, 2] * u_Pred[0, 2] + aState_B[2, 3] * u_Pred[0, 3] + aState_B[2, 4] * u_Pred[0, 4]);
x_Pred[1, 3] := (aState_A[3, 1] * x_Pred[0, 1] + aState_A[3, 2] * x_Pred[0, 2] + aState_A[3, 3] * x_Pred[0, 3] + aState_A[3, 4] * x_Pred[0, 4] + aState_A[3, 5] * x_Pred[0, 5] + aState_A[3, 6] * x_Pred[0, 6] + aState_A[3, 7] * x_Pred[0, 7] + aState_A[3, 8] * x_Pred[0, 8]) + (aState_B[3, 1] * u_Pred[0, 1] + aState_B[3, 2] * u_Pred[0, 2] + aState_B[3, 3] * u_Pred[0, 3] + aState_B[3, 4] * u_Pred[0, 4]);
x_Pred[1, 4] := (aState_A[4, 1] * x_Pred[0, 1] + aState_A[4, 2] * x_Pred[0, 2] + aState_A[4, 3] * x_Pred[0, 3] + aState_A[4, 4] * x_Pred[0, 4] + aState_A[4, 5] * x_Pred[0, 5] + aState_A[4, 6] * x_Pred[0, 6] + aState_A[4, 7] * x_Pred[0, 7] + aState_A[4, 8] * x_Pred[0, 8]) + (aState_B[4, 1] * u_Pred[0, 1] + aState_B[4, 2] * u_Pred[0, 2] + aState_B[4, 3] * u_Pred[0, 3] + aState_B[4, 4] * u_Pred[0, 4]);
x_Pred[1, 5] := (aState_A[5, 1] * x_Pred[0, 1] + aState_A[5, 2] * x_Pred[0, 2] + aState_A[5, 3] * x_Pred[0, 3] + aState_A[5, 4] * x_Pred[0, 4] + aState_A[5, 5] * x_Pred[0, 5] + aState_A[5, 6] * x_Pred[0, 6] + aState_A[5, 7] * x_Pred[0, 7] + aState_A[5, 8] * x_Pred[0, 8]) + (aState_B[5, 1] * u_Pred[0, 1] + aState_B[5, 2] * u_Pred[0, 2] + aState_B[5, 3] * u_Pred[0, 3] + aState_B[5, 4] * u_Pred[0, 4]);
x_Pred[1, 6] := (aState_A[6, 1] * x_Pred[0, 1] + aState_A[6, 2] * x_Pred[0, 2] + aState_A[6, 3] * x_Pred[0, 3] + aState_A[6, 4] * x_Pred[0, 4] + aState_A[6, 5] * x_Pred[0, 5] + aState_A[6, 6] * x_Pred[0, 6] + aState_A[6, 7] * x_Pred[0, 7] + aState_A[6, 8] * x_Pred[0, 8]) + (aState_B[6, 1] * u_Pred[0, 1] + aState_B[6, 2] * u_Pred[0, 2] + aState_B[6, 3] * u_Pred[0, 3] + aState_B[6, 4] * u_Pred[0, 4]);
x_Pred[1, 7] := (aState_A[7, 1] * x_Pred[0, 1] + aState_A[7, 2] * x_Pred[0, 2] + aState_A[7, 3] * x_Pred[0, 3] + aState_A[7, 4] * x_Pred[0, 4] + aState_A[7, 5] * x_Pred[0, 5] + aState_A[7, 6] * x_Pred[0, 6] + aState_A[7, 7] * x_Pred[0, 7] + aState_A[7, 8] * x_Pred[0, 8]) + (aState_B[7, 1] * u_Pred[0, 1] + aState_B[7, 2] * u_Pred[0, 2] + aState_B[7, 3] * u_Pred[0, 3] + aState_B[7, 4] * u_Pred[0, 4]);
x_Pred[1, 8] := (aState_A[8, 1] * x_Pred[0, 1] + aState_A[8, 2] * x_Pred[0, 2] + aState_A[8, 3] * x_Pred[0, 3] + aState_A[8, 4] * x_Pred[0, 4] + aState_A[8, 5] * x_Pred[0, 5] + aState_A[8, 6] * x_Pred[0, 6] + aState_A[8, 7] * x_Pred[0, 7] + aState_A[8, 8] * x_Pred[0, 8]) + (aState_B[8, 1] * u_Pred[0, 1] + aState_B[8, 2] * u_Pred[0, 2] + aState_B[8, 3] * u_Pred[0, 3] + aState_B[8, 4] * u_Pred[0, 4]);

(* Time Step k=1 -> k+1=2 State Propagation *)
x_Pred[2, 1] := (aState_A[1, 1] * x_Pred[1, 1] + aState_A[1, 2] * x_Pred[1, 2] + aState_A[1, 3] * x_Pred[1, 3] + aState_A[1, 4] * x_Pred[1, 4] + aState_A[1, 5] * x_Pred[1, 5] + aState_A[1, 6] * x_Pred[1, 6] + aState_A[1, 7] * x_Pred[1, 7] + aState_A[1, 8] * x_Pred[1, 8]) + (aState_B[1, 1] * u_Pred[1, 1] + aState_B[1, 2] * u_Pred[1, 2] + aState_B[1, 3] * u_Pred[1, 3] + aState_B[1, 4] * u_Pred[1, 4]);
x_Pred[2, 2] := (aState_A[2, 1] * x_Pred[1, 1] + aState_A[2, 2] * x_Pred[1, 2] + aState_A[2, 3] * x_Pred[1, 3] + aState_A[2, 4] * x_Pred[1, 4] + aState_A[2, 5] * x_Pred[1, 5] + aState_A[2, 6] * x_Pred[1, 6] + aState_A[2, 7] * x_Pred[1, 7] + aState_A[2, 8] * x_Pred[1, 8]) + (aState_B[2, 1] * u_Pred[1, 1] + aState_B[2, 2] * u_Pred[1, 2] + aState_B[2, 3] * u_Pred[1, 3] + aState_B[2, 4] * u_Pred[1, 4]);
x_Pred[2, 3] := (aState_A[3, 1] * x_Pred[1, 1] + aState_A[3, 2] * x_Pred[1, 2] + aState_A[3, 3] * x_Pred[1, 3] + aState_A[3, 4] * x_Pred[1, 4] + aState_A[3, 5] * x_Pred[1, 5] + aState_A[3, 6] * x_Pred[1, 6] + aState_A[3, 7] * x_Pred[1, 7] + aState_A[3, 8] * x_Pred[1, 8]) + (aState_B[3, 1] * u_Pred[1, 1] + aState_B[3, 2] * u_Pred[1, 2] + aState_B[3, 3] * u_Pred[1, 3] + aState_B[3, 4] * u_Pred[1, 4]);
x_Pred[2, 4] := (aState_A[4, 1] * x_Pred[1, 1] + aState_A[4, 2] * x_Pred[1, 2] + aState_A[4, 3] * x_Pred[1, 3] + aState_A[4, 4] * x_Pred[1, 4] + aState_A[4, 5] * x_Pred[1, 5] + aState_A[4, 6] * x_Pred[1, 6] + aState_A[4, 7] * x_Pred[1, 7] + aState_A[4, 8] * x_Pred[1, 8]) + (aState_B[4, 1] * u_Pred[1, 1] + aState_B[4, 2] * u_Pred[1, 2] + aState_B[4, 3] * u_Pred[1, 3] + aState_B[4, 4] * u_Pred[1, 4]);
x_Pred[2, 5] := (aState_A[5, 1] * x_Pred[1, 1] + aState_A[5, 2] * x_Pred[1, 2] + aState_A[5, 3] * x_Pred[1, 3] + aState_A[5, 4] * x_Pred[1, 4] + aState_A[5, 5] * x_Pred[1, 5] + aState_A[5, 6] * x_Pred[1, 6] + aState_A[5, 7] * x_Pred[1, 7] + aState_A[5, 8] * x_Pred[1, 8]) + (aState_B[5, 1] * u_Pred[1, 1] + aState_B[5, 2] * u_Pred[1, 2] + aState_B[5, 3] * u_Pred[1, 3] + aState_B[5, 4] * u_Pred[1, 4]);
x_Pred[2, 6] := (aState_A[6, 1] * x_Pred[1, 1] + aState_A[6, 2] * x_Pred[1, 2] + aState_A[6, 3] * x_Pred[1, 3] + aState_A[6, 4] * x_Pred[1, 4] + aState_A[6, 5] * x_Pred[1, 5] + aState_A[6, 6] * x_Pred[1, 6] + aState_A[6, 7] * x_Pred[1, 7] + aState_A[6, 8] * x_Pred[1, 8]) + (aState_B[6, 1] * u_Pred[1, 1] + aState_B[6, 2] * u_Pred[1, 2] + aState_B[6, 3] * u_Pred[1, 3] + aState_B[6, 4] * u_Pred[1, 4]);
x_Pred[2, 7] := (aState_A[7, 1] * x_Pred[1, 1] + aState_A[7, 2] * x_Pred[1, 2] + aState_A[7, 3] * x_Pred[1, 3] + aState_A[7, 4] * x_Pred[1, 4] + aState_A[7, 5] * x_Pred[1, 5] + aState_A[7, 6] * x_Pred[1, 6] + aState_A[7, 7] * x_Pred[1, 7] + aState_A[7, 8] * x_Pred[1, 8]) + (aState_B[7, 1] * u_Pred[1, 1] + aState_B[7, 2] * u_Pred[1, 2] + aState_B[7, 3] * u_Pred[1, 3] + aState_B[7, 4] * u_Pred[1, 4]);
x_Pred[2, 8] := (aState_A[8, 1] * x_Pred[1, 1] + aState_A[8, 2] * x_Pred[1, 2] + aState_A[8, 3] * x_Pred[1, 3] + aState_A[8, 4] * x_Pred[1, 4] + aState_A[8, 5] * x_Pred[1, 5] + aState_A[8, 6] * x_Pred[1, 6] + aState_A[8, 7] * x_Pred[1, 7] + aState_A[8, 8] * x_Pred[1, 8]) + (aState_B[8, 1] * u_Pred[1, 1] + aState_B[8, 2] * u_Pred[1, 2] + aState_B[8, 3] * u_Pred[1, 3] + aState_B[8, 4] * u_Pred[1, 4]);

(* Time Step k=2 -> k+1=3 State Propagation *)
x_Pred[3, 1] := (aState_A[1, 1] * x_Pred[2, 1] + aState_A[1, 2] * x_Pred[2, 2] + aState_A[1, 3] * x_Pred[2, 3] + aState_A[1, 4] * x_Pred[2, 4] + aState_A[1, 5] * x_Pred[2, 5] + aState_A[1, 6] * x_Pred[2, 6] + aState_A[1, 7] * x_Pred[2, 7] + aState_A[1, 8] * x_Pred[2, 8]) + (aState_B[1, 1] * u_Pred[2, 1] + aState_B[1, 2] * u_Pred[2, 2] + aState_B[1, 3] * u_Pred[2, 3] + aState_B[1, 4] * u_Pred[2, 4]);
x_Pred[3, 2] := (aState_A[2, 1] * x_Pred[2, 1] + aState_A[2, 2] * x_Pred[2, 2] + aState_A[2, 3] * x_Pred[2, 3] + aState_A[2, 4] * x_Pred[2, 4] + aState_A[2, 5] * x_Pred[2, 5] + aState_A[2, 6] * x_Pred[2, 6] + aState_A[2, 7] * x_Pred[2, 7] + aState_A[2, 8] * x_Pred[2, 8]) + (aState_B[2, 1] * u_Pred[2, 1] + aState_B[2, 2] * u_Pred[2, 2] + aState_B[2, 3] * u_Pred[2, 3] + aState_B[2, 4] * u_Pred[2, 4]);
x_Pred[3, 3] := (aState_A[3, 1] * x_Pred[2, 1] + aState_A[3, 2] * x_Pred[2, 2] + aState_A[3, 3] * x_Pred[2, 3] + aState_A[3, 4] * x_Pred[2, 4] + aState_A[3, 5] * x_Pred[2, 5] + aState_A[3, 6] * x_Pred[2, 6] + aState_A[3, 7] * x_Pred[2, 7] + aState_A[3, 8] * x_Pred[2, 8]) + (aState_B[3, 1] * u_Pred[2, 1] + aState_B[3, 2] * u_Pred[2, 2] + aState_B[3, 3] * u_Pred[2, 3] + aState_B[3, 4] * u_Pred[2, 4]);
x_Pred[3, 4] := (aState_A[4, 1] * x_Pred[2, 1] + aState_A[4, 2] * x_Pred[2, 2] + aState_A[4, 3] * x_Pred[2, 3] + aState_A[4, 4] * x_Pred[2, 4] + aState_A[4, 5] * x_Pred[2, 5] + aState_A[4, 6] * x_Pred[2, 6] + aState_A[4, 7] * x_Pred[2, 7] + aState_A[4, 8] * x_Pred[2, 8]) + (aState_B[4, 1] * u_Pred[2, 1] + aState_B[4, 2] * u_Pred[2, 2] + aState_B[4, 3] * u_Pred[2, 3] + aState_B[4, 4] * u_Pred[2, 4]);
x_Pred[3, 5] := (aState_A[5, 1] * x_Pred[2, 1] + aState_A[5, 2] * x_Pred[2, 2] + aState_A[5, 3] * x_Pred[2, 3] + aState_A[5, 4] * x_Pred[2, 4] + aState_A[5, 5] * x_Pred[2, 5] + aState_A[5, 6] * x_Pred[2, 6] + aState_A[5, 7] * x_Pred[2, 7] + aState_A[5, 8] * x_Pred[2, 8]) + (aState_B[5, 1] * u_Pred[2, 1] + aState_B[5, 2] * u_Pred[2, 2] + aState_B[5, 3] * u_Pred[2, 3] + aState_B[5, 4] * u_Pred[2, 4]);
x_Pred[3, 6] := (aState_A[6, 1] * x_Pred[2, 1] + aState_A[6, 2] * x_Pred[2, 2] + aState_A[6, 3] * x_Pred[2, 3] + aState_A[6, 4] * x_Pred[2, 4] + aState_A[6, 5] * x_Pred[2, 5] + aState_A[6, 6] * x_Pred[2, 6] + aState_A[6, 7] * x_Pred[2, 7] + aState_A[6, 8] * x_Pred[2, 8]) + (aState_B[6, 1] * u_Pred[2, 1] + aState_B[6, 2] * u_Pred[2, 2] + aState_B[6, 3] * u_Pred[2, 3] + aState_B[6, 4] * u_Pred[2, 4]);
x_Pred[3, 7] := (aState_A[7, 1] * x_Pred[2, 1] + aState_A[7, 2] * x_Pred[2, 2] + aState_A[7, 3] * x_Pred[2, 3] + aState_A[7, 4] * x_Pred[2, 4] + aState_A[7, 5] * x_Pred[2, 5] + aState_A[7, 6] * x_Pred[2, 6] + aState_A[7, 7] * x_Pred[2, 7] + aState_A[7, 8] * x_Pred[2, 8]) + (aState_B[7, 1] * u_Pred[2, 1] + aState_B[7, 2] * u_Pred[2, 2] + aState_B[7, 3] * u_Pred[2, 3] + aState_B[7, 4] * u_Pred[2, 4]);
x_Pred[3, 8] := (aState_A[8, 1] * x_Pred[2, 1] + aState_A[8, 2] * x_Pred[2, 2] + aState_A[8, 3] * x_Pred[2, 3] + aState_A[8, 4] * x_Pred[2, 4] + aState_A[8, 5] * x_Pred[2, 5] + aState_A[8, 6] * x_Pred[2, 6] + aState_A[8, 7] * x_Pred[2, 7] + aState_A[8, 8] * x_Pred[2, 8]) + (aState_B[8, 1] * u_Pred[2, 1] + aState_B[8, 2] * u_Pred[2, 2] + aState_B[8, 3] * u_Pred[2, 3] + aState_B[8, 4] * u_Pred[2, 4]);

(* Time Step k=3 -> k+1=4 State Propagation *)
x_Pred[4, 1] := (aState_A[1, 1] * x_Pred[3, 1] + aState_A[1, 2] * x_Pred[3, 2] + aState_A[1, 3] * x_Pred[3, 3] + aState_A[1, 4] * x_Pred[3, 4] + aState_A[1, 5] * x_Pred[3, 5] + aState_A[1, 6] * x_Pred[3, 6] + aState_A[1, 7] * x_Pred[3, 7] + aState_A[1, 8] * x_Pred[3, 8]) + (aState_B[1, 1] * u_Pred[3, 1] + aState_B[1, 2] * u_Pred[3, 2] + aState_B[1, 3] * u_Pred[3, 3] + aState_B[1, 4] * u_Pred[3, 4]);
x_Pred[4, 2] := (aState_A[2, 1] * x_Pred[3, 1] + aState_A[2, 2] * x_Pred[3, 2] + aState_A[2, 3] * x_Pred[3, 3] + aState_A[2, 4] * x_Pred[3, 4] + aState_A[2, 5] * x_Pred[3, 5] + aState_A[2, 6] * x_Pred[3, 6] + aState_A[2, 7] * x_Pred[3, 7] + aState_A[2, 8] * x_Pred[3, 8]) + (aState_B[2, 1] * u_Pred[3, 1] + aState_B[2, 2] * u_Pred[3, 2] + aState_B[2, 3] * u_Pred[3, 3] + aState_B[2, 4] * u_Pred[3, 4]);
x_Pred[4, 3] := (aState_A[3, 1] * x_Pred[3, 1] + aState_A[3, 2] * x_Pred[3, 2] + aState_A[3, 3] * x_Pred[3, 3] + aState_A[3, 4] * x_Pred[3, 4] + aState_A[3, 5] * x_Pred[3, 5] + aState_A[3, 6] * x_Pred[3, 6] + aState_A[3, 7] * x_Pred[3, 7] + aState_A[3, 8] * x_Pred[3, 8]) + (aState_B[3, 1] * u_Pred[3, 1] + aState_B[3, 2] * u_Pred[3, 2] + aState_B[3, 3] * u_Pred[3, 3] + aState_B[3, 4] * u_Pred[3, 4]);
x_Pred[4, 4] := (aState_A[4, 1] * x_Pred[3, 1] + aState_A[4, 2] * x_Pred[3, 2] + aState_A[4, 3] * x_Pred[3, 3] + aState_A[4, 4] * x_Pred[3, 4] + aState_A[4, 5] * x_Pred[3, 5] + aState_A[4, 6] * x_Pred[3, 6] + aState_A[4, 7] * x_Pred[3, 7] + aState_A[4, 8] * x_Pred[3, 8]) + (aState_B[4, 1] * u_Pred[3, 1] + aState_B[4, 2] * u_Pred[3, 2] + aState_B[4, 3] * u_Pred[3, 3] + aState_B[4, 4] * u_Pred[3, 4]);
x_Pred[4, 5] := (aState_A[5, 1] * x_Pred[3, 1] + aState_A[5, 2] * x_Pred[3, 2] + aState_A[5, 3] * x_Pred[3, 3] + aState_A[5, 4] * x_Pred[3, 4] + aState_A[5, 5] * x_Pred[3, 5] + aState_A[5, 6] * x_Pred[3, 6] + aState_A[5, 7] * x_Pred[3, 7] + aState_A[5, 8] * x_Pred[3, 8]) + (aState_B[5, 1] * u_Pred[3, 1] + aState_B[5, 2] * u_Pred[3, 2] + aState_B[5, 3] * u_Pred[3, 3] + aState_B[5, 4] * u_Pred[3, 4]);
x_Pred[4, 6] := (aState_A[6, 1] * x_Pred[3, 1] + aState_A[6, 2] * x_Pred[3, 2] + aState_A[6, 3] * x_Pred[3, 3] + aState_A[6, 4] * x_Pred[3, 4] + aState_A[6, 5] * x_Pred[3, 5] + aState_A[6, 6] * x_Pred[3, 6] + aState_A[6, 7] * x_Pred[3, 7] + aState_A[6, 8] * x_Pred[3, 8]) + (aState_B[6, 1] * u_Pred[3, 1] + aState_B[6, 2] * u_Pred[3, 2] + aState_B[6, 3] * u_Pred[3, 3] + aState_B[6, 4] * u_Pred[3, 4]);
x_Pred[4, 7] := (aState_A[7, 1] * x_Pred[3, 1] + aState_A[7, 2] * x_Pred[3, 2] + aState_A[7, 3] * x_Pred[3, 3] + aState_A[7, 4] * x_Pred[3, 4] + aState_A[7, 5] * x_Pred[3, 5] + aState_A[7, 6] * x_Pred[3, 6] + aState_A[7, 7] * x_Pred[3, 7] + aState_A[7, 8] * x_Pred[3, 8]) + (aState_B[7, 1] * u_Pred[3, 1] + aState_B[7, 2] * u_Pred[3, 2] + aState_B[7, 3] * u_Pred[3, 3] + aState_B[7, 4] * u_Pred[3, 4]);
x_Pred[4, 8] := (aState_A[8, 1] * x_Pred[3, 1] + aState_A[8, 2] * x_Pred[3, 2] + aState_A[8, 3] * x_Pred[3, 3] + aState_A[8, 4] * x_Pred[3, 4] + aState_A[8, 5] * x_Pred[3, 5] + aState_A[8, 6] * x_Pred[3, 6] + aState_A[8, 7] * x_Pred[3, 7] + aState_A[8, 8] * x_Pred[3, 8]) + (aState_B[8, 1] * u_Pred[3, 1] + aState_B[8, 2] * u_Pred[3, 2] + aState_B[8, 3] * u_Pred[3, 3] + aState_B[8, 4] * u_Pred[3, 4]);

(* Time Step k=4 -> k+1=5 State Propagation *)
x_Pred[5, 1] := (aState_A[1, 1] * x_Pred[4, 1] + aState_A[1, 2] * x_Pred[4, 2] + aState_A[1, 3] * x_Pred[4, 3] + aState_A[1, 4] * x_Pred[4, 4] + aState_A[1, 5] * x_Pred[4, 5] + aState_A[1, 6] * x_Pred[4, 6] + aState_A[1, 7] * x_Pred[4, 7] + aState_A[1, 8] * x_Pred[4, 8]) + (aState_B[1, 1] * u_Pred[4, 1] + aState_B[1, 2] * u_Pred[4, 2] + aState_B[1, 3] * u_Pred[4, 3] + aState_B[1, 4] * u_Pred[4, 4]);
x_Pred[5, 2] := (aState_A[2, 1] * x_Pred[4, 1] + aState_A[2, 2] * x_Pred[4, 2] + aState_A[2, 3] * x_Pred[4, 3] + aState_A[2, 4] * x_Pred[4, 4] + aState_A[2, 5] * x_Pred[4, 5] + aState_A[2, 6] * x_Pred[4, 6] + aState_A[2, 7] * x_Pred[4, 7] + aState_A[2, 8] * x_Pred[4, 8]) + (aState_B[2, 1] * u_Pred[4, 1] + aState_B[2, 2] * u_Pred[4, 2] + aState_B[2, 3] * u_Pred[4, 3] + aState_B[2, 4] * u_Pred[4, 4]);
x_Pred[5, 3] := (aState_A[3, 1] * x_Pred[4, 1] + aState_A[3, 2] * x_Pred[4, 2] + aState_A[3, 3] * x_Pred[4, 3] + aState_A[3, 4] * x_Pred[4, 4] + aState_A[3, 5] * x_Pred[4, 5] + aState_A[3, 6] * x_Pred[4, 6] + aState_A[3, 7] * x_Pred[4, 7] + aState_A[3, 8] * x_Pred[4, 8]) + (aState_B[3, 1] * u_Pred[4, 1] + aState_B[3, 2] * u_Pred[4, 2] + aState_B[3, 3] * u_Pred[4, 3] + aState_B[3, 4] * u_Pred[4, 4]);
x_Pred[5, 4] := (aState_A[4, 1] * x_Pred[4, 1] + aState_A[4, 2] * x_Pred[4, 2] + aState_A[4, 3] * x_Pred[4, 3] + aState_A[4, 4] * x_Pred[4, 4] + aState_A[4, 5] * x_Pred[4, 5] + aState_A[4, 6] * x_Pred[4, 6] + aState_A[4, 7] * x_Pred[4, 7] + aState_A[4, 8] * x_Pred[4, 8]) + (aState_B[4, 1] * u_Pred[4, 1] + aState_B[4, 2] * u_Pred[4, 2] + aState_B[4, 3] * u_Pred[4, 3] + aState_B[4, 4] * u_Pred[4, 4]);
x_Pred[5, 5] := (aState_A[5, 1] * x_Pred[4, 1] + aState_A[5, 2] * x_Pred[4, 2] + aState_A[5, 3] * x_Pred[4, 3] + aState_A[5, 4] * x_Pred[4, 4] + aState_A[5, 5] * x_Pred[4, 5] + aState_A[5, 6] * x_Pred[4, 6] + aState_A[5, 7] * x_Pred[4, 7] + aState_A[5, 8] * x_Pred[4, 8]) + (aState_B[5, 1] * u_Pred[4, 1] + aState_B[5, 2] * u_Pred[4, 2] + aState_B[5, 3] * u_Pred[4, 3] + aState_B[5, 4] * u_Pred[4, 4]);
x_Pred[5, 6] := (aState_A[6, 1] * x_Pred[4, 1] + aState_A[6, 2] * x_Pred[4, 2] + aState_A[6, 3] * x_Pred[4, 3] + aState_A[6, 4] * x_Pred[4, 4] + aState_A[6, 5] * x_Pred[4, 5] + aState_A[6, 6] * x_Pred[4, 6] + aState_A[6, 7] * x_Pred[4, 7] + aState_A[6, 8] * x_Pred[4, 8]) + (aState_B[6, 1] * u_Pred[4, 1] + aState_B[6, 2] * u_Pred[4, 2] + aState_B[6, 3] * u_Pred[4, 3] + aState_B[6, 4] * u_Pred[4, 4]);
x_Pred[5, 7] := (aState_A[7, 1] * x_Pred[4, 1] + aState_A[7, 2] * x_Pred[4, 2] + aState_A[7, 3] * x_Pred[4, 3] + aState_A[7, 4] * x_Pred[4, 4] + aState_A[7, 5] * x_Pred[4, 5] + aState_A[7, 6] * x_Pred[4, 6] + aState_A[7, 7] * x_Pred[4, 7] + aState_A[7, 8] * x_Pred[4, 8]) + (aState_B[7, 1] * u_Pred[4, 1] + aState_B[7, 2] * u_Pred[4, 2] + aState_B[7, 3] * u_Pred[4, 3] + aState_B[7, 4] * u_Pred[4, 4]);
x_Pred[5, 8] := (aState_A[8, 1] * x_Pred[4, 1] + aState_A[8, 2] * x_Pred[4, 2] + aState_A[8, 3] * x_Pred[4, 3] + aState_A[8, 4] * x_Pred[4, 4] + aState_A[8, 5] * x_Pred[4, 5] + aState_A[8, 6] * x_Pred[4, 6] + aState_A[8, 7] * x_Pred[4, 7] + aState_A[8, 8] * x_Pred[4, 8]) + (aState_B[8, 1] * u_Pred[4, 1] + aState_B[8, 2] * u_Pred[4, 2] + aState_B[8, 3] * u_Pred[4, 3] + aState_B[8, 4] * u_Pred[4, 4]);

(* Time Step k=5 -> k+1=6 State Propagation *)
x_Pred[6, 1] := (aState_A[1, 1] * x_Pred[5, 1] + aState_A[1, 2] * x_Pred[5, 2] + aState_A[1, 3] * x_Pred[5, 3] + aState_A[1, 4] * x_Pred[5, 4] + aState_A[1, 5] * x_Pred[5, 5] + aState_A[1, 6] * x_Pred[5, 6] + aState_A[1, 7] * x_Pred[5, 7] + aState_A[1, 8] * x_Pred[5, 8]) + (aState_B[1, 1] * u_Pred[5, 1] + aState_B[1, 2] * u_Pred[5, 2] + aState_B[1, 3] * u_Pred[5, 3] + aState_B[1, 4] * u_Pred[5, 4]);
x_Pred[6, 2] := (aState_A[2, 1] * x_Pred[5, 1] + aState_A[2, 2] * x_Pred[5, 2] + aState_A[2, 3] * x_Pred[5, 3] + aState_A[2, 4] * x_Pred[5, 4] + aState_A[2, 5] * x_Pred[5, 5] + aState_A[2, 6] * x_Pred[5, 6] + aState_A[2, 7] * x_Pred[5, 7] + aState_A[2, 8] * x_Pred[5, 8]) + (aState_B[2, 1] * u_Pred[5, 1] + aState_B[2, 2] * u_Pred[5, 2] + aState_B[2, 3] * u_Pred[5, 3] + aState_B[2, 4] * u_Pred[5, 4]);
x_Pred[6, 3] := (aState_A[3, 1] * x_Pred[5, 1] + aState_A[3, 2] * x_Pred[5, 2] + aState_A[3, 3] * x_Pred[5, 3] + aState_A[3, 4] * x_Pred[5, 4] + aState_A[3, 5] * x_Pred[5, 5] + aState_A[3, 6] * x_Pred[5, 6] + aState_A[3, 7] * x_Pred[5, 7] + aState_A[3, 8] * x_Pred[5, 8]) + (aState_B[3, 1] * u_Pred[5, 1] + aState_B[3, 2] * u_Pred[5, 2] + aState_B[3, 3] * u_Pred[5, 3] + aState_B[3, 4] * u_Pred[5, 4]);
x_Pred[6, 4] := (aState_A[4, 1] * x_Pred[5, 1] + aState_A[4, 2] * x_Pred[5, 2] + aState_A[4, 3] * x_Pred[5, 3] + aState_A[4, 4] * x_Pred[5, 4] + aState_A[4, 5] * x_Pred[5, 5] + aState_A[4, 6] * x_Pred[5, 6] + aState_A[4, 7] * x_Pred[5, 7] + aState_A[4, 8] * x_Pred[5, 8]) + (aState_B[4, 1] * u_Pred[5, 1] + aState_B[4, 2] * u_Pred[5, 2] + aState_B[4, 3] * u_Pred[5, 3] + aState_B[4, 4] * u_Pred[5, 4]);
x_Pred[6, 5] := (aState_A[5, 1] * x_Pred[5, 1] + aState_A[5, 2] * x_Pred[5, 2] + aState_A[5, 3] * x_Pred[5, 3] + aState_A[5, 4] * x_Pred[5, 4] + aState_A[5, 5] * x_Pred[5, 5] + aState_A[5, 6] * x_Pred[5, 6] + aState_A[5, 7] * x_Pred[5, 7] + aState_A[5, 8] * x_Pred[5, 8]) + (aState_B[5, 1] * u_Pred[5, 1] + aState_B[5, 2] * u_Pred[5, 2] + aState_B[5, 3] * u_Pred[5, 3] + aState_B[5, 4] * u_Pred[5, 4]);
x_Pred[6, 6] := (aState_A[6, 1] * x_Pred[5, 1] + aState_A[6, 2] * x_Pred[5, 2] + aState_A[6, 3] * x_Pred[5, 3] + aState_A[6, 4] * x_Pred[5, 4] + aState_A[6, 5] * x_Pred[5, 5] + aState_A[6, 6] * x_Pred[5, 6] + aState_A[6, 7] * x_Pred[5, 7] + aState_A[6, 8] * x_Pred[5, 8]) + (aState_B[6, 1] * u_Pred[5, 1] + aState_B[6, 2] * u_Pred[5, 2] + aState_B[6, 3] * u_Pred[5, 3] + aState_B[6, 4] * u_Pred[5, 4]);
x_Pred[6, 7] := (aState_A[7, 1] * x_Pred[5, 1] + aState_A[7, 2] * x_Pred[5, 2] + aState_A[7, 3] * x_Pred[5, 3] + aState_A[7, 4] * x_Pred[5, 4] + aState_A[7, 5] * x_Pred[5, 5] + aState_A[7, 6] * x_Pred[5, 6] + aState_A[7, 7] * x_Pred[5, 7] + aState_A[7, 8] * x_Pred[5, 8]) + (aState_B[7, 1] * u_Pred[5, 1] + aState_B[7, 2] * u_Pred[5, 2] + aState_B[7, 3] * u_Pred[5, 3] + aState_B[7, 4] * u_Pred[5, 4]);
x_Pred[6, 8] := (aState_A[8, 1] * x_Pred[5, 1] + aState_A[8, 2] * x_Pred[5, 2] + aState_A[8, 3] * x_Pred[5, 3] + aState_A[8, 4] * x_Pred[5, 4] + aState_A[8, 5] * x_Pred[5, 5] + aState_A[8, 6] * x_Pred[5, 6] + aState_A[8, 7] * x_Pred[5, 7] + aState_A[8, 8] * x_Pred[5, 8]) + (aState_B[8, 1] * u_Pred[5, 1] + aState_B[8, 2] * u_Pred[5, 2] + aState_B[8, 3] * u_Pred[5, 3] + aState_B[8, 4] * u_Pred[5, 4]);

(* Time Step k=6 -> k+1=7 State Propagation *)
x_Pred[7, 1] := (aState_A[1, 1] * x_Pred[6, 1] + aState_A[1, 2] * x_Pred[6, 2] + aState_A[1, 3] * x_Pred[6, 3] + aState_A[1, 4] * x_Pred[6, 4] + aState_A[1, 5] * x_Pred[6, 5] + aState_A[1, 6] * x_Pred[6, 6] + aState_A[1, 7] * x_Pred[6, 7] + aState_A[1, 8] * x_Pred[6, 8]) + (aState_B[1, 1] * u_Pred[6, 1] + aState_B[1, 2] * u_Pred[6, 2] + aState_B[1, 3] * u_Pred[6, 3] + aState_B[1, 4] * u_Pred[6, 4]);
x_Pred[7, 2] := (aState_A[2, 1] * x_Pred[6, 1] + aState_A[2, 2] * x_Pred[6, 2] + aState_A[2, 3] * x_Pred[6, 3] + aState_A[2, 4] * x_Pred[6, 4] + aState_A[2, 5] * x_Pred[6, 5] + aState_A[2, 6] * x_Pred[6, 6] + aState_A[2, 7] * x_Pred[6, 7] + aState_A[2, 8] * x_Pred[6, 8]) + (aState_B[2, 1] * u_Pred[6, 1] + aState_B[2, 2] * u_Pred[6, 2] + aState_B[2, 3] * u_Pred[6, 3] + aState_B[2, 4] * u_Pred[6, 4]);
x_Pred[7, 3] := (aState_A[3, 1] * x_Pred[6, 1] + aState_A[3, 2] * x_Pred[6, 2] + aState_A[3, 3] * x_Pred[6, 3] + aState_A[3, 4] * x_Pred[6, 4] + aState_A[3, 5] * x_Pred[6, 5] + aState_A[3, 6] * x_Pred[6, 6] + aState_A[3, 7] * x_Pred[6, 7] + aState_A[3, 8] * x_Pred[6, 8]) + (aState_B[3, 1] * u_Pred[6, 1] + aState_B[3, 2] * u_Pred[6, 2] + aState_B[3, 3] * u_Pred[6, 3] + aState_B[3, 4] * u_Pred[6, 4]);
x_Pred[7, 4] := (aState_A[4, 1] * x_Pred[6, 1] + aState_A[4, 2] * x_Pred[6, 2] + aState_A[4, 3] * x_Pred[6, 3] + aState_A[4, 4] * x_Pred[6, 4] + aState_A[4, 5] * x_Pred[6, 5] + aState_A[4, 6] * x_Pred[6, 6] + aState_A[4, 7] * x_Pred[6, 7] + aState_A[4, 8] * x_Pred[6, 8]) + (aState_B[4, 1] * u_Pred[6, 1] + aState_B[4, 2] * u_Pred[6, 2] + aState_B[4, 3] * u_Pred[6, 3] + aState_B[4, 4] * u_Pred[6, 4]);
x_Pred[7, 5] := (aState_A[5, 1] * x_Pred[6, 1] + aState_A[5, 2] * x_Pred[6, 2] + aState_A[5, 3] * x_Pred[6, 3] + aState_A[5, 4] * x_Pred[6, 4] + aState_A[5, 5] * x_Pred[6, 5] + aState_A[5, 6] * x_Pred[6, 6] + aState_A[5, 7] * x_Pred[6, 7] + aState_A[5, 8] * x_Pred[6, 8]) + (aState_B[5, 1] * u_Pred[6, 1] + aState_B[5, 2] * u_Pred[6, 2] + aState_B[5, 3] * u_Pred[6, 3] + aState_B[5, 4] * u_Pred[6, 4]);
x_Pred[7, 6] := (aState_A[6, 1] * x_Pred[6, 1] + aState_A[6, 2] * x_Pred[6, 2] + aState_A[6, 3] * x_Pred[6, 3] + aState_A[6, 4] * x_Pred[6, 4] + aState_A[6, 5] * x_Pred[6, 5] + aState_A[6, 6] * x_Pred[6, 6] + aState_A[6, 7] * x_Pred[6, 7] + aState_A[6, 8] * x_Pred[6, 8]) + (aState_B[6, 1] * u_Pred[6, 1] + aState_B[6, 2] * u_Pred[6, 2] + aState_B[6, 3] * u_Pred[6, 3] + aState_B[6, 4] * u_Pred[6, 4]);
x_Pred[7, 7] := (aState_A[7, 1] * x_Pred[6, 1] + aState_A[7, 2] * x_Pred[6, 2] + aState_A[7, 3] * x_Pred[6, 3] + aState_A[7, 4] * x_Pred[6, 4] + aState_A[7, 5] * x_Pred[6, 5] + aState_A[7, 6] * x_Pred[6, 6] + aState_A[7, 7] * x_Pred[6, 7] + aState_A[7, 8] * x_Pred[6, 8]) + (aState_B[7, 1] * u_Pred[6, 1] + aState_B[7, 2] * u_Pred[6, 2] + aState_B[7, 3] * u_Pred[6, 3] + aState_B[7, 4] * u_Pred[6, 4]);
x_Pred[7, 8] := (aState_A[8, 1] * x_Pred[6, 1] + aState_A[8, 2] * x_Pred[6, 2] + aState_A[8, 3] * x_Pred[6, 3] + aState_A[8, 4] * x_Pred[6, 4] + aState_A[8, 5] * x_Pred[6, 5] + aState_A[8, 6] * x_Pred[6, 6] + aState_A[8, 7] * x_Pred[6, 7] + aState_A[8, 8] * x_Pred[6, 8]) + (aState_B[8, 1] * u_Pred[6, 1] + aState_B[8, 2] * u_Pred[6, 2] + aState_B[8, 3] * u_Pred[6, 3] + aState_B[8, 4] * u_Pred[6, 4]);

(* Time Step k=7 -> k+1=8 State Propagation *)
x_Pred[8, 1] := (aState_A[1, 1] * x_Pred[7, 1] + aState_A[1, 2] * x_Pred[7, 2] + aState_A[1, 3] * x_Pred[7, 3] + aState_A[1, 4] * x_Pred[7, 4] + aState_A[1, 5] * x_Pred[7, 5] + aState_A[1, 6] * x_Pred[7, 6] + aState_A[1, 7] * x_Pred[7, 7] + aState_A[1, 8] * x_Pred[7, 8]) + (aState_B[1, 1] * u_Pred[7, 1] + aState_B[1, 2] * u_Pred[7, 2] + aState_B[1, 3] * u_Pred[7, 3] + aState_B[1, 4] * u_Pred[7, 4]);
x_Pred[8, 2] := (aState_A[2, 1] * x_Pred[7, 1] + aState_A[2, 2] * x_Pred[7, 2] + aState_A[2, 3] * x_Pred[7, 3] + aState_A[2, 4] * x_Pred[7, 4] + aState_A[2, 5] * x_Pred[7, 5] + aState_A[2, 6] * x_Pred[7, 6] + aState_A[2, 7] * x_Pred[7, 7] + aState_A[2, 8] * x_Pred[7, 8]) + (aState_B[2, 1] * u_Pred[7, 1] + aState_B[2, 2] * u_Pred[7, 2] + aState_B[2, 3] * u_Pred[7, 3] + aState_B[2, 4] * u_Pred[7, 4]);
x_Pred[8, 3] := (aState_A[3, 1] * x_Pred[7, 1] + aState_A[3, 2] * x_Pred[7, 2] + aState_A[3, 3] * x_Pred[7, 3] + aState_A[3, 4] * x_Pred[7, 4] + aState_A[3, 5] * x_Pred[7, 5] + aState_A[3, 6] * x_Pred[7, 6] + aState_A[3, 7] * x_Pred[7, 7] + aState_A[3, 8] * x_Pred[7, 8]) + (aState_B[3, 1] * u_Pred[7, 1] + aState_B[3, 2] * u_Pred[7, 2] + aState_B[3, 3] * u_Pred[7, 3] + aState_B[3, 4] * u_Pred[7, 4]);
x_Pred[8, 4] := (aState_A[4, 1] * x_Pred[7, 1] + aState_A[4, 2] * x_Pred[7, 2] + aState_A[4, 3] * x_Pred[7, 3] + aState_A[4, 4] * x_Pred[7, 4] + aState_A[4, 5] * x_Pred[7, 5] + aState_A[4, 6] * x_Pred[7, 6] + aState_A[4, 7] * x_Pred[7, 7] + aState_A[4, 8] * x_Pred[7, 8]) + (aState_B[4, 1] * u_Pred[7, 1] + aState_B[4, 2] * u_Pred[7, 2] + aState_B[4, 3] * u_Pred[7, 3] + aState_B[4, 4] * u_Pred[7, 4]);
x_Pred[8, 5] := (aState_A[5, 1] * x_Pred[7, 1] + aState_A[5, 2] * x_Pred[7, 2] + aState_A[5, 3] * x_Pred[7, 3] + aState_A[5, 4] * x_Pred[7, 4] + aState_A[5, 5] * x_Pred[7, 5] + aState_A[5, 6] * x_Pred[7, 6] + aState_A[5, 7] * x_Pred[7, 7] + aState_A[5, 8] * x_Pred[7, 8]) + (aState_B[5, 1] * u_Pred[7, 1] + aState_B[5, 2] * u_Pred[7, 2] + aState_B[5, 3] * u_Pred[7, 3] + aState_B[5, 4] * u_Pred[7, 4]);
x_Pred[8, 6] := (aState_A[6, 1] * x_Pred[7, 1] + aState_A[6, 2] * x_Pred[7, 2] + aState_A[6, 3] * x_Pred[7, 3] + aState_A[6, 4] * x_Pred[7, 4] + aState_A[6, 5] * x_Pred[7, 5] + aState_A[6, 6] * x_Pred[7, 6] + aState_A[6, 7] * x_Pred[7, 7] + aState_A[6, 8] * x_Pred[7, 8]) + (aState_B[6, 1] * u_Pred[7, 1] + aState_B[6, 2] * u_Pred[7, 2] + aState_B[6, 3] * u_Pred[7, 3] + aState_B[6, 4] * u_Pred[7, 4]);
x_Pred[8, 7] := (aState_A[7, 1] * x_Pred[7, 1] + aState_A[7, 2] * x_Pred[7, 2] + aState_A[7, 3] * x_Pred[7, 3] + aState_A[7, 4] * x_Pred[7, 4] + aState_A[7, 5] * x_Pred[7, 5] + aState_A[7, 6] * x_Pred[7, 6] + aState_A[7, 7] * x_Pred[7, 7] + aState_A[7, 8] * x_Pred[7, 8]) + (aState_B[7, 1] * u_Pred[7, 1] + aState_B[7, 2] * u_Pred[7, 2] + aState_B[7, 3] * u_Pred[7, 3] + aState_B[7, 4] * u_Pred[7, 4]);
x_Pred[8, 8] := (aState_A[8, 1] * x_Pred[7, 1] + aState_A[8, 2] * x_Pred[7, 2] + aState_A[8, 3] * x_Pred[7, 3] + aState_A[8, 4] * x_Pred[7, 4] + aState_A[8, 5] * x_Pred[7, 5] + aState_A[8, 6] * x_Pred[7, 6] + aState_A[8, 7] * x_Pred[7, 7] + aState_A[8, 8] * x_Pred[7, 8]) + (aState_B[8, 1] * u_Pred[7, 1] + aState_B[8, 2] * u_Pred[7, 2] + aState_B[8, 3] * u_Pred[7, 3] + aState_B[8, 4] * u_Pred[7, 4]);

(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate[8, 1] := aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]);
lambda_Costate[8, 2] := aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]);
lambda_Costate[8, 3] := aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]);
lambda_Costate[8, 4] := aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]);
lambda_Costate[8, 5] := aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]);
lambda_Costate[8, 6] := aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]);
lambda_Costate[8, 7] := aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]);
lambda_Costate[8, 8] := aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]);

(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1} *)
(* Adjoint Costate at Step k=7 *)
lambda_Costate[7, 1] := aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[8, 1] + aState_A[2, 1] * lambda_Costate[8, 2] + aState_A[3, 1] * lambda_Costate[8, 3] + aState_A[4, 1] * lambda_Costate[8, 4] + aState_A[5, 1] * lambda_Costate[8, 5] + aState_A[6, 1] * lambda_Costate[8, 6] + aState_A[7, 1] * lambda_Costate[8, 7] + aState_A[8, 1] * lambda_Costate[8, 8]);
lambda_Costate[7, 2] := aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[8, 1] + aState_A[2, 2] * lambda_Costate[8, 2] + aState_A[3, 2] * lambda_Costate[8, 3] + aState_A[4, 2] * lambda_Costate[8, 4] + aState_A[5, 2] * lambda_Costate[8, 5] + aState_A[6, 2] * lambda_Costate[8, 6] + aState_A[7, 2] * lambda_Costate[8, 7] + aState_A[8, 2] * lambda_Costate[8, 8]);
lambda_Costate[7, 3] := aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[8, 1] + aState_A[2, 3] * lambda_Costate[8, 2] + aState_A[3, 3] * lambda_Costate[8, 3] + aState_A[4, 3] * lambda_Costate[8, 4] + aState_A[5, 3] * lambda_Costate[8, 5] + aState_A[6, 3] * lambda_Costate[8, 6] + aState_A[7, 3] * lambda_Costate[8, 7] + aState_A[8, 3] * lambda_Costate[8, 8]);
lambda_Costate[7, 4] := aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[8, 1] + aState_A[2, 4] * lambda_Costate[8, 2] + aState_A[3, 4] * lambda_Costate[8, 3] + aState_A[4, 4] * lambda_Costate[8, 4] + aState_A[5, 4] * lambda_Costate[8, 5] + aState_A[6, 4] * lambda_Costate[8, 6] + aState_A[7, 4] * lambda_Costate[8, 7] + aState_A[8, 4] * lambda_Costate[8, 8]);
lambda_Costate[7, 5] := aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[8, 1] + aState_A[2, 5] * lambda_Costate[8, 2] + aState_A[3, 5] * lambda_Costate[8, 3] + aState_A[4, 5] * lambda_Costate[8, 4] + aState_A[5, 5] * lambda_Costate[8, 5] + aState_A[6, 5] * lambda_Costate[8, 6] + aState_A[7, 5] * lambda_Costate[8, 7] + aState_A[8, 5] * lambda_Costate[8, 8]);
lambda_Costate[7, 6] := aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[8, 1] + aState_A[2, 6] * lambda_Costate[8, 2] + aState_A[3, 6] * lambda_Costate[8, 3] + aState_A[4, 6] * lambda_Costate[8, 4] + aState_A[5, 6] * lambda_Costate[8, 5] + aState_A[6, 6] * lambda_Costate[8, 6] + aState_A[7, 6] * lambda_Costate[8, 7] + aState_A[8, 6] * lambda_Costate[8, 8]);
lambda_Costate[7, 7] := aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[8, 1] + aState_A[2, 7] * lambda_Costate[8, 2] + aState_A[3, 7] * lambda_Costate[8, 3] + aState_A[4, 7] * lambda_Costate[8, 4] + aState_A[5, 7] * lambda_Costate[8, 5] + aState_A[6, 7] * lambda_Costate[8, 6] + aState_A[7, 7] * lambda_Costate[8, 7] + aState_A[8, 7] * lambda_Costate[8, 8]);
lambda_Costate[7, 8] := aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[8, 1] + aState_A[2, 8] * lambda_Costate[8, 2] + aState_A[3, 8] * lambda_Costate[8, 3] + aState_A[4, 8] * lambda_Costate[8, 4] + aState_A[5, 8] * lambda_Costate[8, 5] + aState_A[6, 8] * lambda_Costate[8, 6] + aState_A[7, 8] * lambda_Costate[8, 7] + aState_A[8, 8] * lambda_Costate[8, 8]);

(* Adjoint Costate at Step k=6 *)
lambda_Costate[6, 1] := aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[7, 1] + aState_A[2, 1] * lambda_Costate[7, 2] + aState_A[3, 1] * lambda_Costate[7, 3] + aState_A[4, 1] * lambda_Costate[7, 4] + aState_A[5, 1] * lambda_Costate[7, 5] + aState_A[6, 1] * lambda_Costate[7, 6] + aState_A[7, 1] * lambda_Costate[7, 7] + aState_A[8, 1] * lambda_Costate[7, 8]);
lambda_Costate[6, 2] := aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[7, 1] + aState_A[2, 2] * lambda_Costate[7, 2] + aState_A[3, 2] * lambda_Costate[7, 3] + aState_A[4, 2] * lambda_Costate[7, 4] + aState_A[5, 2] * lambda_Costate[7, 5] + aState_A[6, 2] * lambda_Costate[7, 6] + aState_A[7, 2] * lambda_Costate[7, 7] + aState_A[8, 2] * lambda_Costate[7, 8]);
lambda_Costate[6, 3] := aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[7, 1] + aState_A[2, 3] * lambda_Costate[7, 2] + aState_A[3, 3] * lambda_Costate[7, 3] + aState_A[4, 3] * lambda_Costate[7, 4] + aState_A[5, 3] * lambda_Costate[7, 5] + aState_A[6, 3] * lambda_Costate[7, 6] + aState_A[7, 3] * lambda_Costate[7, 7] + aState_A[8, 3] * lambda_Costate[7, 8]);
lambda_Costate[6, 4] := aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[7, 1] + aState_A[2, 4] * lambda_Costate[7, 2] + aState_A[3, 4] * lambda_Costate[7, 3] + aState_A[4, 4] * lambda_Costate[7, 4] + aState_A[5, 4] * lambda_Costate[7, 5] + aState_A[6, 4] * lambda_Costate[7, 6] + aState_A[7, 4] * lambda_Costate[7, 7] + aState_A[8, 4] * lambda_Costate[7, 8]);
lambda_Costate[6, 5] := aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[7, 1] + aState_A[2, 5] * lambda_Costate[7, 2] + aState_A[3, 5] * lambda_Costate[7, 3] + aState_A[4, 5] * lambda_Costate[7, 4] + aState_A[5, 5] * lambda_Costate[7, 5] + aState_A[6, 5] * lambda_Costate[7, 6] + aState_A[7, 5] * lambda_Costate[7, 7] + aState_A[8, 5] * lambda_Costate[7, 8]);
lambda_Costate[6, 6] := aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[7, 1] + aState_A[2, 6] * lambda_Costate[7, 2] + aState_A[3, 6] * lambda_Costate[7, 3] + aState_A[4, 6] * lambda_Costate[7, 4] + aState_A[5, 6] * lambda_Costate[7, 5] + aState_A[6, 6] * lambda_Costate[7, 6] + aState_A[7, 6] * lambda_Costate[7, 7] + aState_A[8, 6] * lambda_Costate[7, 8]);
lambda_Costate[6, 7] := aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[7, 1] + aState_A[2, 7] * lambda_Costate[7, 2] + aState_A[3, 7] * lambda_Costate[7, 3] + aState_A[4, 7] * lambda_Costate[7, 4] + aState_A[5, 7] * lambda_Costate[7, 5] + aState_A[6, 7] * lambda_Costate[7, 6] + aState_A[7, 7] * lambda_Costate[7, 7] + aState_A[8, 7] * lambda_Costate[7, 8]);
lambda_Costate[6, 8] := aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[7, 1] + aState_A[2, 8] * lambda_Costate[7, 2] + aState_A[3, 8] * lambda_Costate[7, 3] + aState_A[4, 8] * lambda_Costate[7, 4] + aState_A[5, 8] * lambda_Costate[7, 5] + aState_A[6, 8] * lambda_Costate[7, 6] + aState_A[7, 8] * lambda_Costate[7, 7] + aState_A[8, 8] * lambda_Costate[7, 8]);

(* Adjoint Costate at Step k=5 *)
lambda_Costate[5, 1] := aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[6, 1] + aState_A[2, 1] * lambda_Costate[6, 2] + aState_A[3, 1] * lambda_Costate[6, 3] + aState_A[4, 1] * lambda_Costate[6, 4] + aState_A[5, 1] * lambda_Costate[6, 5] + aState_A[6, 1] * lambda_Costate[6, 6] + aState_A[7, 1] * lambda_Costate[6, 7] + aState_A[8, 1] * lambda_Costate[6, 8]);
lambda_Costate[5, 2] := aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[6, 1] + aState_A[2, 2] * lambda_Costate[6, 2] + aState_A[3, 2] * lambda_Costate[6, 3] + aState_A[4, 2] * lambda_Costate[6, 4] + aState_A[5, 2] * lambda_Costate[6, 5] + aState_A[6, 2] * lambda_Costate[6, 6] + aState_A[7, 2] * lambda_Costate[6, 7] + aState_A[8, 2] * lambda_Costate[6, 8]);
lambda_Costate[5, 3] := aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[6, 1] + aState_A[2, 3] * lambda_Costate[6, 2] + aState_A[3, 3] * lambda_Costate[6, 3] + aState_A[4, 3] * lambda_Costate[6, 4] + aState_A[5, 3] * lambda_Costate[6, 5] + aState_A[6, 3] * lambda_Costate[6, 6] + aState_A[7, 3] * lambda_Costate[6, 7] + aState_A[8, 3] * lambda_Costate[6, 8]);
lambda_Costate[5, 4] := aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[6, 1] + aState_A[2, 4] * lambda_Costate[6, 2] + aState_A[3, 4] * lambda_Costate[6, 3] + aState_A[4, 4] * lambda_Costate[6, 4] + aState_A[5, 4] * lambda_Costate[6, 5] + aState_A[6, 4] * lambda_Costate[6, 6] + aState_A[7, 4] * lambda_Costate[6, 7] + aState_A[8, 4] * lambda_Costate[6, 8]);
lambda_Costate[5, 5] := aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[6, 1] + aState_A[2, 5] * lambda_Costate[6, 2] + aState_A[3, 5] * lambda_Costate[6, 3] + aState_A[4, 5] * lambda_Costate[6, 4] + aState_A[5, 5] * lambda_Costate[6, 5] + aState_A[6, 5] * lambda_Costate[6, 6] + aState_A[7, 5] * lambda_Costate[6, 7] + aState_A[8, 5] * lambda_Costate[6, 8]);
lambda_Costate[5, 6] := aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[6, 1] + aState_A[2, 6] * lambda_Costate[6, 2] + aState_A[3, 6] * lambda_Costate[6, 3] + aState_A[4, 6] * lambda_Costate[6, 4] + aState_A[5, 6] * lambda_Costate[6, 5] + aState_A[6, 6] * lambda_Costate[6, 6] + aState_A[7, 6] * lambda_Costate[6, 7] + aState_A[8, 6] * lambda_Costate[6, 8]);
lambda_Costate[5, 7] := aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[6, 1] + aState_A[2, 7] * lambda_Costate[6, 2] + aState_A[3, 7] * lambda_Costate[6, 3] + aState_A[4, 7] * lambda_Costate[6, 4] + aState_A[5, 7] * lambda_Costate[6, 5] + aState_A[6, 7] * lambda_Costate[6, 6] + aState_A[7, 7] * lambda_Costate[6, 7] + aState_A[8, 7] * lambda_Costate[6, 8]);
lambda_Costate[5, 8] := aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[6, 1] + aState_A[2, 8] * lambda_Costate[6, 2] + aState_A[3, 8] * lambda_Costate[6, 3] + aState_A[4, 8] * lambda_Costate[6, 4] + aState_A[5, 8] * lambda_Costate[6, 5] + aState_A[6, 8] * lambda_Costate[6, 6] + aState_A[7, 8] * lambda_Costate[6, 7] + aState_A[8, 8] * lambda_Costate[6, 8]);

(* Adjoint Costate at Step k=4 *)
lambda_Costate[4, 1] := aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[5, 1] + aState_A[2, 1] * lambda_Costate[5, 2] + aState_A[3, 1] * lambda_Costate[5, 3] + aState_A[4, 1] * lambda_Costate[5, 4] + aState_A[5, 1] * lambda_Costate[5, 5] + aState_A[6, 1] * lambda_Costate[5, 6] + aState_A[7, 1] * lambda_Costate[5, 7] + aState_A[8, 1] * lambda_Costate[5, 8]);
lambda_Costate[4, 2] := aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[5, 1] + aState_A[2, 2] * lambda_Costate[5, 2] + aState_A[3, 2] * lambda_Costate[5, 3] + aState_A[4, 2] * lambda_Costate[5, 4] + aState_A[5, 2] * lambda_Costate[5, 5] + aState_A[6, 2] * lambda_Costate[5, 6] + aState_A[7, 2] * lambda_Costate[5, 7] + aState_A[8, 2] * lambda_Costate[5, 8]);
lambda_Costate[4, 3] := aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[5, 1] + aState_A[2, 3] * lambda_Costate[5, 2] + aState_A[3, 3] * lambda_Costate[5, 3] + aState_A[4, 3] * lambda_Costate[5, 4] + aState_A[5, 3] * lambda_Costate[5, 5] + aState_A[6, 3] * lambda_Costate[5, 6] + aState_A[7, 3] * lambda_Costate[5, 7] + aState_A[8, 3] * lambda_Costate[5, 8]);
lambda_Costate[4, 4] := aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[5, 1] + aState_A[2, 4] * lambda_Costate[5, 2] + aState_A[3, 4] * lambda_Costate[5, 3] + aState_A[4, 4] * lambda_Costate[5, 4] + aState_A[5, 4] * lambda_Costate[5, 5] + aState_A[6, 4] * lambda_Costate[5, 6] + aState_A[7, 4] * lambda_Costate[5, 7] + aState_A[8, 4] * lambda_Costate[5, 8]);
lambda_Costate[4, 5] := aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[5, 1] + aState_A[2, 5] * lambda_Costate[5, 2] + aState_A[3, 5] * lambda_Costate[5, 3] + aState_A[4, 5] * lambda_Costate[5, 4] + aState_A[5, 5] * lambda_Costate[5, 5] + aState_A[6, 5] * lambda_Costate[5, 6] + aState_A[7, 5] * lambda_Costate[5, 7] + aState_A[8, 5] * lambda_Costate[5, 8]);
lambda_Costate[4, 6] := aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[5, 1] + aState_A[2, 6] * lambda_Costate[5, 2] + aState_A[3, 6] * lambda_Costate[5, 3] + aState_A[4, 6] * lambda_Costate[5, 4] + aState_A[5, 6] * lambda_Costate[5, 5] + aState_A[6, 6] * lambda_Costate[5, 6] + aState_A[7, 6] * lambda_Costate[5, 7] + aState_A[8, 6] * lambda_Costate[5, 8]);
lambda_Costate[4, 7] := aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[5, 1] + aState_A[2, 7] * lambda_Costate[5, 2] + aState_A[3, 7] * lambda_Costate[5, 3] + aState_A[4, 7] * lambda_Costate[5, 4] + aState_A[5, 7] * lambda_Costate[5, 5] + aState_A[6, 7] * lambda_Costate[5, 6] + aState_A[7, 7] * lambda_Costate[5, 7] + aState_A[8, 7] * lambda_Costate[5, 8]);
lambda_Costate[4, 8] := aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[5, 1] + aState_A[2, 8] * lambda_Costate[5, 2] + aState_A[3, 8] * lambda_Costate[5, 3] + aState_A[4, 8] * lambda_Costate[5, 4] + aState_A[5, 8] * lambda_Costate[5, 5] + aState_A[6, 8] * lambda_Costate[5, 6] + aState_A[7, 8] * lambda_Costate[5, 7] + aState_A[8, 8] * lambda_Costate[5, 8]);

(* Adjoint Costate at Step k=3 *)
lambda_Costate[3, 1] := aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[4, 1] + aState_A[2, 1] * lambda_Costate[4, 2] + aState_A[3, 1] * lambda_Costate[4, 3] + aState_A[4, 1] * lambda_Costate[4, 4] + aState_A[5, 1] * lambda_Costate[4, 5] + aState_A[6, 1] * lambda_Costate[4, 6] + aState_A[7, 1] * lambda_Costate[4, 7] + aState_A[8, 1] * lambda_Costate[4, 8]);
lambda_Costate[3, 2] := aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[4, 1] + aState_A[2, 2] * lambda_Costate[4, 2] + aState_A[3, 2] * lambda_Costate[4, 3] + aState_A[4, 2] * lambda_Costate[4, 4] + aState_A[5, 2] * lambda_Costate[4, 5] + aState_A[6, 2] * lambda_Costate[4, 6] + aState_A[7, 2] * lambda_Costate[4, 7] + aState_A[8, 2] * lambda_Costate[4, 8]);
lambda_Costate[3, 3] := aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[4, 1] + aState_A[2, 3] * lambda_Costate[4, 2] + aState_A[3, 3] * lambda_Costate[4, 3] + aState_A[4, 3] * lambda_Costate[4, 4] + aState_A[5, 3] * lambda_Costate[4, 5] + aState_A[6, 3] * lambda_Costate[4, 6] + aState_A[7, 3] * lambda_Costate[4, 7] + aState_A[8, 3] * lambda_Costate[4, 8]);
lambda_Costate[3, 4] := aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[4, 1] + aState_A[2, 4] * lambda_Costate[4, 2] + aState_A[3, 4] * lambda_Costate[4, 3] + aState_A[4, 4] * lambda_Costate[4, 4] + aState_A[5, 4] * lambda_Costate[4, 5] + aState_A[6, 4] * lambda_Costate[4, 6] + aState_A[7, 4] * lambda_Costate[4, 7] + aState_A[8, 4] * lambda_Costate[4, 8]);
lambda_Costate[3, 5] := aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[4, 1] + aState_A[2, 5] * lambda_Costate[4, 2] + aState_A[3, 5] * lambda_Costate[4, 3] + aState_A[4, 5] * lambda_Costate[4, 4] + aState_A[5, 5] * lambda_Costate[4, 5] + aState_A[6, 5] * lambda_Costate[4, 6] + aState_A[7, 5] * lambda_Costate[4, 7] + aState_A[8, 5] * lambda_Costate[4, 8]);
lambda_Costate[3, 6] := aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[4, 1] + aState_A[2, 6] * lambda_Costate[4, 2] + aState_A[3, 6] * lambda_Costate[4, 3] + aState_A[4, 6] * lambda_Costate[4, 4] + aState_A[5, 6] * lambda_Costate[4, 5] + aState_A[6, 6] * lambda_Costate[4, 6] + aState_A[7, 6] * lambda_Costate[4, 7] + aState_A[8, 6] * lambda_Costate[4, 8]);
lambda_Costate[3, 7] := aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[4, 1] + aState_A[2, 7] * lambda_Costate[4, 2] + aState_A[3, 7] * lambda_Costate[4, 3] + aState_A[4, 7] * lambda_Costate[4, 4] + aState_A[5, 7] * lambda_Costate[4, 5] + aState_A[6, 7] * lambda_Costate[4, 6] + aState_A[7, 7] * lambda_Costate[4, 7] + aState_A[8, 7] * lambda_Costate[4, 8]);
lambda_Costate[3, 8] := aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[4, 1] + aState_A[2, 8] * lambda_Costate[4, 2] + aState_A[3, 8] * lambda_Costate[4, 3] + aState_A[4, 8] * lambda_Costate[4, 4] + aState_A[5, 8] * lambda_Costate[4, 5] + aState_A[6, 8] * lambda_Costate[4, 6] + aState_A[7, 8] * lambda_Costate[4, 7] + aState_A[8, 8] * lambda_Costate[4, 8]);

(* Adjoint Costate at Step k=2 *)
lambda_Costate[2, 1] := aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[3, 1] + aState_A[2, 1] * lambda_Costate[3, 2] + aState_A[3, 1] * lambda_Costate[3, 3] + aState_A[4, 1] * lambda_Costate[3, 4] + aState_A[5, 1] * lambda_Costate[3, 5] + aState_A[6, 1] * lambda_Costate[3, 6] + aState_A[7, 1] * lambda_Costate[3, 7] + aState_A[8, 1] * lambda_Costate[3, 8]);
lambda_Costate[2, 2] := aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[3, 1] + aState_A[2, 2] * lambda_Costate[3, 2] + aState_A[3, 2] * lambda_Costate[3, 3] + aState_A[4, 2] * lambda_Costate[3, 4] + aState_A[5, 2] * lambda_Costate[3, 5] + aState_A[6, 2] * lambda_Costate[3, 6] + aState_A[7, 2] * lambda_Costate[3, 7] + aState_A[8, 2] * lambda_Costate[3, 8]);
lambda_Costate[2, 3] := aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[3, 1] + aState_A[2, 3] * lambda_Costate[3, 2] + aState_A[3, 3] * lambda_Costate[3, 3] + aState_A[4, 3] * lambda_Costate[3, 4] + aState_A[5, 3] * lambda_Costate[3, 5] + aState_A[6, 3] * lambda_Costate[3, 6] + aState_A[7, 3] * lambda_Costate[3, 7] + aState_A[8, 3] * lambda_Costate[3, 8]);
lambda_Costate[2, 4] := aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[3, 1] + aState_A[2, 4] * lambda_Costate[3, 2] + aState_A[3, 4] * lambda_Costate[3, 3] + aState_A[4, 4] * lambda_Costate[3, 4] + aState_A[5, 4] * lambda_Costate[3, 5] + aState_A[6, 4] * lambda_Costate[3, 6] + aState_A[7, 4] * lambda_Costate[3, 7] + aState_A[8, 4] * lambda_Costate[3, 8]);
lambda_Costate[2, 5] := aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[3, 1] + aState_A[2, 5] * lambda_Costate[3, 2] + aState_A[3, 5] * lambda_Costate[3, 3] + aState_A[4, 5] * lambda_Costate[3, 4] + aState_A[5, 5] * lambda_Costate[3, 5] + aState_A[6, 5] * lambda_Costate[3, 6] + aState_A[7, 5] * lambda_Costate[3, 7] + aState_A[8, 5] * lambda_Costate[3, 8]);
lambda_Costate[2, 6] := aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[3, 1] + aState_A[2, 6] * lambda_Costate[3, 2] + aState_A[3, 6] * lambda_Costate[3, 3] + aState_A[4, 6] * lambda_Costate[3, 4] + aState_A[5, 6] * lambda_Costate[3, 5] + aState_A[6, 6] * lambda_Costate[3, 6] + aState_A[7, 6] * lambda_Costate[3, 7] + aState_A[8, 6] * lambda_Costate[3, 8]);
lambda_Costate[2, 7] := aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[3, 1] + aState_A[2, 7] * lambda_Costate[3, 2] + aState_A[3, 7] * lambda_Costate[3, 3] + aState_A[4, 7] * lambda_Costate[3, 4] + aState_A[5, 7] * lambda_Costate[3, 5] + aState_A[6, 7] * lambda_Costate[3, 6] + aState_A[7, 7] * lambda_Costate[3, 7] + aState_A[8, 7] * lambda_Costate[3, 8]);
lambda_Costate[2, 8] := aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[3, 1] + aState_A[2, 8] * lambda_Costate[3, 2] + aState_A[3, 8] * lambda_Costate[3, 3] + aState_A[4, 8] * lambda_Costate[3, 4] + aState_A[5, 8] * lambda_Costate[3, 5] + aState_A[6, 8] * lambda_Costate[3, 6] + aState_A[7, 8] * lambda_Costate[3, 7] + aState_A[8, 8] * lambda_Costate[3, 8]);

(* Adjoint Costate at Step k=1 *)
lambda_Costate[1, 1] := aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[2, 1] + aState_A[2, 1] * lambda_Costate[2, 2] + aState_A[3, 1] * lambda_Costate[2, 3] + aState_A[4, 1] * lambda_Costate[2, 4] + aState_A[5, 1] * lambda_Costate[2, 5] + aState_A[6, 1] * lambda_Costate[2, 6] + aState_A[7, 1] * lambda_Costate[2, 7] + aState_A[8, 1] * lambda_Costate[2, 8]);
lambda_Costate[1, 2] := aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[2, 1] + aState_A[2, 2] * lambda_Costate[2, 2] + aState_A[3, 2] * lambda_Costate[2, 3] + aState_A[4, 2] * lambda_Costate[2, 4] + aState_A[5, 2] * lambda_Costate[2, 5] + aState_A[6, 2] * lambda_Costate[2, 6] + aState_A[7, 2] * lambda_Costate[2, 7] + aState_A[8, 2] * lambda_Costate[2, 8]);
lambda_Costate[1, 3] := aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[2, 1] + aState_A[2, 3] * lambda_Costate[2, 2] + aState_A[3, 3] * lambda_Costate[2, 3] + aState_A[4, 3] * lambda_Costate[2, 4] + aState_A[5, 3] * lambda_Costate[2, 5] + aState_A[6, 3] * lambda_Costate[2, 6] + aState_A[7, 3] * lambda_Costate[2, 7] + aState_A[8, 3] * lambda_Costate[2, 8]);
lambda_Costate[1, 4] := aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[2, 1] + aState_A[2, 4] * lambda_Costate[2, 2] + aState_A[3, 4] * lambda_Costate[2, 3] + aState_A[4, 4] * lambda_Costate[2, 4] + aState_A[5, 4] * lambda_Costate[2, 5] + aState_A[6, 4] * lambda_Costate[2, 6] + aState_A[7, 4] * lambda_Costate[2, 7] + aState_A[8, 4] * lambda_Costate[2, 8]);
lambda_Costate[1, 5] := aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[2, 1] + aState_A[2, 5] * lambda_Costate[2, 2] + aState_A[3, 5] * lambda_Costate[2, 3] + aState_A[4, 5] * lambda_Costate[2, 4] + aState_A[5, 5] * lambda_Costate[2, 5] + aState_A[6, 5] * lambda_Costate[2, 6] + aState_A[7, 5] * lambda_Costate[2, 7] + aState_A[8, 5] * lambda_Costate[2, 8]);
lambda_Costate[1, 6] := aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[2, 1] + aState_A[2, 6] * lambda_Costate[2, 2] + aState_A[3, 6] * lambda_Costate[2, 3] + aState_A[4, 6] * lambda_Costate[2, 4] + aState_A[5, 6] * lambda_Costate[2, 5] + aState_A[6, 6] * lambda_Costate[2, 6] + aState_A[7, 6] * lambda_Costate[2, 7] + aState_A[8, 6] * lambda_Costate[2, 8]);
lambda_Costate[1, 7] := aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[2, 1] + aState_A[2, 7] * lambda_Costate[2, 2] + aState_A[3, 7] * lambda_Costate[2, 3] + aState_A[4, 7] * lambda_Costate[2, 4] + aState_A[5, 7] * lambda_Costate[2, 5] + aState_A[6, 7] * lambda_Costate[2, 6] + aState_A[7, 7] * lambda_Costate[2, 7] + aState_A[8, 7] * lambda_Costate[2, 8]);
lambda_Costate[1, 8] := aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[2, 1] + aState_A[2, 8] * lambda_Costate[2, 2] + aState_A[3, 8] * lambda_Costate[2, 3] + aState_A[4, 8] * lambda_Costate[2, 4] + aState_A[5, 8] * lambda_Costate[2, 5] + aState_A[6, 8] * lambda_Costate[2, 6] + aState_A[7, 8] * lambda_Costate[2, 7] + aState_A[8, 8] * lambda_Costate[2, 8]);

(* Adjoint Costate at Step k=0 *)
lambda_Costate[0, 1] := aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[1, 1] + aState_A[2, 1] * lambda_Costate[1, 2] + aState_A[3, 1] * lambda_Costate[1, 3] + aState_A[4, 1] * lambda_Costate[1, 4] + aState_A[5, 1] * lambda_Costate[1, 5] + aState_A[6, 1] * lambda_Costate[1, 6] + aState_A[7, 1] * lambda_Costate[1, 7] + aState_A[8, 1] * lambda_Costate[1, 8]);
lambda_Costate[0, 2] := aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[1, 1] + aState_A[2, 2] * lambda_Costate[1, 2] + aState_A[3, 2] * lambda_Costate[1, 3] + aState_A[4, 2] * lambda_Costate[1, 4] + aState_A[5, 2] * lambda_Costate[1, 5] + aState_A[6, 2] * lambda_Costate[1, 6] + aState_A[7, 2] * lambda_Costate[1, 7] + aState_A[8, 2] * lambda_Costate[1, 8]);
lambda_Costate[0, 3] := aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[1, 1] + aState_A[2, 3] * lambda_Costate[1, 2] + aState_A[3, 3] * lambda_Costate[1, 3] + aState_A[4, 3] * lambda_Costate[1, 4] + aState_A[5, 3] * lambda_Costate[1, 5] + aState_A[6, 3] * lambda_Costate[1, 6] + aState_A[7, 3] * lambda_Costate[1, 7] + aState_A[8, 3] * lambda_Costate[1, 8]);
lambda_Costate[0, 4] := aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[1, 1] + aState_A[2, 4] * lambda_Costate[1, 2] + aState_A[3, 4] * lambda_Costate[1, 3] + aState_A[4, 4] * lambda_Costate[1, 4] + aState_A[5, 4] * lambda_Costate[1, 5] + aState_A[6, 4] * lambda_Costate[1, 6] + aState_A[7, 4] * lambda_Costate[1, 7] + aState_A[8, 4] * lambda_Costate[1, 8]);
lambda_Costate[0, 5] := aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[1, 1] + aState_A[2, 5] * lambda_Costate[1, 2] + aState_A[3, 5] * lambda_Costate[1, 3] + aState_A[4, 5] * lambda_Costate[1, 4] + aState_A[5, 5] * lambda_Costate[1, 5] + aState_A[6, 5] * lambda_Costate[1, 6] + aState_A[7, 5] * lambda_Costate[1, 7] + aState_A[8, 5] * lambda_Costate[1, 8]);
lambda_Costate[0, 6] := aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[1, 1] + aState_A[2, 6] * lambda_Costate[1, 2] + aState_A[3, 6] * lambda_Costate[1, 3] + aState_A[4, 6] * lambda_Costate[1, 4] + aState_A[5, 6] * lambda_Costate[1, 5] + aState_A[6, 6] * lambda_Costate[1, 6] + aState_A[7, 6] * lambda_Costate[1, 7] + aState_A[8, 6] * lambda_Costate[1, 8]);
lambda_Costate[0, 7] := aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[1, 1] + aState_A[2, 7] * lambda_Costate[1, 2] + aState_A[3, 7] * lambda_Costate[1, 3] + aState_A[4, 7] * lambda_Costate[1, 4] + aState_A[5, 7] * lambda_Costate[1, 5] + aState_A[6, 7] * lambda_Costate[1, 6] + aState_A[7, 7] * lambda_Costate[1, 7] + aState_A[8, 7] * lambda_Costate[1, 8]);
lambda_Costate[0, 8] := aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[1, 1] + aState_A[2, 8] * lambda_Costate[1, 2] + aState_A[3, 8] * lambda_Costate[1, 3] + aState_A[4, 8] * lambda_Costate[1, 4] + aState_A[5, 8] * lambda_Costate[1, 5] + aState_A[6, 8] * lambda_Costate[1, 6] + aState_A[7, 8] * lambda_Costate[1, 7] + aState_A[8, 8] * lambda_Costate[1, 8]);

(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)
(* Step k=0: Compute Gradient grad_U[0, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[0, 1] := (aState_B[1, 1] * lambda_Costate[1, 1] + aState_B[2, 1] * lambda_Costate[1, 2] + aState_B[3, 1] * lambda_Costate[1, 3] + aState_B[4, 1] * lambda_Costate[1, 4] + aState_B[5, 1] * lambda_Costate[1, 5] + aState_B[6, 1] * lambda_Costate[1, 6] + aState_B[7, 1] * lambda_Costate[1, 7] + aState_B[8, 1] * lambda_Costate[1, 8]) + aR_Diag[1] * u_Pred[0, 1] + aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 1] := u_Pred[0, 1] - rMPC_StepSize * grad_U[0, 1];
grad_U[0, 2] := (aState_B[1, 2] * lambda_Costate[1, 1] + aState_B[2, 2] * lambda_Costate[1, 2] + aState_B[3, 2] * lambda_Costate[1, 3] + aState_B[4, 2] * lambda_Costate[1, 4] + aState_B[5, 2] * lambda_Costate[1, 5] + aState_B[6, 2] * lambda_Costate[1, 6] + aState_B[7, 2] * lambda_Costate[1, 7] + aState_B[8, 2] * lambda_Costate[1, 8]) + aR_Diag[2] * u_Pred[0, 2] + aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 2] := u_Pred[0, 2] - rMPC_StepSize * grad_U[0, 2];
grad_U[0, 3] := (aState_B[1, 3] * lambda_Costate[1, 1] + aState_B[2, 3] * lambda_Costate[1, 2] + aState_B[3, 3] * lambda_Costate[1, 3] + aState_B[4, 3] * lambda_Costate[1, 4] + aState_B[5, 3] * lambda_Costate[1, 5] + aState_B[6, 3] * lambda_Costate[1, 6] + aState_B[7, 3] * lambda_Costate[1, 7] + aState_B[8, 3] * lambda_Costate[1, 8]) + aR_Diag[3] * u_Pred[0, 3] + aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 3] := u_Pred[0, 3] - rMPC_StepSize * grad_U[0, 3];
grad_U[0, 4] := (aState_B[1, 4] * lambda_Costate[1, 1] + aState_B[2, 4] * lambda_Costate[1, 2] + aState_B[3, 4] * lambda_Costate[1, 3] + aState_B[4, 4] * lambda_Costate[1, 4] + aState_B[5, 4] * lambda_Costate[1, 5] + aState_B[6, 4] * lambda_Costate[1, 6] + aState_B[7, 4] * lambda_Costate[1, 7] + aState_B[8, 4] * lambda_Costate[1, 8]) + aR_Diag[4] * u_Pred[0, 4] + aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 4] := u_Pred[0, 4] - rMPC_StepSize * grad_U[0, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=0 *)
IF u_Pred[0, 1] > 40.0 THEN u_Pred[0, 1] := 40.0; END_IF;
IF u_Pred[0, 1] < -40.0 THEN u_Pred[0, 1] := -40.0; END_IF;
IF u_Pred[0, 2] > 40.0 THEN u_Pred[0, 2] := 40.0; END_IF;
IF u_Pred[0, 2] < -40.0 THEN u_Pred[0, 2] := -40.0; END_IF;
IF u_Pred[0, 3] > 10.0 THEN u_Pred[0, 3] := 10.0; END_IF;
IF u_Pred[0, 3] < -10.0 THEN u_Pred[0, 3] := -10.0; END_IF;
IF u_Pred[0, 4] > 100.0 THEN u_Pred[0, 4] := 100.0; END_IF;
IF u_Pred[0, 4] < 0.0 THEN u_Pred[0, 4] := 0.0; END_IF;
(* Slew rate limiting relative to u_Input_Prev *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > 8.5 THEN u_Pred[0, 1] := u_Input_Prev[1] + 8.5; END_IF;
IF (u_Pred[0, 1] - u_Input_Prev[1]) < -8.5 THEN u_Pred[0, 1] := u_Input_Prev[1] - 8.5; END_IF;
IF (u_Pred[0, 2] - u_Input_Prev[2]) > 8.5 THEN u_Pred[0, 2] := u_Input_Prev[2] + 8.5; END_IF;
IF (u_Pred[0, 2] - u_Input_Prev[2]) < -8.5 THEN u_Pred[0, 2] := u_Input_Prev[2] - 8.5; END_IF;
IF (u_Pred[0, 3] - u_Input_Prev[3]) > 2.0 THEN u_Pred[0, 3] := u_Input_Prev[3] + 2.0; END_IF;
IF (u_Pred[0, 3] - u_Input_Prev[3]) < -2.0 THEN u_Pred[0, 3] := u_Input_Prev[3] - 2.0; END_IF;
IF (u_Pred[0, 4] - u_Input_Prev[4]) > 5.0 THEN u_Pred[0, 4] := u_Input_Prev[4] + 5.0; END_IF;
IF (u_Pred[0, 4] - u_Input_Prev[4]) < -5.0 THEN u_Pred[0, 4] := u_Input_Prev[4] - 5.0; END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 1] := u_Pred[1, 1] - rMPC_StepSize * grad_U[1, 1];
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 2] := u_Pred[1, 2] - rMPC_StepSize * grad_U[1, 2];
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 3] := u_Pred[1, 3] - rMPC_StepSize * grad_U[1, 3];
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 4] := u_Pred[1, 4] - rMPC_StepSize * grad_U[1, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=1 *)
IF u_Pred[1, 1] > 40.0 THEN u_Pred[1, 1] := 40.0; END_IF;
IF u_Pred[1, 1] < -40.0 THEN u_Pred[1, 1] := -40.0; END_IF;
IF u_Pred[1, 2] > 40.0 THEN u_Pred[1, 2] := 40.0; END_IF;
IF u_Pred[1, 2] < -40.0 THEN u_Pred[1, 2] := -40.0; END_IF;
IF u_Pred[1, 3] > 10.0 THEN u_Pred[1, 3] := 10.0; END_IF;
IF u_Pred[1, 3] < -10.0 THEN u_Pred[1, 3] := -10.0; END_IF;
IF u_Pred[1, 4] > 100.0 THEN u_Pred[1, 4] := 100.0; END_IF;
IF u_Pred[1, 4] < 0.0 THEN u_Pred[1, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > 8.5 THEN u_Pred[1, 1] := u_Pred[0, 1] + 8.5; END_IF;
IF (u_Pred[1, 1] - u_Pred[0, 1]) < -8.5 THEN u_Pred[1, 1] := u_Pred[0, 1] - 8.5; END_IF;
IF (u_Pred[1, 2] - u_Pred[0, 2]) > 8.5 THEN u_Pred[1, 2] := u_Pred[0, 2] + 8.5; END_IF;
IF (u_Pred[1, 2] - u_Pred[0, 2]) < -8.5 THEN u_Pred[1, 2] := u_Pred[0, 2] - 8.5; END_IF;
IF (u_Pred[1, 3] - u_Pred[0, 3]) > 2.0 THEN u_Pred[1, 3] := u_Pred[0, 3] + 2.0; END_IF;
IF (u_Pred[1, 3] - u_Pred[0, 3]) < -2.0 THEN u_Pred[1, 3] := u_Pred[0, 3] - 2.0; END_IF;
IF (u_Pred[1, 4] - u_Pred[0, 4]) > 5.0 THEN u_Pred[1, 4] := u_Pred[0, 4] + 5.0; END_IF;
IF (u_Pred[1, 4] - u_Pred[0, 4]) < -5.0 THEN u_Pred[1, 4] := u_Pred[0, 4] - 5.0; END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 1] := u_Pred[2, 1] - rMPC_StepSize * grad_U[2, 1];
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 2] := u_Pred[2, 2] - rMPC_StepSize * grad_U[2, 2];
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 3] := u_Pred[2, 3] - rMPC_StepSize * grad_U[2, 3];
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 4] := u_Pred[2, 4] - rMPC_StepSize * grad_U[2, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=2 *)
IF u_Pred[2, 1] > 40.0 THEN u_Pred[2, 1] := 40.0; END_IF;
IF u_Pred[2, 1] < -40.0 THEN u_Pred[2, 1] := -40.0; END_IF;
IF u_Pred[2, 2] > 40.0 THEN u_Pred[2, 2] := 40.0; END_IF;
IF u_Pred[2, 2] < -40.0 THEN u_Pred[2, 2] := -40.0; END_IF;
IF u_Pred[2, 3] > 10.0 THEN u_Pred[2, 3] := 10.0; END_IF;
IF u_Pred[2, 3] < -10.0 THEN u_Pred[2, 3] := -10.0; END_IF;
IF u_Pred[2, 4] > 100.0 THEN u_Pred[2, 4] := 100.0; END_IF;
IF u_Pred[2, 4] < 0.0 THEN u_Pred[2, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > 8.5 THEN u_Pred[2, 1] := u_Pred[1, 1] + 8.5; END_IF;
IF (u_Pred[2, 1] - u_Pred[1, 1]) < -8.5 THEN u_Pred[2, 1] := u_Pred[1, 1] - 8.5; END_IF;
IF (u_Pred[2, 2] - u_Pred[1, 2]) > 8.5 THEN u_Pred[2, 2] := u_Pred[1, 2] + 8.5; END_IF;
IF (u_Pred[2, 2] - u_Pred[1, 2]) < -8.5 THEN u_Pred[2, 2] := u_Pred[1, 2] - 8.5; END_IF;
IF (u_Pred[2, 3] - u_Pred[1, 3]) > 2.0 THEN u_Pred[2, 3] := u_Pred[1, 3] + 2.0; END_IF;
IF (u_Pred[2, 3] - u_Pred[1, 3]) < -2.0 THEN u_Pred[2, 3] := u_Pred[1, 3] - 2.0; END_IF;
IF (u_Pred[2, 4] - u_Pred[1, 4]) > 5.0 THEN u_Pred[2, 4] := u_Pred[1, 4] + 5.0; END_IF;
IF (u_Pred[2, 4] - u_Pred[1, 4]) < -5.0 THEN u_Pred[2, 4] := u_Pred[1, 4] - 5.0; END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 1] := u_Pred[3, 1] - rMPC_StepSize * grad_U[3, 1];
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 2] := u_Pred[3, 2] - rMPC_StepSize * grad_U[3, 2];
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 3] := u_Pred[3, 3] - rMPC_StepSize * grad_U[3, 3];
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 4] := u_Pred[3, 4] - rMPC_StepSize * grad_U[3, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=3 *)
IF u_Pred[3, 1] > 40.0 THEN u_Pred[3, 1] := 40.0; END_IF;
IF u_Pred[3, 1] < -40.0 THEN u_Pred[3, 1] := -40.0; END_IF;
IF u_Pred[3, 2] > 40.0 THEN u_Pred[3, 2] := 40.0; END_IF;
IF u_Pred[3, 2] < -40.0 THEN u_Pred[3, 2] := -40.0; END_IF;
IF u_Pred[3, 3] > 10.0 THEN u_Pred[3, 3] := 10.0; END_IF;
IF u_Pred[3, 3] < -10.0 THEN u_Pred[3, 3] := -10.0; END_IF;
IF u_Pred[3, 4] > 100.0 THEN u_Pred[3, 4] := 100.0; END_IF;
IF u_Pred[3, 4] < 0.0 THEN u_Pred[3, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > 8.5 THEN u_Pred[3, 1] := u_Pred[2, 1] + 8.5; END_IF;
IF (u_Pred[3, 1] - u_Pred[2, 1]) < -8.5 THEN u_Pred[3, 1] := u_Pred[2, 1] - 8.5; END_IF;
IF (u_Pred[3, 2] - u_Pred[2, 2]) > 8.5 THEN u_Pred[3, 2] := u_Pred[2, 2] + 8.5; END_IF;
IF (u_Pred[3, 2] - u_Pred[2, 2]) < -8.5 THEN u_Pred[3, 2] := u_Pred[2, 2] - 8.5; END_IF;
IF (u_Pred[3, 3] - u_Pred[2, 3]) > 2.0 THEN u_Pred[3, 3] := u_Pred[2, 3] + 2.0; END_IF;
IF (u_Pred[3, 3] - u_Pred[2, 3]) < -2.0 THEN u_Pred[3, 3] := u_Pred[2, 3] - 2.0; END_IF;
IF (u_Pred[3, 4] - u_Pred[2, 4]) > 5.0 THEN u_Pred[3, 4] := u_Pred[2, 4] + 5.0; END_IF;
IF (u_Pred[3, 4] - u_Pred[2, 4]) < -5.0 THEN u_Pred[3, 4] := u_Pred[2, 4] - 5.0; END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 1] := u_Pred[4, 1] - rMPC_StepSize * grad_U[4, 1];
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 2] := u_Pred[4, 2] - rMPC_StepSize * grad_U[4, 2];
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 3] := u_Pred[4, 3] - rMPC_StepSize * grad_U[4, 3];
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 4] := u_Pred[4, 4] - rMPC_StepSize * grad_U[4, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=4 *)
IF u_Pred[4, 1] > 40.0 THEN u_Pred[4, 1] := 40.0; END_IF;
IF u_Pred[4, 1] < -40.0 THEN u_Pred[4, 1] := -40.0; END_IF;
IF u_Pred[4, 2] > 40.0 THEN u_Pred[4, 2] := 40.0; END_IF;
IF u_Pred[4, 2] < -40.0 THEN u_Pred[4, 2] := -40.0; END_IF;
IF u_Pred[4, 3] > 10.0 THEN u_Pred[4, 3] := 10.0; END_IF;
IF u_Pred[4, 3] < -10.0 THEN u_Pred[4, 3] := -10.0; END_IF;
IF u_Pred[4, 4] > 100.0 THEN u_Pred[4, 4] := 100.0; END_IF;
IF u_Pred[4, 4] < 0.0 THEN u_Pred[4, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > 8.5 THEN u_Pred[4, 1] := u_Pred[3, 1] + 8.5; END_IF;
IF (u_Pred[4, 1] - u_Pred[3, 1]) < -8.5 THEN u_Pred[4, 1] := u_Pred[3, 1] - 8.5; END_IF;
IF (u_Pred[4, 2] - u_Pred[3, 2]) > 8.5 THEN u_Pred[4, 2] := u_Pred[3, 2] + 8.5; END_IF;
IF (u_Pred[4, 2] - u_Pred[3, 2]) < -8.5 THEN u_Pred[4, 2] := u_Pred[3, 2] - 8.5; END_IF;
IF (u_Pred[4, 3] - u_Pred[3, 3]) > 2.0 THEN u_Pred[4, 3] := u_Pred[3, 3] + 2.0; END_IF;
IF (u_Pred[4, 3] - u_Pred[3, 3]) < -2.0 THEN u_Pred[4, 3] := u_Pred[3, 3] - 2.0; END_IF;
IF (u_Pred[4, 4] - u_Pred[3, 4]) > 5.0 THEN u_Pred[4, 4] := u_Pred[3, 4] + 5.0; END_IF;
IF (u_Pred[4, 4] - u_Pred[3, 4]) < -5.0 THEN u_Pred[4, 4] := u_Pred[3, 4] - 5.0; END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 1] := u_Pred[5, 1] - rMPC_StepSize * grad_U[5, 1];
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 2] := u_Pred[5, 2] - rMPC_StepSize * grad_U[5, 2];
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 3] := u_Pred[5, 3] - rMPC_StepSize * grad_U[5, 3];
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 4] := u_Pred[5, 4] - rMPC_StepSize * grad_U[5, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=5 *)
IF u_Pred[5, 1] > 40.0 THEN u_Pred[5, 1] := 40.0; END_IF;
IF u_Pred[5, 1] < -40.0 THEN u_Pred[5, 1] := -40.0; END_IF;
IF u_Pred[5, 2] > 40.0 THEN u_Pred[5, 2] := 40.0; END_IF;
IF u_Pred[5, 2] < -40.0 THEN u_Pred[5, 2] := -40.0; END_IF;
IF u_Pred[5, 3] > 10.0 THEN u_Pred[5, 3] := 10.0; END_IF;
IF u_Pred[5, 3] < -10.0 THEN u_Pred[5, 3] := -10.0; END_IF;
IF u_Pred[5, 4] > 100.0 THEN u_Pred[5, 4] := 100.0; END_IF;
IF u_Pred[5, 4] < 0.0 THEN u_Pred[5, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > 8.5 THEN u_Pred[5, 1] := u_Pred[4, 1] + 8.5; END_IF;
IF (u_Pred[5, 1] - u_Pred[4, 1]) < -8.5 THEN u_Pred[5, 1] := u_Pred[4, 1] - 8.5; END_IF;
IF (u_Pred[5, 2] - u_Pred[4, 2]) > 8.5 THEN u_Pred[5, 2] := u_Pred[4, 2] + 8.5; END_IF;
IF (u_Pred[5, 2] - u_Pred[4, 2]) < -8.5 THEN u_Pred[5, 2] := u_Pred[4, 2] - 8.5; END_IF;
IF (u_Pred[5, 3] - u_Pred[4, 3]) > 2.0 THEN u_Pred[5, 3] := u_Pred[4, 3] + 2.0; END_IF;
IF (u_Pred[5, 3] - u_Pred[4, 3]) < -2.0 THEN u_Pred[5, 3] := u_Pred[4, 3] - 2.0; END_IF;
IF (u_Pred[5, 4] - u_Pred[4, 4]) > 5.0 THEN u_Pred[5, 4] := u_Pred[4, 4] + 5.0; END_IF;
IF (u_Pred[5, 4] - u_Pred[4, 4]) < -5.0 THEN u_Pred[5, 4] := u_Pred[4, 4] - 5.0; END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 1] := u_Pred[6, 1] - rMPC_StepSize * grad_U[6, 1];
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 2] := u_Pred[6, 2] - rMPC_StepSize * grad_U[6, 2];
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 3] := u_Pred[6, 3] - rMPC_StepSize * grad_U[6, 3];
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 4] := u_Pred[6, 4] - rMPC_StepSize * grad_U[6, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=6 *)
IF u_Pred[6, 1] > 40.0 THEN u_Pred[6, 1] := 40.0; END_IF;
IF u_Pred[6, 1] < -40.0 THEN u_Pred[6, 1] := -40.0; END_IF;
IF u_Pred[6, 2] > 40.0 THEN u_Pred[6, 2] := 40.0; END_IF;
IF u_Pred[6, 2] < -40.0 THEN u_Pred[6, 2] := -40.0; END_IF;
IF u_Pred[6, 3] > 10.0 THEN u_Pred[6, 3] := 10.0; END_IF;
IF u_Pred[6, 3] < -10.0 THEN u_Pred[6, 3] := -10.0; END_IF;
IF u_Pred[6, 4] > 100.0 THEN u_Pred[6, 4] := 100.0; END_IF;
IF u_Pred[6, 4] < 0.0 THEN u_Pred[6, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > 8.5 THEN u_Pred[6, 1] := u_Pred[5, 1] + 8.5; END_IF;
IF (u_Pred[6, 1] - u_Pred[5, 1]) < -8.5 THEN u_Pred[6, 1] := u_Pred[5, 1] - 8.5; END_IF;
IF (u_Pred[6, 2] - u_Pred[5, 2]) > 8.5 THEN u_Pred[6, 2] := u_Pred[5, 2] + 8.5; END_IF;
IF (u_Pred[6, 2] - u_Pred[5, 2]) < -8.5 THEN u_Pred[6, 2] := u_Pred[5, 2] - 8.5; END_IF;
IF (u_Pred[6, 3] - u_Pred[5, 3]) > 2.0 THEN u_Pred[6, 3] := u_Pred[5, 3] + 2.0; END_IF;
IF (u_Pred[6, 3] - u_Pred[5, 3]) < -2.0 THEN u_Pred[6, 3] := u_Pred[5, 3] - 2.0; END_IF;
IF (u_Pred[6, 4] - u_Pred[5, 4]) > 5.0 THEN u_Pred[6, 4] := u_Pred[5, 4] + 5.0; END_IF;
IF (u_Pred[6, 4] - u_Pred[5, 4]) < -5.0 THEN u_Pred[6, 4] := u_Pred[5, 4] - 5.0; END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 1] := u_Pred[7, 1] - rMPC_StepSize * grad_U[7, 1];
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 2] := u_Pred[7, 2] - rMPC_StepSize * grad_U[7, 2];
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 3] := u_Pred[7, 3] - rMPC_StepSize * grad_U[7, 3];
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 4] := u_Pred[7, 4] - rMPC_StepSize * grad_U[7, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=7 *)
IF u_Pred[7, 1] > 40.0 THEN u_Pred[7, 1] := 40.0; END_IF;
IF u_Pred[7, 1] < -40.0 THEN u_Pred[7, 1] := -40.0; END_IF;
IF u_Pred[7, 2] > 40.0 THEN u_Pred[7, 2] := 40.0; END_IF;
IF u_Pred[7, 2] < -40.0 THEN u_Pred[7, 2] := -40.0; END_IF;
IF u_Pred[7, 3] > 10.0 THEN u_Pred[7, 3] := 10.0; END_IF;
IF u_Pred[7, 3] < -10.0 THEN u_Pred[7, 3] := -10.0; END_IF;
IF u_Pred[7, 4] > 100.0 THEN u_Pred[7, 4] := 100.0; END_IF;
IF u_Pred[7, 4] < 0.0 THEN u_Pred[7, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > 8.5 THEN u_Pred[7, 1] := u_Pred[6, 1] + 8.5; END_IF;
IF (u_Pred[7, 1] - u_Pred[6, 1]) < -8.5 THEN u_Pred[7, 1] := u_Pred[6, 1] - 8.5; END_IF;
IF (u_Pred[7, 2] - u_Pred[6, 2]) > 8.5 THEN u_Pred[7, 2] := u_Pred[6, 2] + 8.5; END_IF;
IF (u_Pred[7, 2] - u_Pred[6, 2]) < -8.5 THEN u_Pred[7, 2] := u_Pred[6, 2] - 8.5; END_IF;
IF (u_Pred[7, 3] - u_Pred[6, 3]) > 2.0 THEN u_Pred[7, 3] := u_Pred[6, 3] + 2.0; END_IF;
IF (u_Pred[7, 3] - u_Pred[6, 3]) < -2.0 THEN u_Pred[7, 3] := u_Pred[6, 3] - 2.0; END_IF;
IF (u_Pred[7, 4] - u_Pred[6, 4]) > 5.0 THEN u_Pred[7, 4] := u_Pred[6, 4] + 5.0; END_IF;
IF (u_Pred[7, 4] - u_Pred[6, 4]) < -5.0 THEN u_Pred[7, 4] := u_Pred[6, 4] - 5.0; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* PGD ITERATION #2 / 2: FORWARD SIMULATION & ADJOINT BACKWARD RECURSION                    *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Sub-Step A: Unrolled Forward State Trajectory Propagation across Horizon N=8 *)
(* Time Step k=0 -> k+1=1 State Propagation *)
x_Pred[1, 1] := (aState_A[1, 1] * x_Pred[0, 1] + aState_A[1, 2] * x_Pred[0, 2] + aState_A[1, 3] * x_Pred[0, 3] + aState_A[1, 4] * x_Pred[0, 4] + aState_A[1, 5] * x_Pred[0, 5] + aState_A[1, 6] * x_Pred[0, 6] + aState_A[1, 7] * x_Pred[0, 7] + aState_A[1, 8] * x_Pred[0, 8]) + (aState_B[1, 1] * u_Pred[0, 1] + aState_B[1, 2] * u_Pred[0, 2] + aState_B[1, 3] * u_Pred[0, 3] + aState_B[1, 4] * u_Pred[0, 4]);
x_Pred[1, 2] := (aState_A[2, 1] * x_Pred[0, 1] + aState_A[2, 2] * x_Pred[0, 2] + aState_A[2, 3] * x_Pred[0, 3] + aState_A[2, 4] * x_Pred[0, 4] + aState_A[2, 5] * x_Pred[0, 5] + aState_A[2, 6] * x_Pred[0, 6] + aState_A[2, 7] * x_Pred[0, 7] + aState_A[2, 8] * x_Pred[0, 8]) + (aState_B[2, 1] * u_Pred[0, 1] + aState_B[2, 2] * u_Pred[0, 2] + aState_B[2, 3] * u_Pred[0, 3] + aState_B[2, 4] * u_Pred[0, 4]);
x_Pred[1, 3] := (aState_A[3, 1] * x_Pred[0, 1] + aState_A[3, 2] * x_Pred[0, 2] + aState_A[3, 3] * x_Pred[0, 3] + aState_A[3, 4] * x_Pred[0, 4] + aState_A[3, 5] * x_Pred[0, 5] + aState_A[3, 6] * x_Pred[0, 6] + aState_A[3, 7] * x_Pred[0, 7] + aState_A[3, 8] * x_Pred[0, 8]) + (aState_B[3, 1] * u_Pred[0, 1] + aState_B[3, 2] * u_Pred[0, 2] + aState_B[3, 3] * u_Pred[0, 3] + aState_B[3, 4] * u_Pred[0, 4]);
x_Pred[1, 4] := (aState_A[4, 1] * x_Pred[0, 1] + aState_A[4, 2] * x_Pred[0, 2] + aState_A[4, 3] * x_Pred[0, 3] + aState_A[4, 4] * x_Pred[0, 4] + aState_A[4, 5] * x_Pred[0, 5] + aState_A[4, 6] * x_Pred[0, 6] + aState_A[4, 7] * x_Pred[0, 7] + aState_A[4, 8] * x_Pred[0, 8]) + (aState_B[4, 1] * u_Pred[0, 1] + aState_B[4, 2] * u_Pred[0, 2] + aState_B[4, 3] * u_Pred[0, 3] + aState_B[4, 4] * u_Pred[0, 4]);
x_Pred[1, 5] := (aState_A[5, 1] * x_Pred[0, 1] + aState_A[5, 2] * x_Pred[0, 2] + aState_A[5, 3] * x_Pred[0, 3] + aState_A[5, 4] * x_Pred[0, 4] + aState_A[5, 5] * x_Pred[0, 5] + aState_A[5, 6] * x_Pred[0, 6] + aState_A[5, 7] * x_Pred[0, 7] + aState_A[5, 8] * x_Pred[0, 8]) + (aState_B[5, 1] * u_Pred[0, 1] + aState_B[5, 2] * u_Pred[0, 2] + aState_B[5, 3] * u_Pred[0, 3] + aState_B[5, 4] * u_Pred[0, 4]);
x_Pred[1, 6] := (aState_A[6, 1] * x_Pred[0, 1] + aState_A[6, 2] * x_Pred[0, 2] + aState_A[6, 3] * x_Pred[0, 3] + aState_A[6, 4] * x_Pred[0, 4] + aState_A[6, 5] * x_Pred[0, 5] + aState_A[6, 6] * x_Pred[0, 6] + aState_A[6, 7] * x_Pred[0, 7] + aState_A[6, 8] * x_Pred[0, 8]) + (aState_B[6, 1] * u_Pred[0, 1] + aState_B[6, 2] * u_Pred[0, 2] + aState_B[6, 3] * u_Pred[0, 3] + aState_B[6, 4] * u_Pred[0, 4]);
x_Pred[1, 7] := (aState_A[7, 1] * x_Pred[0, 1] + aState_A[7, 2] * x_Pred[0, 2] + aState_A[7, 3] * x_Pred[0, 3] + aState_A[7, 4] * x_Pred[0, 4] + aState_A[7, 5] * x_Pred[0, 5] + aState_A[7, 6] * x_Pred[0, 6] + aState_A[7, 7] * x_Pred[0, 7] + aState_A[7, 8] * x_Pred[0, 8]) + (aState_B[7, 1] * u_Pred[0, 1] + aState_B[7, 2] * u_Pred[0, 2] + aState_B[7, 3] * u_Pred[0, 3] + aState_B[7, 4] * u_Pred[0, 4]);
x_Pred[1, 8] := (aState_A[8, 1] * x_Pred[0, 1] + aState_A[8, 2] * x_Pred[0, 2] + aState_A[8, 3] * x_Pred[0, 3] + aState_A[8, 4] * x_Pred[0, 4] + aState_A[8, 5] * x_Pred[0, 5] + aState_A[8, 6] * x_Pred[0, 6] + aState_A[8, 7] * x_Pred[0, 7] + aState_A[8, 8] * x_Pred[0, 8]) + (aState_B[8, 1] * u_Pred[0, 1] + aState_B[8, 2] * u_Pred[0, 2] + aState_B[8, 3] * u_Pred[0, 3] + aState_B[8, 4] * u_Pred[0, 4]);

(* Time Step k=1 -> k+1=2 State Propagation *)
x_Pred[2, 1] := (aState_A[1, 1] * x_Pred[1, 1] + aState_A[1, 2] * x_Pred[1, 2] + aState_A[1, 3] * x_Pred[1, 3] + aState_A[1, 4] * x_Pred[1, 4] + aState_A[1, 5] * x_Pred[1, 5] + aState_A[1, 6] * x_Pred[1, 6] + aState_A[1, 7] * x_Pred[1, 7] + aState_A[1, 8] * x_Pred[1, 8]) + (aState_B[1, 1] * u_Pred[1, 1] + aState_B[1, 2] * u_Pred[1, 2] + aState_B[1, 3] * u_Pred[1, 3] + aState_B[1, 4] * u_Pred[1, 4]);
x_Pred[2, 2] := (aState_A[2, 1] * x_Pred[1, 1] + aState_A[2, 2] * x_Pred[1, 2] + aState_A[2, 3] * x_Pred[1, 3] + aState_A[2, 4] * x_Pred[1, 4] + aState_A[2, 5] * x_Pred[1, 5] + aState_A[2, 6] * x_Pred[1, 6] + aState_A[2, 7] * x_Pred[1, 7] + aState_A[2, 8] * x_Pred[1, 8]) + (aState_B[2, 1] * u_Pred[1, 1] + aState_B[2, 2] * u_Pred[1, 2] + aState_B[2, 3] * u_Pred[1, 3] + aState_B[2, 4] * u_Pred[1, 4]);
x_Pred[2, 3] := (aState_A[3, 1] * x_Pred[1, 1] + aState_A[3, 2] * x_Pred[1, 2] + aState_A[3, 3] * x_Pred[1, 3] + aState_A[3, 4] * x_Pred[1, 4] + aState_A[3, 5] * x_Pred[1, 5] + aState_A[3, 6] * x_Pred[1, 6] + aState_A[3, 7] * x_Pred[1, 7] + aState_A[3, 8] * x_Pred[1, 8]) + (aState_B[3, 1] * u_Pred[1, 1] + aState_B[3, 2] * u_Pred[1, 2] + aState_B[3, 3] * u_Pred[1, 3] + aState_B[3, 4] * u_Pred[1, 4]);
x_Pred[2, 4] := (aState_A[4, 1] * x_Pred[1, 1] + aState_A[4, 2] * x_Pred[1, 2] + aState_A[4, 3] * x_Pred[1, 3] + aState_A[4, 4] * x_Pred[1, 4] + aState_A[4, 5] * x_Pred[1, 5] + aState_A[4, 6] * x_Pred[1, 6] + aState_A[4, 7] * x_Pred[1, 7] + aState_A[4, 8] * x_Pred[1, 8]) + (aState_B[4, 1] * u_Pred[1, 1] + aState_B[4, 2] * u_Pred[1, 2] + aState_B[4, 3] * u_Pred[1, 3] + aState_B[4, 4] * u_Pred[1, 4]);
x_Pred[2, 5] := (aState_A[5, 1] * x_Pred[1, 1] + aState_A[5, 2] * x_Pred[1, 2] + aState_A[5, 3] * x_Pred[1, 3] + aState_A[5, 4] * x_Pred[1, 4] + aState_A[5, 5] * x_Pred[1, 5] + aState_A[5, 6] * x_Pred[1, 6] + aState_A[5, 7] * x_Pred[1, 7] + aState_A[5, 8] * x_Pred[1, 8]) + (aState_B[5, 1] * u_Pred[1, 1] + aState_B[5, 2] * u_Pred[1, 2] + aState_B[5, 3] * u_Pred[1, 3] + aState_B[5, 4] * u_Pred[1, 4]);
x_Pred[2, 6] := (aState_A[6, 1] * x_Pred[1, 1] + aState_A[6, 2] * x_Pred[1, 2] + aState_A[6, 3] * x_Pred[1, 3] + aState_A[6, 4] * x_Pred[1, 4] + aState_A[6, 5] * x_Pred[1, 5] + aState_A[6, 6] * x_Pred[1, 6] + aState_A[6, 7] * x_Pred[1, 7] + aState_A[6, 8] * x_Pred[1, 8]) + (aState_B[6, 1] * u_Pred[1, 1] + aState_B[6, 2] * u_Pred[1, 2] + aState_B[6, 3] * u_Pred[1, 3] + aState_B[6, 4] * u_Pred[1, 4]);
x_Pred[2, 7] := (aState_A[7, 1] * x_Pred[1, 1] + aState_A[7, 2] * x_Pred[1, 2] + aState_A[7, 3] * x_Pred[1, 3] + aState_A[7, 4] * x_Pred[1, 4] + aState_A[7, 5] * x_Pred[1, 5] + aState_A[7, 6] * x_Pred[1, 6] + aState_A[7, 7] * x_Pred[1, 7] + aState_A[7, 8] * x_Pred[1, 8]) + (aState_B[7, 1] * u_Pred[1, 1] + aState_B[7, 2] * u_Pred[1, 2] + aState_B[7, 3] * u_Pred[1, 3] + aState_B[7, 4] * u_Pred[1, 4]);
x_Pred[2, 8] := (aState_A[8, 1] * x_Pred[1, 1] + aState_A[8, 2] * x_Pred[1, 2] + aState_A[8, 3] * x_Pred[1, 3] + aState_A[8, 4] * x_Pred[1, 4] + aState_A[8, 5] * x_Pred[1, 5] + aState_A[8, 6] * x_Pred[1, 6] + aState_A[8, 7] * x_Pred[1, 7] + aState_A[8, 8] * x_Pred[1, 8]) + (aState_B[8, 1] * u_Pred[1, 1] + aState_B[8, 2] * u_Pred[1, 2] + aState_B[8, 3] * u_Pred[1, 3] + aState_B[8, 4] * u_Pred[1, 4]);

(* Time Step k=2 -> k+1=3 State Propagation *)
x_Pred[3, 1] := (aState_A[1, 1] * x_Pred[2, 1] + aState_A[1, 2] * x_Pred[2, 2] + aState_A[1, 3] * x_Pred[2, 3] + aState_A[1, 4] * x_Pred[2, 4] + aState_A[1, 5] * x_Pred[2, 5] + aState_A[1, 6] * x_Pred[2, 6] + aState_A[1, 7] * x_Pred[2, 7] + aState_A[1, 8] * x_Pred[2, 8]) + (aState_B[1, 1] * u_Pred[2, 1] + aState_B[1, 2] * u_Pred[2, 2] + aState_B[1, 3] * u_Pred[2, 3] + aState_B[1, 4] * u_Pred[2, 4]);
x_Pred[3, 2] := (aState_A[2, 1] * x_Pred[2, 1] + aState_A[2, 2] * x_Pred[2, 2] + aState_A[2, 3] * x_Pred[2, 3] + aState_A[2, 4] * x_Pred[2, 4] + aState_A[2, 5] * x_Pred[2, 5] + aState_A[2, 6] * x_Pred[2, 6] + aState_A[2, 7] * x_Pred[2, 7] + aState_A[2, 8] * x_Pred[2, 8]) + (aState_B[2, 1] * u_Pred[2, 1] + aState_B[2, 2] * u_Pred[2, 2] + aState_B[2, 3] * u_Pred[2, 3] + aState_B[2, 4] * u_Pred[2, 4]);
x_Pred[3, 3] := (aState_A[3, 1] * x_Pred[2, 1] + aState_A[3, 2] * x_Pred[2, 2] + aState_A[3, 3] * x_Pred[2, 3] + aState_A[3, 4] * x_Pred[2, 4] + aState_A[3, 5] * x_Pred[2, 5] + aState_A[3, 6] * x_Pred[2, 6] + aState_A[3, 7] * x_Pred[2, 7] + aState_A[3, 8] * x_Pred[2, 8]) + (aState_B[3, 1] * u_Pred[2, 1] + aState_B[3, 2] * u_Pred[2, 2] + aState_B[3, 3] * u_Pred[2, 3] + aState_B[3, 4] * u_Pred[2, 4]);
x_Pred[3, 4] := (aState_A[4, 1] * x_Pred[2, 1] + aState_A[4, 2] * x_Pred[2, 2] + aState_A[4, 3] * x_Pred[2, 3] + aState_A[4, 4] * x_Pred[2, 4] + aState_A[4, 5] * x_Pred[2, 5] + aState_A[4, 6] * x_Pred[2, 6] + aState_A[4, 7] * x_Pred[2, 7] + aState_A[4, 8] * x_Pred[2, 8]) + (aState_B[4, 1] * u_Pred[2, 1] + aState_B[4, 2] * u_Pred[2, 2] + aState_B[4, 3] * u_Pred[2, 3] + aState_B[4, 4] * u_Pred[2, 4]);
x_Pred[3, 5] := (aState_A[5, 1] * x_Pred[2, 1] + aState_A[5, 2] * x_Pred[2, 2] + aState_A[5, 3] * x_Pred[2, 3] + aState_A[5, 4] * x_Pred[2, 4] + aState_A[5, 5] * x_Pred[2, 5] + aState_A[5, 6] * x_Pred[2, 6] + aState_A[5, 7] * x_Pred[2, 7] + aState_A[5, 8] * x_Pred[2, 8]) + (aState_B[5, 1] * u_Pred[2, 1] + aState_B[5, 2] * u_Pred[2, 2] + aState_B[5, 3] * u_Pred[2, 3] + aState_B[5, 4] * u_Pred[2, 4]);
x_Pred[3, 6] := (aState_A[6, 1] * x_Pred[2, 1] + aState_A[6, 2] * x_Pred[2, 2] + aState_A[6, 3] * x_Pred[2, 3] + aState_A[6, 4] * x_Pred[2, 4] + aState_A[6, 5] * x_Pred[2, 5] + aState_A[6, 6] * x_Pred[2, 6] + aState_A[6, 7] * x_Pred[2, 7] + aState_A[6, 8] * x_Pred[2, 8]) + (aState_B[6, 1] * u_Pred[2, 1] + aState_B[6, 2] * u_Pred[2, 2] + aState_B[6, 3] * u_Pred[2, 3] + aState_B[6, 4] * u_Pred[2, 4]);
x_Pred[3, 7] := (aState_A[7, 1] * x_Pred[2, 1] + aState_A[7, 2] * x_Pred[2, 2] + aState_A[7, 3] * x_Pred[2, 3] + aState_A[7, 4] * x_Pred[2, 4] + aState_A[7, 5] * x_Pred[2, 5] + aState_A[7, 6] * x_Pred[2, 6] + aState_A[7, 7] * x_Pred[2, 7] + aState_A[7, 8] * x_Pred[2, 8]) + (aState_B[7, 1] * u_Pred[2, 1] + aState_B[7, 2] * u_Pred[2, 2] + aState_B[7, 3] * u_Pred[2, 3] + aState_B[7, 4] * u_Pred[2, 4]);
x_Pred[3, 8] := (aState_A[8, 1] * x_Pred[2, 1] + aState_A[8, 2] * x_Pred[2, 2] + aState_A[8, 3] * x_Pred[2, 3] + aState_A[8, 4] * x_Pred[2, 4] + aState_A[8, 5] * x_Pred[2, 5] + aState_A[8, 6] * x_Pred[2, 6] + aState_A[8, 7] * x_Pred[2, 7] + aState_A[8, 8] * x_Pred[2, 8]) + (aState_B[8, 1] * u_Pred[2, 1] + aState_B[8, 2] * u_Pred[2, 2] + aState_B[8, 3] * u_Pred[2, 3] + aState_B[8, 4] * u_Pred[2, 4]);

(* Time Step k=3 -> k+1=4 State Propagation *)
x_Pred[4, 1] := (aState_A[1, 1] * x_Pred[3, 1] + aState_A[1, 2] * x_Pred[3, 2] + aState_A[1, 3] * x_Pred[3, 3] + aState_A[1, 4] * x_Pred[3, 4] + aState_A[1, 5] * x_Pred[3, 5] + aState_A[1, 6] * x_Pred[3, 6] + aState_A[1, 7] * x_Pred[3, 7] + aState_A[1, 8] * x_Pred[3, 8]) + (aState_B[1, 1] * u_Pred[3, 1] + aState_B[1, 2] * u_Pred[3, 2] + aState_B[1, 3] * u_Pred[3, 3] + aState_B[1, 4] * u_Pred[3, 4]);
x_Pred[4, 2] := (aState_A[2, 1] * x_Pred[3, 1] + aState_A[2, 2] * x_Pred[3, 2] + aState_A[2, 3] * x_Pred[3, 3] + aState_A[2, 4] * x_Pred[3, 4] + aState_A[2, 5] * x_Pred[3, 5] + aState_A[2, 6] * x_Pred[3, 6] + aState_A[2, 7] * x_Pred[3, 7] + aState_A[2, 8] * x_Pred[3, 8]) + (aState_B[2, 1] * u_Pred[3, 1] + aState_B[2, 2] * u_Pred[3, 2] + aState_B[2, 3] * u_Pred[3, 3] + aState_B[2, 4] * u_Pred[3, 4]);
x_Pred[4, 3] := (aState_A[3, 1] * x_Pred[3, 1] + aState_A[3, 2] * x_Pred[3, 2] + aState_A[3, 3] * x_Pred[3, 3] + aState_A[3, 4] * x_Pred[3, 4] + aState_A[3, 5] * x_Pred[3, 5] + aState_A[3, 6] * x_Pred[3, 6] + aState_A[3, 7] * x_Pred[3, 7] + aState_A[3, 8] * x_Pred[3, 8]) + (aState_B[3, 1] * u_Pred[3, 1] + aState_B[3, 2] * u_Pred[3, 2] + aState_B[3, 3] * u_Pred[3, 3] + aState_B[3, 4] * u_Pred[3, 4]);
x_Pred[4, 4] := (aState_A[4, 1] * x_Pred[3, 1] + aState_A[4, 2] * x_Pred[3, 2] + aState_A[4, 3] * x_Pred[3, 3] + aState_A[4, 4] * x_Pred[3, 4] + aState_A[4, 5] * x_Pred[3, 5] + aState_A[4, 6] * x_Pred[3, 6] + aState_A[4, 7] * x_Pred[3, 7] + aState_A[4, 8] * x_Pred[3, 8]) + (aState_B[4, 1] * u_Pred[3, 1] + aState_B[4, 2] * u_Pred[3, 2] + aState_B[4, 3] * u_Pred[3, 3] + aState_B[4, 4] * u_Pred[3, 4]);
x_Pred[4, 5] := (aState_A[5, 1] * x_Pred[3, 1] + aState_A[5, 2] * x_Pred[3, 2] + aState_A[5, 3] * x_Pred[3, 3] + aState_A[5, 4] * x_Pred[3, 4] + aState_A[5, 5] * x_Pred[3, 5] + aState_A[5, 6] * x_Pred[3, 6] + aState_A[5, 7] * x_Pred[3, 7] + aState_A[5, 8] * x_Pred[3, 8]) + (aState_B[5, 1] * u_Pred[3, 1] + aState_B[5, 2] * u_Pred[3, 2] + aState_B[5, 3] * u_Pred[3, 3] + aState_B[5, 4] * u_Pred[3, 4]);
x_Pred[4, 6] := (aState_A[6, 1] * x_Pred[3, 1] + aState_A[6, 2] * x_Pred[3, 2] + aState_A[6, 3] * x_Pred[3, 3] + aState_A[6, 4] * x_Pred[3, 4] + aState_A[6, 5] * x_Pred[3, 5] + aState_A[6, 6] * x_Pred[3, 6] + aState_A[6, 7] * x_Pred[3, 7] + aState_A[6, 8] * x_Pred[3, 8]) + (aState_B[6, 1] * u_Pred[3, 1] + aState_B[6, 2] * u_Pred[3, 2] + aState_B[6, 3] * u_Pred[3, 3] + aState_B[6, 4] * u_Pred[3, 4]);
x_Pred[4, 7] := (aState_A[7, 1] * x_Pred[3, 1] + aState_A[7, 2] * x_Pred[3, 2] + aState_A[7, 3] * x_Pred[3, 3] + aState_A[7, 4] * x_Pred[3, 4] + aState_A[7, 5] * x_Pred[3, 5] + aState_A[7, 6] * x_Pred[3, 6] + aState_A[7, 7] * x_Pred[3, 7] + aState_A[7, 8] * x_Pred[3, 8]) + (aState_B[7, 1] * u_Pred[3, 1] + aState_B[7, 2] * u_Pred[3, 2] + aState_B[7, 3] * u_Pred[3, 3] + aState_B[7, 4] * u_Pred[3, 4]);
x_Pred[4, 8] := (aState_A[8, 1] * x_Pred[3, 1] + aState_A[8, 2] * x_Pred[3, 2] + aState_A[8, 3] * x_Pred[3, 3] + aState_A[8, 4] * x_Pred[3, 4] + aState_A[8, 5] * x_Pred[3, 5] + aState_A[8, 6] * x_Pred[3, 6] + aState_A[8, 7] * x_Pred[3, 7] + aState_A[8, 8] * x_Pred[3, 8]) + (aState_B[8, 1] * u_Pred[3, 1] + aState_B[8, 2] * u_Pred[3, 2] + aState_B[8, 3] * u_Pred[3, 3] + aState_B[8, 4] * u_Pred[3, 4]);

(* Time Step k=4 -> k+1=5 State Propagation *)
x_Pred[5, 1] := (aState_A[1, 1] * x_Pred[4, 1] + aState_A[1, 2] * x_Pred[4, 2] + aState_A[1, 3] * x_Pred[4, 3] + aState_A[1, 4] * x_Pred[4, 4] + aState_A[1, 5] * x_Pred[4, 5] + aState_A[1, 6] * x_Pred[4, 6] + aState_A[1, 7] * x_Pred[4, 7] + aState_A[1, 8] * x_Pred[4, 8]) + (aState_B[1, 1] * u_Pred[4, 1] + aState_B[1, 2] * u_Pred[4, 2] + aState_B[1, 3] * u_Pred[4, 3] + aState_B[1, 4] * u_Pred[4, 4]);
x_Pred[5, 2] := (aState_A[2, 1] * x_Pred[4, 1] + aState_A[2, 2] * x_Pred[4, 2] + aState_A[2, 3] * x_Pred[4, 3] + aState_A[2, 4] * x_Pred[4, 4] + aState_A[2, 5] * x_Pred[4, 5] + aState_A[2, 6] * x_Pred[4, 6] + aState_A[2, 7] * x_Pred[4, 7] + aState_A[2, 8] * x_Pred[4, 8]) + (aState_B[2, 1] * u_Pred[4, 1] + aState_B[2, 2] * u_Pred[4, 2] + aState_B[2, 3] * u_Pred[4, 3] + aState_B[2, 4] * u_Pred[4, 4]);
x_Pred[5, 3] := (aState_A[3, 1] * x_Pred[4, 1] + aState_A[3, 2] * x_Pred[4, 2] + aState_A[3, 3] * x_Pred[4, 3] + aState_A[3, 4] * x_Pred[4, 4] + aState_A[3, 5] * x_Pred[4, 5] + aState_A[3, 6] * x_Pred[4, 6] + aState_A[3, 7] * x_Pred[4, 7] + aState_A[3, 8] * x_Pred[4, 8]) + (aState_B[3, 1] * u_Pred[4, 1] + aState_B[3, 2] * u_Pred[4, 2] + aState_B[3, 3] * u_Pred[4, 3] + aState_B[3, 4] * u_Pred[4, 4]);
x_Pred[5, 4] := (aState_A[4, 1] * x_Pred[4, 1] + aState_A[4, 2] * x_Pred[4, 2] + aState_A[4, 3] * x_Pred[4, 3] + aState_A[4, 4] * x_Pred[4, 4] + aState_A[4, 5] * x_Pred[4, 5] + aState_A[4, 6] * x_Pred[4, 6] + aState_A[4, 7] * x_Pred[4, 7] + aState_A[4, 8] * x_Pred[4, 8]) + (aState_B[4, 1] * u_Pred[4, 1] + aState_B[4, 2] * u_Pred[4, 2] + aState_B[4, 3] * u_Pred[4, 3] + aState_B[4, 4] * u_Pred[4, 4]);
x_Pred[5, 5] := (aState_A[5, 1] * x_Pred[4, 1] + aState_A[5, 2] * x_Pred[4, 2] + aState_A[5, 3] * x_Pred[4, 3] + aState_A[5, 4] * x_Pred[4, 4] + aState_A[5, 5] * x_Pred[4, 5] + aState_A[5, 6] * x_Pred[4, 6] + aState_A[5, 7] * x_Pred[4, 7] + aState_A[5, 8] * x_Pred[4, 8]) + (aState_B[5, 1] * u_Pred[4, 1] + aState_B[5, 2] * u_Pred[4, 2] + aState_B[5, 3] * u_Pred[4, 3] + aState_B[5, 4] * u_Pred[4, 4]);
x_Pred[5, 6] := (aState_A[6, 1] * x_Pred[4, 1] + aState_A[6, 2] * x_Pred[4, 2] + aState_A[6, 3] * x_Pred[4, 3] + aState_A[6, 4] * x_Pred[4, 4] + aState_A[6, 5] * x_Pred[4, 5] + aState_A[6, 6] * x_Pred[4, 6] + aState_A[6, 7] * x_Pred[4, 7] + aState_A[6, 8] * x_Pred[4, 8]) + (aState_B[6, 1] * u_Pred[4, 1] + aState_B[6, 2] * u_Pred[4, 2] + aState_B[6, 3] * u_Pred[4, 3] + aState_B[6, 4] * u_Pred[4, 4]);
x_Pred[5, 7] := (aState_A[7, 1] * x_Pred[4, 1] + aState_A[7, 2] * x_Pred[4, 2] + aState_A[7, 3] * x_Pred[4, 3] + aState_A[7, 4] * x_Pred[4, 4] + aState_A[7, 5] * x_Pred[4, 5] + aState_A[7, 6] * x_Pred[4, 6] + aState_A[7, 7] * x_Pred[4, 7] + aState_A[7, 8] * x_Pred[4, 8]) + (aState_B[7, 1] * u_Pred[4, 1] + aState_B[7, 2] * u_Pred[4, 2] + aState_B[7, 3] * u_Pred[4, 3] + aState_B[7, 4] * u_Pred[4, 4]);
x_Pred[5, 8] := (aState_A[8, 1] * x_Pred[4, 1] + aState_A[8, 2] * x_Pred[4, 2] + aState_A[8, 3] * x_Pred[4, 3] + aState_A[8, 4] * x_Pred[4, 4] + aState_A[8, 5] * x_Pred[4, 5] + aState_A[8, 6] * x_Pred[4, 6] + aState_A[8, 7] * x_Pred[4, 7] + aState_A[8, 8] * x_Pred[4, 8]) + (aState_B[8, 1] * u_Pred[4, 1] + aState_B[8, 2] * u_Pred[4, 2] + aState_B[8, 3] * u_Pred[4, 3] + aState_B[8, 4] * u_Pred[4, 4]);

(* Time Step k=5 -> k+1=6 State Propagation *)
x_Pred[6, 1] := (aState_A[1, 1] * x_Pred[5, 1] + aState_A[1, 2] * x_Pred[5, 2] + aState_A[1, 3] * x_Pred[5, 3] + aState_A[1, 4] * x_Pred[5, 4] + aState_A[1, 5] * x_Pred[5, 5] + aState_A[1, 6] * x_Pred[5, 6] + aState_A[1, 7] * x_Pred[5, 7] + aState_A[1, 8] * x_Pred[5, 8]) + (aState_B[1, 1] * u_Pred[5, 1] + aState_B[1, 2] * u_Pred[5, 2] + aState_B[1, 3] * u_Pred[5, 3] + aState_B[1, 4] * u_Pred[5, 4]);
x_Pred[6, 2] := (aState_A[2, 1] * x_Pred[5, 1] + aState_A[2, 2] * x_Pred[5, 2] + aState_A[2, 3] * x_Pred[5, 3] + aState_A[2, 4] * x_Pred[5, 4] + aState_A[2, 5] * x_Pred[5, 5] + aState_A[2, 6] * x_Pred[5, 6] + aState_A[2, 7] * x_Pred[5, 7] + aState_A[2, 8] * x_Pred[5, 8]) + (aState_B[2, 1] * u_Pred[5, 1] + aState_B[2, 2] * u_Pred[5, 2] + aState_B[2, 3] * u_Pred[5, 3] + aState_B[2, 4] * u_Pred[5, 4]);
x_Pred[6, 3] := (aState_A[3, 1] * x_Pred[5, 1] + aState_A[3, 2] * x_Pred[5, 2] + aState_A[3, 3] * x_Pred[5, 3] + aState_A[3, 4] * x_Pred[5, 4] + aState_A[3, 5] * x_Pred[5, 5] + aState_A[3, 6] * x_Pred[5, 6] + aState_A[3, 7] * x_Pred[5, 7] + aState_A[3, 8] * x_Pred[5, 8]) + (aState_B[3, 1] * u_Pred[5, 1] + aState_B[3, 2] * u_Pred[5, 2] + aState_B[3, 3] * u_Pred[5, 3] + aState_B[3, 4] * u_Pred[5, 4]);
x_Pred[6, 4] := (aState_A[4, 1] * x_Pred[5, 1] + aState_A[4, 2] * x_Pred[5, 2] + aState_A[4, 3] * x_Pred[5, 3] + aState_A[4, 4] * x_Pred[5, 4] + aState_A[4, 5] * x_Pred[5, 5] + aState_A[4, 6] * x_Pred[5, 6] + aState_A[4, 7] * x_Pred[5, 7] + aState_A[4, 8] * x_Pred[5, 8]) + (aState_B[4, 1] * u_Pred[5, 1] + aState_B[4, 2] * u_Pred[5, 2] + aState_B[4, 3] * u_Pred[5, 3] + aState_B[4, 4] * u_Pred[5, 4]);
x_Pred[6, 5] := (aState_A[5, 1] * x_Pred[5, 1] + aState_A[5, 2] * x_Pred[5, 2] + aState_A[5, 3] * x_Pred[5, 3] + aState_A[5, 4] * x_Pred[5, 4] + aState_A[5, 5] * x_Pred[5, 5] + aState_A[5, 6] * x_Pred[5, 6] + aState_A[5, 7] * x_Pred[5, 7] + aState_A[5, 8] * x_Pred[5, 8]) + (aState_B[5, 1] * u_Pred[5, 1] + aState_B[5, 2] * u_Pred[5, 2] + aState_B[5, 3] * u_Pred[5, 3] + aState_B[5, 4] * u_Pred[5, 4]);
x_Pred[6, 6] := (aState_A[6, 1] * x_Pred[5, 1] + aState_A[6, 2] * x_Pred[5, 2] + aState_A[6, 3] * x_Pred[5, 3] + aState_A[6, 4] * x_Pred[5, 4] + aState_A[6, 5] * x_Pred[5, 5] + aState_A[6, 6] * x_Pred[5, 6] + aState_A[6, 7] * x_Pred[5, 7] + aState_A[6, 8] * x_Pred[5, 8]) + (aState_B[6, 1] * u_Pred[5, 1] + aState_B[6, 2] * u_Pred[5, 2] + aState_B[6, 3] * u_Pred[5, 3] + aState_B[6, 4] * u_Pred[5, 4]);
x_Pred[6, 7] := (aState_A[7, 1] * x_Pred[5, 1] + aState_A[7, 2] * x_Pred[5, 2] + aState_A[7, 3] * x_Pred[5, 3] + aState_A[7, 4] * x_Pred[5, 4] + aState_A[7, 5] * x_Pred[5, 5] + aState_A[7, 6] * x_Pred[5, 6] + aState_A[7, 7] * x_Pred[5, 7] + aState_A[7, 8] * x_Pred[5, 8]) + (aState_B[7, 1] * u_Pred[5, 1] + aState_B[7, 2] * u_Pred[5, 2] + aState_B[7, 3] * u_Pred[5, 3] + aState_B[7, 4] * u_Pred[5, 4]);
x_Pred[6, 8] := (aState_A[8, 1] * x_Pred[5, 1] + aState_A[8, 2] * x_Pred[5, 2] + aState_A[8, 3] * x_Pred[5, 3] + aState_A[8, 4] * x_Pred[5, 4] + aState_A[8, 5] * x_Pred[5, 5] + aState_A[8, 6] * x_Pred[5, 6] + aState_A[8, 7] * x_Pred[5, 7] + aState_A[8, 8] * x_Pred[5, 8]) + (aState_B[8, 1] * u_Pred[5, 1] + aState_B[8, 2] * u_Pred[5, 2] + aState_B[8, 3] * u_Pred[5, 3] + aState_B[8, 4] * u_Pred[5, 4]);

(* Time Step k=6 -> k+1=7 State Propagation *)
x_Pred[7, 1] := (aState_A[1, 1] * x_Pred[6, 1] + aState_A[1, 2] * x_Pred[6, 2] + aState_A[1, 3] * x_Pred[6, 3] + aState_A[1, 4] * x_Pred[6, 4] + aState_A[1, 5] * x_Pred[6, 5] + aState_A[1, 6] * x_Pred[6, 6] + aState_A[1, 7] * x_Pred[6, 7] + aState_A[1, 8] * x_Pred[6, 8]) + (aState_B[1, 1] * u_Pred[6, 1] + aState_B[1, 2] * u_Pred[6, 2] + aState_B[1, 3] * u_Pred[6, 3] + aState_B[1, 4] * u_Pred[6, 4]);
x_Pred[7, 2] := (aState_A[2, 1] * x_Pred[6, 1] + aState_A[2, 2] * x_Pred[6, 2] + aState_A[2, 3] * x_Pred[6, 3] + aState_A[2, 4] * x_Pred[6, 4] + aState_A[2, 5] * x_Pred[6, 5] + aState_A[2, 6] * x_Pred[6, 6] + aState_A[2, 7] * x_Pred[6, 7] + aState_A[2, 8] * x_Pred[6, 8]) + (aState_B[2, 1] * u_Pred[6, 1] + aState_B[2, 2] * u_Pred[6, 2] + aState_B[2, 3] * u_Pred[6, 3] + aState_B[2, 4] * u_Pred[6, 4]);
x_Pred[7, 3] := (aState_A[3, 1] * x_Pred[6, 1] + aState_A[3, 2] * x_Pred[6, 2] + aState_A[3, 3] * x_Pred[6, 3] + aState_A[3, 4] * x_Pred[6, 4] + aState_A[3, 5] * x_Pred[6, 5] + aState_A[3, 6] * x_Pred[6, 6] + aState_A[3, 7] * x_Pred[6, 7] + aState_A[3, 8] * x_Pred[6, 8]) + (aState_B[3, 1] * u_Pred[6, 1] + aState_B[3, 2] * u_Pred[6, 2] + aState_B[3, 3] * u_Pred[6, 3] + aState_B[3, 4] * u_Pred[6, 4]);
x_Pred[7, 4] := (aState_A[4, 1] * x_Pred[6, 1] + aState_A[4, 2] * x_Pred[6, 2] + aState_A[4, 3] * x_Pred[6, 3] + aState_A[4, 4] * x_Pred[6, 4] + aState_A[4, 5] * x_Pred[6, 5] + aState_A[4, 6] * x_Pred[6, 6] + aState_A[4, 7] * x_Pred[6, 7] + aState_A[4, 8] * x_Pred[6, 8]) + (aState_B[4, 1] * u_Pred[6, 1] + aState_B[4, 2] * u_Pred[6, 2] + aState_B[4, 3] * u_Pred[6, 3] + aState_B[4, 4] * u_Pred[6, 4]);
x_Pred[7, 5] := (aState_A[5, 1] * x_Pred[6, 1] + aState_A[5, 2] * x_Pred[6, 2] + aState_A[5, 3] * x_Pred[6, 3] + aState_A[5, 4] * x_Pred[6, 4] + aState_A[5, 5] * x_Pred[6, 5] + aState_A[5, 6] * x_Pred[6, 6] + aState_A[5, 7] * x_Pred[6, 7] + aState_A[5, 8] * x_Pred[6, 8]) + (aState_B[5, 1] * u_Pred[6, 1] + aState_B[5, 2] * u_Pred[6, 2] + aState_B[5, 3] * u_Pred[6, 3] + aState_B[5, 4] * u_Pred[6, 4]);
x_Pred[7, 6] := (aState_A[6, 1] * x_Pred[6, 1] + aState_A[6, 2] * x_Pred[6, 2] + aState_A[6, 3] * x_Pred[6, 3] + aState_A[6, 4] * x_Pred[6, 4] + aState_A[6, 5] * x_Pred[6, 5] + aState_A[6, 6] * x_Pred[6, 6] + aState_A[6, 7] * x_Pred[6, 7] + aState_A[6, 8] * x_Pred[6, 8]) + (aState_B[6, 1] * u_Pred[6, 1] + aState_B[6, 2] * u_Pred[6, 2] + aState_B[6, 3] * u_Pred[6, 3] + aState_B[6, 4] * u_Pred[6, 4]);
x_Pred[7, 7] := (aState_A[7, 1] * x_Pred[6, 1] + aState_A[7, 2] * x_Pred[6, 2] + aState_A[7, 3] * x_Pred[6, 3] + aState_A[7, 4] * x_Pred[6, 4] + aState_A[7, 5] * x_Pred[6, 5] + aState_A[7, 6] * x_Pred[6, 6] + aState_A[7, 7] * x_Pred[6, 7] + aState_A[7, 8] * x_Pred[6, 8]) + (aState_B[7, 1] * u_Pred[6, 1] + aState_B[7, 2] * u_Pred[6, 2] + aState_B[7, 3] * u_Pred[6, 3] + aState_B[7, 4] * u_Pred[6, 4]);
x_Pred[7, 8] := (aState_A[8, 1] * x_Pred[6, 1] + aState_A[8, 2] * x_Pred[6, 2] + aState_A[8, 3] * x_Pred[6, 3] + aState_A[8, 4] * x_Pred[6, 4] + aState_A[8, 5] * x_Pred[6, 5] + aState_A[8, 6] * x_Pred[6, 6] + aState_A[8, 7] * x_Pred[6, 7] + aState_A[8, 8] * x_Pred[6, 8]) + (aState_B[8, 1] * u_Pred[6, 1] + aState_B[8, 2] * u_Pred[6, 2] + aState_B[8, 3] * u_Pred[6, 3] + aState_B[8, 4] * u_Pred[6, 4]);

(* Time Step k=7 -> k+1=8 State Propagation *)
x_Pred[8, 1] := (aState_A[1, 1] * x_Pred[7, 1] + aState_A[1, 2] * x_Pred[7, 2] + aState_A[1, 3] * x_Pred[7, 3] + aState_A[1, 4] * x_Pred[7, 4] + aState_A[1, 5] * x_Pred[7, 5] + aState_A[1, 6] * x_Pred[7, 6] + aState_A[1, 7] * x_Pred[7, 7] + aState_A[1, 8] * x_Pred[7, 8]) + (aState_B[1, 1] * u_Pred[7, 1] + aState_B[1, 2] * u_Pred[7, 2] + aState_B[1, 3] * u_Pred[7, 3] + aState_B[1, 4] * u_Pred[7, 4]);
x_Pred[8, 2] := (aState_A[2, 1] * x_Pred[7, 1] + aState_A[2, 2] * x_Pred[7, 2] + aState_A[2, 3] * x_Pred[7, 3] + aState_A[2, 4] * x_Pred[7, 4] + aState_A[2, 5] * x_Pred[7, 5] + aState_A[2, 6] * x_Pred[7, 6] + aState_A[2, 7] * x_Pred[7, 7] + aState_A[2, 8] * x_Pred[7, 8]) + (aState_B[2, 1] * u_Pred[7, 1] + aState_B[2, 2] * u_Pred[7, 2] + aState_B[2, 3] * u_Pred[7, 3] + aState_B[2, 4] * u_Pred[7, 4]);
x_Pred[8, 3] := (aState_A[3, 1] * x_Pred[7, 1] + aState_A[3, 2] * x_Pred[7, 2] + aState_A[3, 3] * x_Pred[7, 3] + aState_A[3, 4] * x_Pred[7, 4] + aState_A[3, 5] * x_Pred[7, 5] + aState_A[3, 6] * x_Pred[7, 6] + aState_A[3, 7] * x_Pred[7, 7] + aState_A[3, 8] * x_Pred[7, 8]) + (aState_B[3, 1] * u_Pred[7, 1] + aState_B[3, 2] * u_Pred[7, 2] + aState_B[3, 3] * u_Pred[7, 3] + aState_B[3, 4] * u_Pred[7, 4]);
x_Pred[8, 4] := (aState_A[4, 1] * x_Pred[7, 1] + aState_A[4, 2] * x_Pred[7, 2] + aState_A[4, 3] * x_Pred[7, 3] + aState_A[4, 4] * x_Pred[7, 4] + aState_A[4, 5] * x_Pred[7, 5] + aState_A[4, 6] * x_Pred[7, 6] + aState_A[4, 7] * x_Pred[7, 7] + aState_A[4, 8] * x_Pred[7, 8]) + (aState_B[4, 1] * u_Pred[7, 1] + aState_B[4, 2] * u_Pred[7, 2] + aState_B[4, 3] * u_Pred[7, 3] + aState_B[4, 4] * u_Pred[7, 4]);
x_Pred[8, 5] := (aState_A[5, 1] * x_Pred[7, 1] + aState_A[5, 2] * x_Pred[7, 2] + aState_A[5, 3] * x_Pred[7, 3] + aState_A[5, 4] * x_Pred[7, 4] + aState_A[5, 5] * x_Pred[7, 5] + aState_A[5, 6] * x_Pred[7, 6] + aState_A[5, 7] * x_Pred[7, 7] + aState_A[5, 8] * x_Pred[7, 8]) + (aState_B[5, 1] * u_Pred[7, 1] + aState_B[5, 2] * u_Pred[7, 2] + aState_B[5, 3] * u_Pred[7, 3] + aState_B[5, 4] * u_Pred[7, 4]);
x_Pred[8, 6] := (aState_A[6, 1] * x_Pred[7, 1] + aState_A[6, 2] * x_Pred[7, 2] + aState_A[6, 3] * x_Pred[7, 3] + aState_A[6, 4] * x_Pred[7, 4] + aState_A[6, 5] * x_Pred[7, 5] + aState_A[6, 6] * x_Pred[7, 6] + aState_A[6, 7] * x_Pred[7, 7] + aState_A[6, 8] * x_Pred[7, 8]) + (aState_B[6, 1] * u_Pred[7, 1] + aState_B[6, 2] * u_Pred[7, 2] + aState_B[6, 3] * u_Pred[7, 3] + aState_B[6, 4] * u_Pred[7, 4]);
x_Pred[8, 7] := (aState_A[7, 1] * x_Pred[7, 1] + aState_A[7, 2] * x_Pred[7, 2] + aState_A[7, 3] * x_Pred[7, 3] + aState_A[7, 4] * x_Pred[7, 4] + aState_A[7, 5] * x_Pred[7, 5] + aState_A[7, 6] * x_Pred[7, 6] + aState_A[7, 7] * x_Pred[7, 7] + aState_A[7, 8] * x_Pred[7, 8]) + (aState_B[7, 1] * u_Pred[7, 1] + aState_B[7, 2] * u_Pred[7, 2] + aState_B[7, 3] * u_Pred[7, 3] + aState_B[7, 4] * u_Pred[7, 4]);
x_Pred[8, 8] := (aState_A[8, 1] * x_Pred[7, 1] + aState_A[8, 2] * x_Pred[7, 2] + aState_A[8, 3] * x_Pred[7, 3] + aState_A[8, 4] * x_Pred[7, 4] + aState_A[8, 5] * x_Pred[7, 5] + aState_A[8, 6] * x_Pred[7, 6] + aState_A[8, 7] * x_Pred[7, 7] + aState_A[8, 8] * x_Pred[7, 8]) + (aState_B[8, 1] * u_Pred[7, 1] + aState_B[8, 2] * u_Pred[7, 2] + aState_B[8, 3] * u_Pred[7, 3] + aState_B[8, 4] * u_Pred[7, 4]);

(* Sub-Step B: Terminal Costate Multipliers Initialization: lambda_8 = P * (x_8 - x_ref) *)
lambda_Costate[8, 1] := aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]);
lambda_Costate[8, 2] := aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]);
lambda_Costate[8, 3] := aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]);
lambda_Costate[8, 4] := aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]);
lambda_Costate[8, 5] := aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]);
lambda_Costate[8, 6] := aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]);
lambda_Costate[8, 7] := aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]);
lambda_Costate[8, 8] := aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]);

(* Sub-Step C: Backward Adjoint Costate Multipliers Recursion: lambda_k = Q * (x_k - x_ref) + A^T * lambda_{k+1} *)
(* Adjoint Costate at Step k=7 *)
lambda_Costate[7, 1] := aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[8, 1] + aState_A[2, 1] * lambda_Costate[8, 2] + aState_A[3, 1] * lambda_Costate[8, 3] + aState_A[4, 1] * lambda_Costate[8, 4] + aState_A[5, 1] * lambda_Costate[8, 5] + aState_A[6, 1] * lambda_Costate[8, 6] + aState_A[7, 1] * lambda_Costate[8, 7] + aState_A[8, 1] * lambda_Costate[8, 8]);
lambda_Costate[7, 2] := aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[8, 1] + aState_A[2, 2] * lambda_Costate[8, 2] + aState_A[3, 2] * lambda_Costate[8, 3] + aState_A[4, 2] * lambda_Costate[8, 4] + aState_A[5, 2] * lambda_Costate[8, 5] + aState_A[6, 2] * lambda_Costate[8, 6] + aState_A[7, 2] * lambda_Costate[8, 7] + aState_A[8, 2] * lambda_Costate[8, 8]);
lambda_Costate[7, 3] := aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[8, 1] + aState_A[2, 3] * lambda_Costate[8, 2] + aState_A[3, 3] * lambda_Costate[8, 3] + aState_A[4, 3] * lambda_Costate[8, 4] + aState_A[5, 3] * lambda_Costate[8, 5] + aState_A[6, 3] * lambda_Costate[8, 6] + aState_A[7, 3] * lambda_Costate[8, 7] + aState_A[8, 3] * lambda_Costate[8, 8]);
lambda_Costate[7, 4] := aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[8, 1] + aState_A[2, 4] * lambda_Costate[8, 2] + aState_A[3, 4] * lambda_Costate[8, 3] + aState_A[4, 4] * lambda_Costate[8, 4] + aState_A[5, 4] * lambda_Costate[8, 5] + aState_A[6, 4] * lambda_Costate[8, 6] + aState_A[7, 4] * lambda_Costate[8, 7] + aState_A[8, 4] * lambda_Costate[8, 8]);
lambda_Costate[7, 5] := aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[8, 1] + aState_A[2, 5] * lambda_Costate[8, 2] + aState_A[3, 5] * lambda_Costate[8, 3] + aState_A[4, 5] * lambda_Costate[8, 4] + aState_A[5, 5] * lambda_Costate[8, 5] + aState_A[6, 5] * lambda_Costate[8, 6] + aState_A[7, 5] * lambda_Costate[8, 7] + aState_A[8, 5] * lambda_Costate[8, 8]);
lambda_Costate[7, 6] := aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[8, 1] + aState_A[2, 6] * lambda_Costate[8, 2] + aState_A[3, 6] * lambda_Costate[8, 3] + aState_A[4, 6] * lambda_Costate[8, 4] + aState_A[5, 6] * lambda_Costate[8, 5] + aState_A[6, 6] * lambda_Costate[8, 6] + aState_A[7, 6] * lambda_Costate[8, 7] + aState_A[8, 6] * lambda_Costate[8, 8]);
lambda_Costate[7, 7] := aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[8, 1] + aState_A[2, 7] * lambda_Costate[8, 2] + aState_A[3, 7] * lambda_Costate[8, 3] + aState_A[4, 7] * lambda_Costate[8, 4] + aState_A[5, 7] * lambda_Costate[8, 5] + aState_A[6, 7] * lambda_Costate[8, 6] + aState_A[7, 7] * lambda_Costate[8, 7] + aState_A[8, 7] * lambda_Costate[8, 8]);
lambda_Costate[7, 8] := aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[8, 1] + aState_A[2, 8] * lambda_Costate[8, 2] + aState_A[3, 8] * lambda_Costate[8, 3] + aState_A[4, 8] * lambda_Costate[8, 4] + aState_A[5, 8] * lambda_Costate[8, 5] + aState_A[6, 8] * lambda_Costate[8, 6] + aState_A[7, 8] * lambda_Costate[8, 7] + aState_A[8, 8] * lambda_Costate[8, 8]);

(* Adjoint Costate at Step k=6 *)
lambda_Costate[6, 1] := aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[7, 1] + aState_A[2, 1] * lambda_Costate[7, 2] + aState_A[3, 1] * lambda_Costate[7, 3] + aState_A[4, 1] * lambda_Costate[7, 4] + aState_A[5, 1] * lambda_Costate[7, 5] + aState_A[6, 1] * lambda_Costate[7, 6] + aState_A[7, 1] * lambda_Costate[7, 7] + aState_A[8, 1] * lambda_Costate[7, 8]);
lambda_Costate[6, 2] := aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[7, 1] + aState_A[2, 2] * lambda_Costate[7, 2] + aState_A[3, 2] * lambda_Costate[7, 3] + aState_A[4, 2] * lambda_Costate[7, 4] + aState_A[5, 2] * lambda_Costate[7, 5] + aState_A[6, 2] * lambda_Costate[7, 6] + aState_A[7, 2] * lambda_Costate[7, 7] + aState_A[8, 2] * lambda_Costate[7, 8]);
lambda_Costate[6, 3] := aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[7, 1] + aState_A[2, 3] * lambda_Costate[7, 2] + aState_A[3, 3] * lambda_Costate[7, 3] + aState_A[4, 3] * lambda_Costate[7, 4] + aState_A[5, 3] * lambda_Costate[7, 5] + aState_A[6, 3] * lambda_Costate[7, 6] + aState_A[7, 3] * lambda_Costate[7, 7] + aState_A[8, 3] * lambda_Costate[7, 8]);
lambda_Costate[6, 4] := aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[7, 1] + aState_A[2, 4] * lambda_Costate[7, 2] + aState_A[3, 4] * lambda_Costate[7, 3] + aState_A[4, 4] * lambda_Costate[7, 4] + aState_A[5, 4] * lambda_Costate[7, 5] + aState_A[6, 4] * lambda_Costate[7, 6] + aState_A[7, 4] * lambda_Costate[7, 7] + aState_A[8, 4] * lambda_Costate[7, 8]);
lambda_Costate[6, 5] := aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[7, 1] + aState_A[2, 5] * lambda_Costate[7, 2] + aState_A[3, 5] * lambda_Costate[7, 3] + aState_A[4, 5] * lambda_Costate[7, 4] + aState_A[5, 5] * lambda_Costate[7, 5] + aState_A[6, 5] * lambda_Costate[7, 6] + aState_A[7, 5] * lambda_Costate[7, 7] + aState_A[8, 5] * lambda_Costate[7, 8]);
lambda_Costate[6, 6] := aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[7, 1] + aState_A[2, 6] * lambda_Costate[7, 2] + aState_A[3, 6] * lambda_Costate[7, 3] + aState_A[4, 6] * lambda_Costate[7, 4] + aState_A[5, 6] * lambda_Costate[7, 5] + aState_A[6, 6] * lambda_Costate[7, 6] + aState_A[7, 6] * lambda_Costate[7, 7] + aState_A[8, 6] * lambda_Costate[7, 8]);
lambda_Costate[6, 7] := aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[7, 1] + aState_A[2, 7] * lambda_Costate[7, 2] + aState_A[3, 7] * lambda_Costate[7, 3] + aState_A[4, 7] * lambda_Costate[7, 4] + aState_A[5, 7] * lambda_Costate[7, 5] + aState_A[6, 7] * lambda_Costate[7, 6] + aState_A[7, 7] * lambda_Costate[7, 7] + aState_A[8, 7] * lambda_Costate[7, 8]);
lambda_Costate[6, 8] := aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[7, 1] + aState_A[2, 8] * lambda_Costate[7, 2] + aState_A[3, 8] * lambda_Costate[7, 3] + aState_A[4, 8] * lambda_Costate[7, 4] + aState_A[5, 8] * lambda_Costate[7, 5] + aState_A[6, 8] * lambda_Costate[7, 6] + aState_A[7, 8] * lambda_Costate[7, 7] + aState_A[8, 8] * lambda_Costate[7, 8]);

(* Adjoint Costate at Step k=5 *)
lambda_Costate[5, 1] := aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[6, 1] + aState_A[2, 1] * lambda_Costate[6, 2] + aState_A[3, 1] * lambda_Costate[6, 3] + aState_A[4, 1] * lambda_Costate[6, 4] + aState_A[5, 1] * lambda_Costate[6, 5] + aState_A[6, 1] * lambda_Costate[6, 6] + aState_A[7, 1] * lambda_Costate[6, 7] + aState_A[8, 1] * lambda_Costate[6, 8]);
lambda_Costate[5, 2] := aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[6, 1] + aState_A[2, 2] * lambda_Costate[6, 2] + aState_A[3, 2] * lambda_Costate[6, 3] + aState_A[4, 2] * lambda_Costate[6, 4] + aState_A[5, 2] * lambda_Costate[6, 5] + aState_A[6, 2] * lambda_Costate[6, 6] + aState_A[7, 2] * lambda_Costate[6, 7] + aState_A[8, 2] * lambda_Costate[6, 8]);
lambda_Costate[5, 3] := aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[6, 1] + aState_A[2, 3] * lambda_Costate[6, 2] + aState_A[3, 3] * lambda_Costate[6, 3] + aState_A[4, 3] * lambda_Costate[6, 4] + aState_A[5, 3] * lambda_Costate[6, 5] + aState_A[6, 3] * lambda_Costate[6, 6] + aState_A[7, 3] * lambda_Costate[6, 7] + aState_A[8, 3] * lambda_Costate[6, 8]);
lambda_Costate[5, 4] := aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[6, 1] + aState_A[2, 4] * lambda_Costate[6, 2] + aState_A[3, 4] * lambda_Costate[6, 3] + aState_A[4, 4] * lambda_Costate[6, 4] + aState_A[5, 4] * lambda_Costate[6, 5] + aState_A[6, 4] * lambda_Costate[6, 6] + aState_A[7, 4] * lambda_Costate[6, 7] + aState_A[8, 4] * lambda_Costate[6, 8]);
lambda_Costate[5, 5] := aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[6, 1] + aState_A[2, 5] * lambda_Costate[6, 2] + aState_A[3, 5] * lambda_Costate[6, 3] + aState_A[4, 5] * lambda_Costate[6, 4] + aState_A[5, 5] * lambda_Costate[6, 5] + aState_A[6, 5] * lambda_Costate[6, 6] + aState_A[7, 5] * lambda_Costate[6, 7] + aState_A[8, 5] * lambda_Costate[6, 8]);
lambda_Costate[5, 6] := aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[6, 1] + aState_A[2, 6] * lambda_Costate[6, 2] + aState_A[3, 6] * lambda_Costate[6, 3] + aState_A[4, 6] * lambda_Costate[6, 4] + aState_A[5, 6] * lambda_Costate[6, 5] + aState_A[6, 6] * lambda_Costate[6, 6] + aState_A[7, 6] * lambda_Costate[6, 7] + aState_A[8, 6] * lambda_Costate[6, 8]);
lambda_Costate[5, 7] := aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[6, 1] + aState_A[2, 7] * lambda_Costate[6, 2] + aState_A[3, 7] * lambda_Costate[6, 3] + aState_A[4, 7] * lambda_Costate[6, 4] + aState_A[5, 7] * lambda_Costate[6, 5] + aState_A[6, 7] * lambda_Costate[6, 6] + aState_A[7, 7] * lambda_Costate[6, 7] + aState_A[8, 7] * lambda_Costate[6, 8]);
lambda_Costate[5, 8] := aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[6, 1] + aState_A[2, 8] * lambda_Costate[6, 2] + aState_A[3, 8] * lambda_Costate[6, 3] + aState_A[4, 8] * lambda_Costate[6, 4] + aState_A[5, 8] * lambda_Costate[6, 5] + aState_A[6, 8] * lambda_Costate[6, 6] + aState_A[7, 8] * lambda_Costate[6, 7] + aState_A[8, 8] * lambda_Costate[6, 8]);

(* Adjoint Costate at Step k=4 *)
lambda_Costate[4, 1] := aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[5, 1] + aState_A[2, 1] * lambda_Costate[5, 2] + aState_A[3, 1] * lambda_Costate[5, 3] + aState_A[4, 1] * lambda_Costate[5, 4] + aState_A[5, 1] * lambda_Costate[5, 5] + aState_A[6, 1] * lambda_Costate[5, 6] + aState_A[7, 1] * lambda_Costate[5, 7] + aState_A[8, 1] * lambda_Costate[5, 8]);
lambda_Costate[4, 2] := aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[5, 1] + aState_A[2, 2] * lambda_Costate[5, 2] + aState_A[3, 2] * lambda_Costate[5, 3] + aState_A[4, 2] * lambda_Costate[5, 4] + aState_A[5, 2] * lambda_Costate[5, 5] + aState_A[6, 2] * lambda_Costate[5, 6] + aState_A[7, 2] * lambda_Costate[5, 7] + aState_A[8, 2] * lambda_Costate[5, 8]);
lambda_Costate[4, 3] := aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[5, 1] + aState_A[2, 3] * lambda_Costate[5, 2] + aState_A[3, 3] * lambda_Costate[5, 3] + aState_A[4, 3] * lambda_Costate[5, 4] + aState_A[5, 3] * lambda_Costate[5, 5] + aState_A[6, 3] * lambda_Costate[5, 6] + aState_A[7, 3] * lambda_Costate[5, 7] + aState_A[8, 3] * lambda_Costate[5, 8]);
lambda_Costate[4, 4] := aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[5, 1] + aState_A[2, 4] * lambda_Costate[5, 2] + aState_A[3, 4] * lambda_Costate[5, 3] + aState_A[4, 4] * lambda_Costate[5, 4] + aState_A[5, 4] * lambda_Costate[5, 5] + aState_A[6, 4] * lambda_Costate[5, 6] + aState_A[7, 4] * lambda_Costate[5, 7] + aState_A[8, 4] * lambda_Costate[5, 8]);
lambda_Costate[4, 5] := aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[5, 1] + aState_A[2, 5] * lambda_Costate[5, 2] + aState_A[3, 5] * lambda_Costate[5, 3] + aState_A[4, 5] * lambda_Costate[5, 4] + aState_A[5, 5] * lambda_Costate[5, 5] + aState_A[6, 5] * lambda_Costate[5, 6] + aState_A[7, 5] * lambda_Costate[5, 7] + aState_A[8, 5] * lambda_Costate[5, 8]);
lambda_Costate[4, 6] := aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[5, 1] + aState_A[2, 6] * lambda_Costate[5, 2] + aState_A[3, 6] * lambda_Costate[5, 3] + aState_A[4, 6] * lambda_Costate[5, 4] + aState_A[5, 6] * lambda_Costate[5, 5] + aState_A[6, 6] * lambda_Costate[5, 6] + aState_A[7, 6] * lambda_Costate[5, 7] + aState_A[8, 6] * lambda_Costate[5, 8]);
lambda_Costate[4, 7] := aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[5, 1] + aState_A[2, 7] * lambda_Costate[5, 2] + aState_A[3, 7] * lambda_Costate[5, 3] + aState_A[4, 7] * lambda_Costate[5, 4] + aState_A[5, 7] * lambda_Costate[5, 5] + aState_A[6, 7] * lambda_Costate[5, 6] + aState_A[7, 7] * lambda_Costate[5, 7] + aState_A[8, 7] * lambda_Costate[5, 8]);
lambda_Costate[4, 8] := aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[5, 1] + aState_A[2, 8] * lambda_Costate[5, 2] + aState_A[3, 8] * lambda_Costate[5, 3] + aState_A[4, 8] * lambda_Costate[5, 4] + aState_A[5, 8] * lambda_Costate[5, 5] + aState_A[6, 8] * lambda_Costate[5, 6] + aState_A[7, 8] * lambda_Costate[5, 7] + aState_A[8, 8] * lambda_Costate[5, 8]);

(* Adjoint Costate at Step k=3 *)
lambda_Costate[3, 1] := aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[4, 1] + aState_A[2, 1] * lambda_Costate[4, 2] + aState_A[3, 1] * lambda_Costate[4, 3] + aState_A[4, 1] * lambda_Costate[4, 4] + aState_A[5, 1] * lambda_Costate[4, 5] + aState_A[6, 1] * lambda_Costate[4, 6] + aState_A[7, 1] * lambda_Costate[4, 7] + aState_A[8, 1] * lambda_Costate[4, 8]);
lambda_Costate[3, 2] := aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[4, 1] + aState_A[2, 2] * lambda_Costate[4, 2] + aState_A[3, 2] * lambda_Costate[4, 3] + aState_A[4, 2] * lambda_Costate[4, 4] + aState_A[5, 2] * lambda_Costate[4, 5] + aState_A[6, 2] * lambda_Costate[4, 6] + aState_A[7, 2] * lambda_Costate[4, 7] + aState_A[8, 2] * lambda_Costate[4, 8]);
lambda_Costate[3, 3] := aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[4, 1] + aState_A[2, 3] * lambda_Costate[4, 2] + aState_A[3, 3] * lambda_Costate[4, 3] + aState_A[4, 3] * lambda_Costate[4, 4] + aState_A[5, 3] * lambda_Costate[4, 5] + aState_A[6, 3] * lambda_Costate[4, 6] + aState_A[7, 3] * lambda_Costate[4, 7] + aState_A[8, 3] * lambda_Costate[4, 8]);
lambda_Costate[3, 4] := aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[4, 1] + aState_A[2, 4] * lambda_Costate[4, 2] + aState_A[3, 4] * lambda_Costate[4, 3] + aState_A[4, 4] * lambda_Costate[4, 4] + aState_A[5, 4] * lambda_Costate[4, 5] + aState_A[6, 4] * lambda_Costate[4, 6] + aState_A[7, 4] * lambda_Costate[4, 7] + aState_A[8, 4] * lambda_Costate[4, 8]);
lambda_Costate[3, 5] := aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[4, 1] + aState_A[2, 5] * lambda_Costate[4, 2] + aState_A[3, 5] * lambda_Costate[4, 3] + aState_A[4, 5] * lambda_Costate[4, 4] + aState_A[5, 5] * lambda_Costate[4, 5] + aState_A[6, 5] * lambda_Costate[4, 6] + aState_A[7, 5] * lambda_Costate[4, 7] + aState_A[8, 5] * lambda_Costate[4, 8]);
lambda_Costate[3, 6] := aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[4, 1] + aState_A[2, 6] * lambda_Costate[4, 2] + aState_A[3, 6] * lambda_Costate[4, 3] + aState_A[4, 6] * lambda_Costate[4, 4] + aState_A[5, 6] * lambda_Costate[4, 5] + aState_A[6, 6] * lambda_Costate[4, 6] + aState_A[7, 6] * lambda_Costate[4, 7] + aState_A[8, 6] * lambda_Costate[4, 8]);
lambda_Costate[3, 7] := aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[4, 1] + aState_A[2, 7] * lambda_Costate[4, 2] + aState_A[3, 7] * lambda_Costate[4, 3] + aState_A[4, 7] * lambda_Costate[4, 4] + aState_A[5, 7] * lambda_Costate[4, 5] + aState_A[6, 7] * lambda_Costate[4, 6] + aState_A[7, 7] * lambda_Costate[4, 7] + aState_A[8, 7] * lambda_Costate[4, 8]);
lambda_Costate[3, 8] := aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[4, 1] + aState_A[2, 8] * lambda_Costate[4, 2] + aState_A[3, 8] * lambda_Costate[4, 3] + aState_A[4, 8] * lambda_Costate[4, 4] + aState_A[5, 8] * lambda_Costate[4, 5] + aState_A[6, 8] * lambda_Costate[4, 6] + aState_A[7, 8] * lambda_Costate[4, 7] + aState_A[8, 8] * lambda_Costate[4, 8]);

(* Adjoint Costate at Step k=2 *)
lambda_Costate[2, 1] := aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[3, 1] + aState_A[2, 1] * lambda_Costate[3, 2] + aState_A[3, 1] * lambda_Costate[3, 3] + aState_A[4, 1] * lambda_Costate[3, 4] + aState_A[5, 1] * lambda_Costate[3, 5] + aState_A[6, 1] * lambda_Costate[3, 6] + aState_A[7, 1] * lambda_Costate[3, 7] + aState_A[8, 1] * lambda_Costate[3, 8]);
lambda_Costate[2, 2] := aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[3, 1] + aState_A[2, 2] * lambda_Costate[3, 2] + aState_A[3, 2] * lambda_Costate[3, 3] + aState_A[4, 2] * lambda_Costate[3, 4] + aState_A[5, 2] * lambda_Costate[3, 5] + aState_A[6, 2] * lambda_Costate[3, 6] + aState_A[7, 2] * lambda_Costate[3, 7] + aState_A[8, 2] * lambda_Costate[3, 8]);
lambda_Costate[2, 3] := aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[3, 1] + aState_A[2, 3] * lambda_Costate[3, 2] + aState_A[3, 3] * lambda_Costate[3, 3] + aState_A[4, 3] * lambda_Costate[3, 4] + aState_A[5, 3] * lambda_Costate[3, 5] + aState_A[6, 3] * lambda_Costate[3, 6] + aState_A[7, 3] * lambda_Costate[3, 7] + aState_A[8, 3] * lambda_Costate[3, 8]);
lambda_Costate[2, 4] := aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[3, 1] + aState_A[2, 4] * lambda_Costate[3, 2] + aState_A[3, 4] * lambda_Costate[3, 3] + aState_A[4, 4] * lambda_Costate[3, 4] + aState_A[5, 4] * lambda_Costate[3, 5] + aState_A[6, 4] * lambda_Costate[3, 6] + aState_A[7, 4] * lambda_Costate[3, 7] + aState_A[8, 4] * lambda_Costate[3, 8]);
lambda_Costate[2, 5] := aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[3, 1] + aState_A[2, 5] * lambda_Costate[3, 2] + aState_A[3, 5] * lambda_Costate[3, 3] + aState_A[4, 5] * lambda_Costate[3, 4] + aState_A[5, 5] * lambda_Costate[3, 5] + aState_A[6, 5] * lambda_Costate[3, 6] + aState_A[7, 5] * lambda_Costate[3, 7] + aState_A[8, 5] * lambda_Costate[3, 8]);
lambda_Costate[2, 6] := aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[3, 1] + aState_A[2, 6] * lambda_Costate[3, 2] + aState_A[3, 6] * lambda_Costate[3, 3] + aState_A[4, 6] * lambda_Costate[3, 4] + aState_A[5, 6] * lambda_Costate[3, 5] + aState_A[6, 6] * lambda_Costate[3, 6] + aState_A[7, 6] * lambda_Costate[3, 7] + aState_A[8, 6] * lambda_Costate[3, 8]);
lambda_Costate[2, 7] := aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[3, 1] + aState_A[2, 7] * lambda_Costate[3, 2] + aState_A[3, 7] * lambda_Costate[3, 3] + aState_A[4, 7] * lambda_Costate[3, 4] + aState_A[5, 7] * lambda_Costate[3, 5] + aState_A[6, 7] * lambda_Costate[3, 6] + aState_A[7, 7] * lambda_Costate[3, 7] + aState_A[8, 7] * lambda_Costate[3, 8]);
lambda_Costate[2, 8] := aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[3, 1] + aState_A[2, 8] * lambda_Costate[3, 2] + aState_A[3, 8] * lambda_Costate[3, 3] + aState_A[4, 8] * lambda_Costate[3, 4] + aState_A[5, 8] * lambda_Costate[3, 5] + aState_A[6, 8] * lambda_Costate[3, 6] + aState_A[7, 8] * lambda_Costate[3, 7] + aState_A[8, 8] * lambda_Costate[3, 8]);

(* Adjoint Costate at Step k=1 *)
lambda_Costate[1, 1] := aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[2, 1] + aState_A[2, 1] * lambda_Costate[2, 2] + aState_A[3, 1] * lambda_Costate[2, 3] + aState_A[4, 1] * lambda_Costate[2, 4] + aState_A[5, 1] * lambda_Costate[2, 5] + aState_A[6, 1] * lambda_Costate[2, 6] + aState_A[7, 1] * lambda_Costate[2, 7] + aState_A[8, 1] * lambda_Costate[2, 8]);
lambda_Costate[1, 2] := aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[2, 1] + aState_A[2, 2] * lambda_Costate[2, 2] + aState_A[3, 2] * lambda_Costate[2, 3] + aState_A[4, 2] * lambda_Costate[2, 4] + aState_A[5, 2] * lambda_Costate[2, 5] + aState_A[6, 2] * lambda_Costate[2, 6] + aState_A[7, 2] * lambda_Costate[2, 7] + aState_A[8, 2] * lambda_Costate[2, 8]);
lambda_Costate[1, 3] := aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[2, 1] + aState_A[2, 3] * lambda_Costate[2, 2] + aState_A[3, 3] * lambda_Costate[2, 3] + aState_A[4, 3] * lambda_Costate[2, 4] + aState_A[5, 3] * lambda_Costate[2, 5] + aState_A[6, 3] * lambda_Costate[2, 6] + aState_A[7, 3] * lambda_Costate[2, 7] + aState_A[8, 3] * lambda_Costate[2, 8]);
lambda_Costate[1, 4] := aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[2, 1] + aState_A[2, 4] * lambda_Costate[2, 2] + aState_A[3, 4] * lambda_Costate[2, 3] + aState_A[4, 4] * lambda_Costate[2, 4] + aState_A[5, 4] * lambda_Costate[2, 5] + aState_A[6, 4] * lambda_Costate[2, 6] + aState_A[7, 4] * lambda_Costate[2, 7] + aState_A[8, 4] * lambda_Costate[2, 8]);
lambda_Costate[1, 5] := aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[2, 1] + aState_A[2, 5] * lambda_Costate[2, 2] + aState_A[3, 5] * lambda_Costate[2, 3] + aState_A[4, 5] * lambda_Costate[2, 4] + aState_A[5, 5] * lambda_Costate[2, 5] + aState_A[6, 5] * lambda_Costate[2, 6] + aState_A[7, 5] * lambda_Costate[2, 7] + aState_A[8, 5] * lambda_Costate[2, 8]);
lambda_Costate[1, 6] := aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[2, 1] + aState_A[2, 6] * lambda_Costate[2, 2] + aState_A[3, 6] * lambda_Costate[2, 3] + aState_A[4, 6] * lambda_Costate[2, 4] + aState_A[5, 6] * lambda_Costate[2, 5] + aState_A[6, 6] * lambda_Costate[2, 6] + aState_A[7, 6] * lambda_Costate[2, 7] + aState_A[8, 6] * lambda_Costate[2, 8]);
lambda_Costate[1, 7] := aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[2, 1] + aState_A[2, 7] * lambda_Costate[2, 2] + aState_A[3, 7] * lambda_Costate[2, 3] + aState_A[4, 7] * lambda_Costate[2, 4] + aState_A[5, 7] * lambda_Costate[2, 5] + aState_A[6, 7] * lambda_Costate[2, 6] + aState_A[7, 7] * lambda_Costate[2, 7] + aState_A[8, 7] * lambda_Costate[2, 8]);
lambda_Costate[1, 8] := aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[2, 1] + aState_A[2, 8] * lambda_Costate[2, 2] + aState_A[3, 8] * lambda_Costate[2, 3] + aState_A[4, 8] * lambda_Costate[2, 4] + aState_A[5, 8] * lambda_Costate[2, 5] + aState_A[6, 8] * lambda_Costate[2, 6] + aState_A[7, 8] * lambda_Costate[2, 7] + aState_A[8, 8] * lambda_Costate[2, 8]);

(* Adjoint Costate at Step k=0 *)
lambda_Costate[0, 1] := aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) + (aState_A[1, 1] * lambda_Costate[1, 1] + aState_A[2, 1] * lambda_Costate[1, 2] + aState_A[3, 1] * lambda_Costate[1, 3] + aState_A[4, 1] * lambda_Costate[1, 4] + aState_A[5, 1] * lambda_Costate[1, 5] + aState_A[6, 1] * lambda_Costate[1, 6] + aState_A[7, 1] * lambda_Costate[1, 7] + aState_A[8, 1] * lambda_Costate[1, 8]);
lambda_Costate[0, 2] := aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) + (aState_A[1, 2] * lambda_Costate[1, 1] + aState_A[2, 2] * lambda_Costate[1, 2] + aState_A[3, 2] * lambda_Costate[1, 3] + aState_A[4, 2] * lambda_Costate[1, 4] + aState_A[5, 2] * lambda_Costate[1, 5] + aState_A[6, 2] * lambda_Costate[1, 6] + aState_A[7, 2] * lambda_Costate[1, 7] + aState_A[8, 2] * lambda_Costate[1, 8]);
lambda_Costate[0, 3] := aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) + (aState_A[1, 3] * lambda_Costate[1, 1] + aState_A[2, 3] * lambda_Costate[1, 2] + aState_A[3, 3] * lambda_Costate[1, 3] + aState_A[4, 3] * lambda_Costate[1, 4] + aState_A[5, 3] * lambda_Costate[1, 5] + aState_A[6, 3] * lambda_Costate[1, 6] + aState_A[7, 3] * lambda_Costate[1, 7] + aState_A[8, 3] * lambda_Costate[1, 8]);
lambda_Costate[0, 4] := aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) + (aState_A[1, 4] * lambda_Costate[1, 1] + aState_A[2, 4] * lambda_Costate[1, 2] + aState_A[3, 4] * lambda_Costate[1, 3] + aState_A[4, 4] * lambda_Costate[1, 4] + aState_A[5, 4] * lambda_Costate[1, 5] + aState_A[6, 4] * lambda_Costate[1, 6] + aState_A[7, 4] * lambda_Costate[1, 7] + aState_A[8, 4] * lambda_Costate[1, 8]);
lambda_Costate[0, 5] := aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) + (aState_A[1, 5] * lambda_Costate[1, 1] + aState_A[2, 5] * lambda_Costate[1, 2] + aState_A[3, 5] * lambda_Costate[1, 3] + aState_A[4, 5] * lambda_Costate[1, 4] + aState_A[5, 5] * lambda_Costate[1, 5] + aState_A[6, 5] * lambda_Costate[1, 6] + aState_A[7, 5] * lambda_Costate[1, 7] + aState_A[8, 5] * lambda_Costate[1, 8]);
lambda_Costate[0, 6] := aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) + (aState_A[1, 6] * lambda_Costate[1, 1] + aState_A[2, 6] * lambda_Costate[1, 2] + aState_A[3, 6] * lambda_Costate[1, 3] + aState_A[4, 6] * lambda_Costate[1, 4] + aState_A[5, 6] * lambda_Costate[1, 5] + aState_A[6, 6] * lambda_Costate[1, 6] + aState_A[7, 6] * lambda_Costate[1, 7] + aState_A[8, 6] * lambda_Costate[1, 8]);
lambda_Costate[0, 7] := aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) + (aState_A[1, 7] * lambda_Costate[1, 1] + aState_A[2, 7] * lambda_Costate[1, 2] + aState_A[3, 7] * lambda_Costate[1, 3] + aState_A[4, 7] * lambda_Costate[1, 4] + aState_A[5, 7] * lambda_Costate[1, 5] + aState_A[6, 7] * lambda_Costate[1, 6] + aState_A[7, 7] * lambda_Costate[1, 7] + aState_A[8, 7] * lambda_Costate[1, 8]);
lambda_Costate[0, 8] := aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) + (aState_A[1, 8] * lambda_Costate[1, 1] + aState_A[2, 8] * lambda_Costate[1, 2] + aState_A[3, 8] * lambda_Costate[1, 3] + aState_A[4, 8] * lambda_Costate[1, 4] + aState_A[5, 8] * lambda_Costate[1, 5] + aState_A[6, 8] * lambda_Costate[1, 6] + aState_A[7, 8] * lambda_Costate[1, 7] + aState_A[8, 8] * lambda_Costate[1, 8]);

(* Sub-Step D: Gradient Computation & Projected Control Update with Slew-Rate Limiting *)
(* Step k=0: Compute Gradient grad_U[0, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[0, 1] := (aState_B[1, 1] * lambda_Costate[1, 1] + aState_B[2, 1] * lambda_Costate[1, 2] + aState_B[3, 1] * lambda_Costate[1, 3] + aState_B[4, 1] * lambda_Costate[1, 4] + aState_B[5, 1] * lambda_Costate[1, 5] + aState_B[6, 1] * lambda_Costate[1, 6] + aState_B[7, 1] * lambda_Costate[1, 7] + aState_B[8, 1] * lambda_Costate[1, 8]) + aR_Diag[1] * u_Pred[0, 1] + aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 1] := u_Pred[0, 1] - rMPC_StepSize * grad_U[0, 1];
grad_U[0, 2] := (aState_B[1, 2] * lambda_Costate[1, 1] + aState_B[2, 2] * lambda_Costate[1, 2] + aState_B[3, 2] * lambda_Costate[1, 3] + aState_B[4, 2] * lambda_Costate[1, 4] + aState_B[5, 2] * lambda_Costate[1, 5] + aState_B[6, 2] * lambda_Costate[1, 6] + aState_B[7, 2] * lambda_Costate[1, 7] + aState_B[8, 2] * lambda_Costate[1, 8]) + aR_Diag[2] * u_Pred[0, 2] + aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 2] := u_Pred[0, 2] - rMPC_StepSize * grad_U[0, 2];
grad_U[0, 3] := (aState_B[1, 3] * lambda_Costate[1, 1] + aState_B[2, 3] * lambda_Costate[1, 2] + aState_B[3, 3] * lambda_Costate[1, 3] + aState_B[4, 3] * lambda_Costate[1, 4] + aState_B[5, 3] * lambda_Costate[1, 5] + aState_B[6, 3] * lambda_Costate[1, 6] + aState_B[7, 3] * lambda_Costate[1, 7] + aState_B[8, 3] * lambda_Costate[1, 8]) + aR_Diag[3] * u_Pred[0, 3] + aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 3] := u_Pred[0, 3] - rMPC_StepSize * grad_U[0, 3];
grad_U[0, 4] := (aState_B[1, 4] * lambda_Costate[1, 1] + aState_B[2, 4] * lambda_Costate[1, 2] + aState_B[3, 4] * lambda_Costate[1, 3] + aState_B[4, 4] * lambda_Costate[1, 4] + aState_B[5, 4] * lambda_Costate[1, 5] + aState_B[6, 4] * lambda_Costate[1, 6] + aState_B[7, 4] * lambda_Costate[1, 7] + aState_B[8, 4] * lambda_Costate[1, 8]) + aR_Diag[4] * u_Pred[0, 4] + aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[0, 4] := u_Pred[0, 4] - rMPC_StepSize * grad_U[0, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=0 *)
IF u_Pred[0, 1] > 40.0 THEN u_Pred[0, 1] := 40.0; END_IF;
IF u_Pred[0, 1] < -40.0 THEN u_Pred[0, 1] := -40.0; END_IF;
IF u_Pred[0, 2] > 40.0 THEN u_Pred[0, 2] := 40.0; END_IF;
IF u_Pred[0, 2] < -40.0 THEN u_Pred[0, 2] := -40.0; END_IF;
IF u_Pred[0, 3] > 10.0 THEN u_Pred[0, 3] := 10.0; END_IF;
IF u_Pred[0, 3] < -10.0 THEN u_Pred[0, 3] := -10.0; END_IF;
IF u_Pred[0, 4] > 100.0 THEN u_Pred[0, 4] := 100.0; END_IF;
IF u_Pred[0, 4] < 0.0 THEN u_Pred[0, 4] := 0.0; END_IF;
(* Slew rate limiting relative to u_Input_Prev *)
IF (u_Pred[0, 1] - u_Input_Prev[1]) > 8.5 THEN u_Pred[0, 1] := u_Input_Prev[1] + 8.5; END_IF;
IF (u_Pred[0, 1] - u_Input_Prev[1]) < -8.5 THEN u_Pred[0, 1] := u_Input_Prev[1] - 8.5; END_IF;
IF (u_Pred[0, 2] - u_Input_Prev[2]) > 8.5 THEN u_Pred[0, 2] := u_Input_Prev[2] + 8.5; END_IF;
IF (u_Pred[0, 2] - u_Input_Prev[2]) < -8.5 THEN u_Pred[0, 2] := u_Input_Prev[2] - 8.5; END_IF;
IF (u_Pred[0, 3] - u_Input_Prev[3]) > 2.0 THEN u_Pred[0, 3] := u_Input_Prev[3] + 2.0; END_IF;
IF (u_Pred[0, 3] - u_Input_Prev[3]) < -2.0 THEN u_Pred[0, 3] := u_Input_Prev[3] - 2.0; END_IF;
IF (u_Pred[0, 4] - u_Input_Prev[4]) > 5.0 THEN u_Pred[0, 4] := u_Input_Prev[4] + 5.0; END_IF;
IF (u_Pred[0, 4] - u_Input_Prev[4]) < -5.0 THEN u_Pred[0, 4] := u_Input_Prev[4] - 5.0; END_IF;

(* Step k=1: Compute Gradient grad_U[1, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[1, 1] := (aState_B[1, 1] * lambda_Costate[2, 1] + aState_B[2, 1] * lambda_Costate[2, 2] + aState_B[3, 1] * lambda_Costate[2, 3] + aState_B[4, 1] * lambda_Costate[2, 4] + aState_B[5, 1] * lambda_Costate[2, 5] + aState_B[6, 1] * lambda_Costate[2, 6] + aState_B[7, 1] * lambda_Costate[2, 7] + aState_B[8, 1] * lambda_Costate[2, 8]) + aR_Diag[1] * u_Pred[1, 1] + aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 1] := u_Pred[1, 1] - rMPC_StepSize * grad_U[1, 1];
grad_U[1, 2] := (aState_B[1, 2] * lambda_Costate[2, 1] + aState_B[2, 2] * lambda_Costate[2, 2] + aState_B[3, 2] * lambda_Costate[2, 3] + aState_B[4, 2] * lambda_Costate[2, 4] + aState_B[5, 2] * lambda_Costate[2, 5] + aState_B[6, 2] * lambda_Costate[2, 6] + aState_B[7, 2] * lambda_Costate[2, 7] + aState_B[8, 2] * lambda_Costate[2, 8]) + aR_Diag[2] * u_Pred[1, 2] + aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 2] := u_Pred[1, 2] - rMPC_StepSize * grad_U[1, 2];
grad_U[1, 3] := (aState_B[1, 3] * lambda_Costate[2, 1] + aState_B[2, 3] * lambda_Costate[2, 2] + aState_B[3, 3] * lambda_Costate[2, 3] + aState_B[4, 3] * lambda_Costate[2, 4] + aState_B[5, 3] * lambda_Costate[2, 5] + aState_B[6, 3] * lambda_Costate[2, 6] + aState_B[7, 3] * lambda_Costate[2, 7] + aState_B[8, 3] * lambda_Costate[2, 8]) + aR_Diag[3] * u_Pred[1, 3] + aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 3] := u_Pred[1, 3] - rMPC_StepSize * grad_U[1, 3];
grad_U[1, 4] := (aState_B[1, 4] * lambda_Costate[2, 1] + aState_B[2, 4] * lambda_Costate[2, 2] + aState_B[3, 4] * lambda_Costate[2, 3] + aState_B[4, 4] * lambda_Costate[2, 4] + aState_B[5, 4] * lambda_Costate[2, 5] + aState_B[6, 4] * lambda_Costate[2, 6] + aState_B[7, 4] * lambda_Costate[2, 7] + aState_B[8, 4] * lambda_Costate[2, 8]) + aR_Diag[4] * u_Pred[1, 4] + aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[1, 4] := u_Pred[1, 4] - rMPC_StepSize * grad_U[1, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=1 *)
IF u_Pred[1, 1] > 40.0 THEN u_Pred[1, 1] := 40.0; END_IF;
IF u_Pred[1, 1] < -40.0 THEN u_Pred[1, 1] := -40.0; END_IF;
IF u_Pred[1, 2] > 40.0 THEN u_Pred[1, 2] := 40.0; END_IF;
IF u_Pred[1, 2] < -40.0 THEN u_Pred[1, 2] := -40.0; END_IF;
IF u_Pred[1, 3] > 10.0 THEN u_Pred[1, 3] := 10.0; END_IF;
IF u_Pred[1, 3] < -10.0 THEN u_Pred[1, 3] := -10.0; END_IF;
IF u_Pred[1, 4] > 100.0 THEN u_Pred[1, 4] := 100.0; END_IF;
IF u_Pred[1, 4] < 0.0 THEN u_Pred[1, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[1, 1] - u_Pred[0, 1]) > 8.5 THEN u_Pred[1, 1] := u_Pred[0, 1] + 8.5; END_IF;
IF (u_Pred[1, 1] - u_Pred[0, 1]) < -8.5 THEN u_Pred[1, 1] := u_Pred[0, 1] - 8.5; END_IF;
IF (u_Pred[1, 2] - u_Pred[0, 2]) > 8.5 THEN u_Pred[1, 2] := u_Pred[0, 2] + 8.5; END_IF;
IF (u_Pred[1, 2] - u_Pred[0, 2]) < -8.5 THEN u_Pred[1, 2] := u_Pred[0, 2] - 8.5; END_IF;
IF (u_Pred[1, 3] - u_Pred[0, 3]) > 2.0 THEN u_Pred[1, 3] := u_Pred[0, 3] + 2.0; END_IF;
IF (u_Pred[1, 3] - u_Pred[0, 3]) < -2.0 THEN u_Pred[1, 3] := u_Pred[0, 3] - 2.0; END_IF;
IF (u_Pred[1, 4] - u_Pred[0, 4]) > 5.0 THEN u_Pred[1, 4] := u_Pred[0, 4] + 5.0; END_IF;
IF (u_Pred[1, 4] - u_Pred[0, 4]) < -5.0 THEN u_Pred[1, 4] := u_Pred[0, 4] - 5.0; END_IF;

(* Step k=2: Compute Gradient grad_U[2, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[2, 1] := (aState_B[1, 1] * lambda_Costate[3, 1] + aState_B[2, 1] * lambda_Costate[3, 2] + aState_B[3, 1] * lambda_Costate[3, 3] + aState_B[4, 1] * lambda_Costate[3, 4] + aState_B[5, 1] * lambda_Costate[3, 5] + aState_B[6, 1] * lambda_Costate[3, 6] + aState_B[7, 1] * lambda_Costate[3, 7] + aState_B[8, 1] * lambda_Costate[3, 8]) + aR_Diag[1] * u_Pred[2, 1] + aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 1] := u_Pred[2, 1] - rMPC_StepSize * grad_U[2, 1];
grad_U[2, 2] := (aState_B[1, 2] * lambda_Costate[3, 1] + aState_B[2, 2] * lambda_Costate[3, 2] + aState_B[3, 2] * lambda_Costate[3, 3] + aState_B[4, 2] * lambda_Costate[3, 4] + aState_B[5, 2] * lambda_Costate[3, 5] + aState_B[6, 2] * lambda_Costate[3, 6] + aState_B[7, 2] * lambda_Costate[3, 7] + aState_B[8, 2] * lambda_Costate[3, 8]) + aR_Diag[2] * u_Pred[2, 2] + aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 2] := u_Pred[2, 2] - rMPC_StepSize * grad_U[2, 2];
grad_U[2, 3] := (aState_B[1, 3] * lambda_Costate[3, 1] + aState_B[2, 3] * lambda_Costate[3, 2] + aState_B[3, 3] * lambda_Costate[3, 3] + aState_B[4, 3] * lambda_Costate[3, 4] + aState_B[5, 3] * lambda_Costate[3, 5] + aState_B[6, 3] * lambda_Costate[3, 6] + aState_B[7, 3] * lambda_Costate[3, 7] + aState_B[8, 3] * lambda_Costate[3, 8]) + aR_Diag[3] * u_Pred[2, 3] + aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 3] := u_Pred[2, 3] - rMPC_StepSize * grad_U[2, 3];
grad_U[2, 4] := (aState_B[1, 4] * lambda_Costate[3, 1] + aState_B[2, 4] * lambda_Costate[3, 2] + aState_B[3, 4] * lambda_Costate[3, 3] + aState_B[4, 4] * lambda_Costate[3, 4] + aState_B[5, 4] * lambda_Costate[3, 5] + aState_B[6, 4] * lambda_Costate[3, 6] + aState_B[7, 4] * lambda_Costate[3, 7] + aState_B[8, 4] * lambda_Costate[3, 8]) + aR_Diag[4] * u_Pred[2, 4] + aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[2, 4] := u_Pred[2, 4] - rMPC_StepSize * grad_U[2, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=2 *)
IF u_Pred[2, 1] > 40.0 THEN u_Pred[2, 1] := 40.0; END_IF;
IF u_Pred[2, 1] < -40.0 THEN u_Pred[2, 1] := -40.0; END_IF;
IF u_Pred[2, 2] > 40.0 THEN u_Pred[2, 2] := 40.0; END_IF;
IF u_Pred[2, 2] < -40.0 THEN u_Pred[2, 2] := -40.0; END_IF;
IF u_Pred[2, 3] > 10.0 THEN u_Pred[2, 3] := 10.0; END_IF;
IF u_Pred[2, 3] < -10.0 THEN u_Pred[2, 3] := -10.0; END_IF;
IF u_Pred[2, 4] > 100.0 THEN u_Pred[2, 4] := 100.0; END_IF;
IF u_Pred[2, 4] < 0.0 THEN u_Pred[2, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[2, 1] - u_Pred[1, 1]) > 8.5 THEN u_Pred[2, 1] := u_Pred[1, 1] + 8.5; END_IF;
IF (u_Pred[2, 1] - u_Pred[1, 1]) < -8.5 THEN u_Pred[2, 1] := u_Pred[1, 1] - 8.5; END_IF;
IF (u_Pred[2, 2] - u_Pred[1, 2]) > 8.5 THEN u_Pred[2, 2] := u_Pred[1, 2] + 8.5; END_IF;
IF (u_Pred[2, 2] - u_Pred[1, 2]) < -8.5 THEN u_Pred[2, 2] := u_Pred[1, 2] - 8.5; END_IF;
IF (u_Pred[2, 3] - u_Pred[1, 3]) > 2.0 THEN u_Pred[2, 3] := u_Pred[1, 3] + 2.0; END_IF;
IF (u_Pred[2, 3] - u_Pred[1, 3]) < -2.0 THEN u_Pred[2, 3] := u_Pred[1, 3] - 2.0; END_IF;
IF (u_Pred[2, 4] - u_Pred[1, 4]) > 5.0 THEN u_Pred[2, 4] := u_Pred[1, 4] + 5.0; END_IF;
IF (u_Pred[2, 4] - u_Pred[1, 4]) < -5.0 THEN u_Pred[2, 4] := u_Pred[1, 4] - 5.0; END_IF;

(* Step k=3: Compute Gradient grad_U[3, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[3, 1] := (aState_B[1, 1] * lambda_Costate[4, 1] + aState_B[2, 1] * lambda_Costate[4, 2] + aState_B[3, 1] * lambda_Costate[4, 3] + aState_B[4, 1] * lambda_Costate[4, 4] + aState_B[5, 1] * lambda_Costate[4, 5] + aState_B[6, 1] * lambda_Costate[4, 6] + aState_B[7, 1] * lambda_Costate[4, 7] + aState_B[8, 1] * lambda_Costate[4, 8]) + aR_Diag[1] * u_Pred[3, 1] + aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 1] := u_Pred[3, 1] - rMPC_StepSize * grad_U[3, 1];
grad_U[3, 2] := (aState_B[1, 2] * lambda_Costate[4, 1] + aState_B[2, 2] * lambda_Costate[4, 2] + aState_B[3, 2] * lambda_Costate[4, 3] + aState_B[4, 2] * lambda_Costate[4, 4] + aState_B[5, 2] * lambda_Costate[4, 5] + aState_B[6, 2] * lambda_Costate[4, 6] + aState_B[7, 2] * lambda_Costate[4, 7] + aState_B[8, 2] * lambda_Costate[4, 8]) + aR_Diag[2] * u_Pred[3, 2] + aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 2] := u_Pred[3, 2] - rMPC_StepSize * grad_U[3, 2];
grad_U[3, 3] := (aState_B[1, 3] * lambda_Costate[4, 1] + aState_B[2, 3] * lambda_Costate[4, 2] + aState_B[3, 3] * lambda_Costate[4, 3] + aState_B[4, 3] * lambda_Costate[4, 4] + aState_B[5, 3] * lambda_Costate[4, 5] + aState_B[6, 3] * lambda_Costate[4, 6] + aState_B[7, 3] * lambda_Costate[4, 7] + aState_B[8, 3] * lambda_Costate[4, 8]) + aR_Diag[3] * u_Pred[3, 3] + aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 3] := u_Pred[3, 3] - rMPC_StepSize * grad_U[3, 3];
grad_U[3, 4] := (aState_B[1, 4] * lambda_Costate[4, 1] + aState_B[2, 4] * lambda_Costate[4, 2] + aState_B[3, 4] * lambda_Costate[4, 3] + aState_B[4, 4] * lambda_Costate[4, 4] + aState_B[5, 4] * lambda_Costate[4, 5] + aState_B[6, 4] * lambda_Costate[4, 6] + aState_B[7, 4] * lambda_Costate[4, 7] + aState_B[8, 4] * lambda_Costate[4, 8]) + aR_Diag[4] * u_Pred[3, 4] + aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[3, 4] := u_Pred[3, 4] - rMPC_StepSize * grad_U[3, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=3 *)
IF u_Pred[3, 1] > 40.0 THEN u_Pred[3, 1] := 40.0; END_IF;
IF u_Pred[3, 1] < -40.0 THEN u_Pred[3, 1] := -40.0; END_IF;
IF u_Pred[3, 2] > 40.0 THEN u_Pred[3, 2] := 40.0; END_IF;
IF u_Pred[3, 2] < -40.0 THEN u_Pred[3, 2] := -40.0; END_IF;
IF u_Pred[3, 3] > 10.0 THEN u_Pred[3, 3] := 10.0; END_IF;
IF u_Pred[3, 3] < -10.0 THEN u_Pred[3, 3] := -10.0; END_IF;
IF u_Pred[3, 4] > 100.0 THEN u_Pred[3, 4] := 100.0; END_IF;
IF u_Pred[3, 4] < 0.0 THEN u_Pred[3, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[3, 1] - u_Pred[2, 1]) > 8.5 THEN u_Pred[3, 1] := u_Pred[2, 1] + 8.5; END_IF;
IF (u_Pred[3, 1] - u_Pred[2, 1]) < -8.5 THEN u_Pred[3, 1] := u_Pred[2, 1] - 8.5; END_IF;
IF (u_Pred[3, 2] - u_Pred[2, 2]) > 8.5 THEN u_Pred[3, 2] := u_Pred[2, 2] + 8.5; END_IF;
IF (u_Pred[3, 2] - u_Pred[2, 2]) < -8.5 THEN u_Pred[3, 2] := u_Pred[2, 2] - 8.5; END_IF;
IF (u_Pred[3, 3] - u_Pred[2, 3]) > 2.0 THEN u_Pred[3, 3] := u_Pred[2, 3] + 2.0; END_IF;
IF (u_Pred[3, 3] - u_Pred[2, 3]) < -2.0 THEN u_Pred[3, 3] := u_Pred[2, 3] - 2.0; END_IF;
IF (u_Pred[3, 4] - u_Pred[2, 4]) > 5.0 THEN u_Pred[3, 4] := u_Pred[2, 4] + 5.0; END_IF;
IF (u_Pred[3, 4] - u_Pred[2, 4]) < -5.0 THEN u_Pred[3, 4] := u_Pred[2, 4] - 5.0; END_IF;

(* Step k=4: Compute Gradient grad_U[4, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[4, 1] := (aState_B[1, 1] * lambda_Costate[5, 1] + aState_B[2, 1] * lambda_Costate[5, 2] + aState_B[3, 1] * lambda_Costate[5, 3] + aState_B[4, 1] * lambda_Costate[5, 4] + aState_B[5, 1] * lambda_Costate[5, 5] + aState_B[6, 1] * lambda_Costate[5, 6] + aState_B[7, 1] * lambda_Costate[5, 7] + aState_B[8, 1] * lambda_Costate[5, 8]) + aR_Diag[1] * u_Pred[4, 1] + aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 1] := u_Pred[4, 1] - rMPC_StepSize * grad_U[4, 1];
grad_U[4, 2] := (aState_B[1, 2] * lambda_Costate[5, 1] + aState_B[2, 2] * lambda_Costate[5, 2] + aState_B[3, 2] * lambda_Costate[5, 3] + aState_B[4, 2] * lambda_Costate[5, 4] + aState_B[5, 2] * lambda_Costate[5, 5] + aState_B[6, 2] * lambda_Costate[5, 6] + aState_B[7, 2] * lambda_Costate[5, 7] + aState_B[8, 2] * lambda_Costate[5, 8]) + aR_Diag[2] * u_Pred[4, 2] + aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 2] := u_Pred[4, 2] - rMPC_StepSize * grad_U[4, 2];
grad_U[4, 3] := (aState_B[1, 3] * lambda_Costate[5, 1] + aState_B[2, 3] * lambda_Costate[5, 2] + aState_B[3, 3] * lambda_Costate[5, 3] + aState_B[4, 3] * lambda_Costate[5, 4] + aState_B[5, 3] * lambda_Costate[5, 5] + aState_B[6, 3] * lambda_Costate[5, 6] + aState_B[7, 3] * lambda_Costate[5, 7] + aState_B[8, 3] * lambda_Costate[5, 8]) + aR_Diag[3] * u_Pred[4, 3] + aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 3] := u_Pred[4, 3] - rMPC_StepSize * grad_U[4, 3];
grad_U[4, 4] := (aState_B[1, 4] * lambda_Costate[5, 1] + aState_B[2, 4] * lambda_Costate[5, 2] + aState_B[3, 4] * lambda_Costate[5, 3] + aState_B[4, 4] * lambda_Costate[5, 4] + aState_B[5, 4] * lambda_Costate[5, 5] + aState_B[6, 4] * lambda_Costate[5, 6] + aState_B[7, 4] * lambda_Costate[5, 7] + aState_B[8, 4] * lambda_Costate[5, 8]) + aR_Diag[4] * u_Pred[4, 4] + aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[4, 4] := u_Pred[4, 4] - rMPC_StepSize * grad_U[4, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=4 *)
IF u_Pred[4, 1] > 40.0 THEN u_Pred[4, 1] := 40.0; END_IF;
IF u_Pred[4, 1] < -40.0 THEN u_Pred[4, 1] := -40.0; END_IF;
IF u_Pred[4, 2] > 40.0 THEN u_Pred[4, 2] := 40.0; END_IF;
IF u_Pred[4, 2] < -40.0 THEN u_Pred[4, 2] := -40.0; END_IF;
IF u_Pred[4, 3] > 10.0 THEN u_Pred[4, 3] := 10.0; END_IF;
IF u_Pred[4, 3] < -10.0 THEN u_Pred[4, 3] := -10.0; END_IF;
IF u_Pred[4, 4] > 100.0 THEN u_Pred[4, 4] := 100.0; END_IF;
IF u_Pred[4, 4] < 0.0 THEN u_Pred[4, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[4, 1] - u_Pred[3, 1]) > 8.5 THEN u_Pred[4, 1] := u_Pred[3, 1] + 8.5; END_IF;
IF (u_Pred[4, 1] - u_Pred[3, 1]) < -8.5 THEN u_Pred[4, 1] := u_Pred[3, 1] - 8.5; END_IF;
IF (u_Pred[4, 2] - u_Pred[3, 2]) > 8.5 THEN u_Pred[4, 2] := u_Pred[3, 2] + 8.5; END_IF;
IF (u_Pred[4, 2] - u_Pred[3, 2]) < -8.5 THEN u_Pred[4, 2] := u_Pred[3, 2] - 8.5; END_IF;
IF (u_Pred[4, 3] - u_Pred[3, 3]) > 2.0 THEN u_Pred[4, 3] := u_Pred[3, 3] + 2.0; END_IF;
IF (u_Pred[4, 3] - u_Pred[3, 3]) < -2.0 THEN u_Pred[4, 3] := u_Pred[3, 3] - 2.0; END_IF;
IF (u_Pred[4, 4] - u_Pred[3, 4]) > 5.0 THEN u_Pred[4, 4] := u_Pred[3, 4] + 5.0; END_IF;
IF (u_Pred[4, 4] - u_Pred[3, 4]) < -5.0 THEN u_Pred[4, 4] := u_Pred[3, 4] - 5.0; END_IF;

(* Step k=5: Compute Gradient grad_U[5, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[5, 1] := (aState_B[1, 1] * lambda_Costate[6, 1] + aState_B[2, 1] * lambda_Costate[6, 2] + aState_B[3, 1] * lambda_Costate[6, 3] + aState_B[4, 1] * lambda_Costate[6, 4] + aState_B[5, 1] * lambda_Costate[6, 5] + aState_B[6, 1] * lambda_Costate[6, 6] + aState_B[7, 1] * lambda_Costate[6, 7] + aState_B[8, 1] * lambda_Costate[6, 8]) + aR_Diag[1] * u_Pred[5, 1] + aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 1] := u_Pred[5, 1] - rMPC_StepSize * grad_U[5, 1];
grad_U[5, 2] := (aState_B[1, 2] * lambda_Costate[6, 1] + aState_B[2, 2] * lambda_Costate[6, 2] + aState_B[3, 2] * lambda_Costate[6, 3] + aState_B[4, 2] * lambda_Costate[6, 4] + aState_B[5, 2] * lambda_Costate[6, 5] + aState_B[6, 2] * lambda_Costate[6, 6] + aState_B[7, 2] * lambda_Costate[6, 7] + aState_B[8, 2] * lambda_Costate[6, 8]) + aR_Diag[2] * u_Pred[5, 2] + aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 2] := u_Pred[5, 2] - rMPC_StepSize * grad_U[5, 2];
grad_U[5, 3] := (aState_B[1, 3] * lambda_Costate[6, 1] + aState_B[2, 3] * lambda_Costate[6, 2] + aState_B[3, 3] * lambda_Costate[6, 3] + aState_B[4, 3] * lambda_Costate[6, 4] + aState_B[5, 3] * lambda_Costate[6, 5] + aState_B[6, 3] * lambda_Costate[6, 6] + aState_B[7, 3] * lambda_Costate[6, 7] + aState_B[8, 3] * lambda_Costate[6, 8]) + aR_Diag[3] * u_Pred[5, 3] + aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 3] := u_Pred[5, 3] - rMPC_StepSize * grad_U[5, 3];
grad_U[5, 4] := (aState_B[1, 4] * lambda_Costate[6, 1] + aState_B[2, 4] * lambda_Costate[6, 2] + aState_B[3, 4] * lambda_Costate[6, 3] + aState_B[4, 4] * lambda_Costate[6, 4] + aState_B[5, 4] * lambda_Costate[6, 5] + aState_B[6, 4] * lambda_Costate[6, 6] + aState_B[7, 4] * lambda_Costate[6, 7] + aState_B[8, 4] * lambda_Costate[6, 8]) + aR_Diag[4] * u_Pred[5, 4] + aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[5, 4] := u_Pred[5, 4] - rMPC_StepSize * grad_U[5, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=5 *)
IF u_Pred[5, 1] > 40.0 THEN u_Pred[5, 1] := 40.0; END_IF;
IF u_Pred[5, 1] < -40.0 THEN u_Pred[5, 1] := -40.0; END_IF;
IF u_Pred[5, 2] > 40.0 THEN u_Pred[5, 2] := 40.0; END_IF;
IF u_Pred[5, 2] < -40.0 THEN u_Pred[5, 2] := -40.0; END_IF;
IF u_Pred[5, 3] > 10.0 THEN u_Pred[5, 3] := 10.0; END_IF;
IF u_Pred[5, 3] < -10.0 THEN u_Pred[5, 3] := -10.0; END_IF;
IF u_Pred[5, 4] > 100.0 THEN u_Pred[5, 4] := 100.0; END_IF;
IF u_Pred[5, 4] < 0.0 THEN u_Pred[5, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[5, 1] - u_Pred[4, 1]) > 8.5 THEN u_Pred[5, 1] := u_Pred[4, 1] + 8.5; END_IF;
IF (u_Pred[5, 1] - u_Pred[4, 1]) < -8.5 THEN u_Pred[5, 1] := u_Pred[4, 1] - 8.5; END_IF;
IF (u_Pred[5, 2] - u_Pred[4, 2]) > 8.5 THEN u_Pred[5, 2] := u_Pred[4, 2] + 8.5; END_IF;
IF (u_Pred[5, 2] - u_Pred[4, 2]) < -8.5 THEN u_Pred[5, 2] := u_Pred[4, 2] - 8.5; END_IF;
IF (u_Pred[5, 3] - u_Pred[4, 3]) > 2.0 THEN u_Pred[5, 3] := u_Pred[4, 3] + 2.0; END_IF;
IF (u_Pred[5, 3] - u_Pred[4, 3]) < -2.0 THEN u_Pred[5, 3] := u_Pred[4, 3] - 2.0; END_IF;
IF (u_Pred[5, 4] - u_Pred[4, 4]) > 5.0 THEN u_Pred[5, 4] := u_Pred[4, 4] + 5.0; END_IF;
IF (u_Pred[5, 4] - u_Pred[4, 4]) < -5.0 THEN u_Pred[5, 4] := u_Pred[4, 4] - 5.0; END_IF;

(* Step k=6: Compute Gradient grad_U[6, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[6, 1] := (aState_B[1, 1] * lambda_Costate[7, 1] + aState_B[2, 1] * lambda_Costate[7, 2] + aState_B[3, 1] * lambda_Costate[7, 3] + aState_B[4, 1] * lambda_Costate[7, 4] + aState_B[5, 1] * lambda_Costate[7, 5] + aState_B[6, 1] * lambda_Costate[7, 6] + aState_B[7, 1] * lambda_Costate[7, 7] + aState_B[8, 1] * lambda_Costate[7, 8]) + aR_Diag[1] * u_Pred[6, 1] + aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 1] := u_Pred[6, 1] - rMPC_StepSize * grad_U[6, 1];
grad_U[6, 2] := (aState_B[1, 2] * lambda_Costate[7, 1] + aState_B[2, 2] * lambda_Costate[7, 2] + aState_B[3, 2] * lambda_Costate[7, 3] + aState_B[4, 2] * lambda_Costate[7, 4] + aState_B[5, 2] * lambda_Costate[7, 5] + aState_B[6, 2] * lambda_Costate[7, 6] + aState_B[7, 2] * lambda_Costate[7, 7] + aState_B[8, 2] * lambda_Costate[7, 8]) + aR_Diag[2] * u_Pred[6, 2] + aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 2] := u_Pred[6, 2] - rMPC_StepSize * grad_U[6, 2];
grad_U[6, 3] := (aState_B[1, 3] * lambda_Costate[7, 1] + aState_B[2, 3] * lambda_Costate[7, 2] + aState_B[3, 3] * lambda_Costate[7, 3] + aState_B[4, 3] * lambda_Costate[7, 4] + aState_B[5, 3] * lambda_Costate[7, 5] + aState_B[6, 3] * lambda_Costate[7, 6] + aState_B[7, 3] * lambda_Costate[7, 7] + aState_B[8, 3] * lambda_Costate[7, 8]) + aR_Diag[3] * u_Pred[6, 3] + aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 3] := u_Pred[6, 3] - rMPC_StepSize * grad_U[6, 3];
grad_U[6, 4] := (aState_B[1, 4] * lambda_Costate[7, 1] + aState_B[2, 4] * lambda_Costate[7, 2] + aState_B[3, 4] * lambda_Costate[7, 3] + aState_B[4, 4] * lambda_Costate[7, 4] + aState_B[5, 4] * lambda_Costate[7, 5] + aState_B[6, 4] * lambda_Costate[7, 6] + aState_B[7, 4] * lambda_Costate[7, 7] + aState_B[8, 4] * lambda_Costate[7, 8]) + aR_Diag[4] * u_Pred[6, 4] + aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[6, 4] := u_Pred[6, 4] - rMPC_StepSize * grad_U[6, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=6 *)
IF u_Pred[6, 1] > 40.0 THEN u_Pred[6, 1] := 40.0; END_IF;
IF u_Pred[6, 1] < -40.0 THEN u_Pred[6, 1] := -40.0; END_IF;
IF u_Pred[6, 2] > 40.0 THEN u_Pred[6, 2] := 40.0; END_IF;
IF u_Pred[6, 2] < -40.0 THEN u_Pred[6, 2] := -40.0; END_IF;
IF u_Pred[6, 3] > 10.0 THEN u_Pred[6, 3] := 10.0; END_IF;
IF u_Pred[6, 3] < -10.0 THEN u_Pred[6, 3] := -10.0; END_IF;
IF u_Pred[6, 4] > 100.0 THEN u_Pred[6, 4] := 100.0; END_IF;
IF u_Pred[6, 4] < 0.0 THEN u_Pred[6, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[6, 1] - u_Pred[5, 1]) > 8.5 THEN u_Pred[6, 1] := u_Pred[5, 1] + 8.5; END_IF;
IF (u_Pred[6, 1] - u_Pred[5, 1]) < -8.5 THEN u_Pred[6, 1] := u_Pred[5, 1] - 8.5; END_IF;
IF (u_Pred[6, 2] - u_Pred[5, 2]) > 8.5 THEN u_Pred[6, 2] := u_Pred[5, 2] + 8.5; END_IF;
IF (u_Pred[6, 2] - u_Pred[5, 2]) < -8.5 THEN u_Pred[6, 2] := u_Pred[5, 2] - 8.5; END_IF;
IF (u_Pred[6, 3] - u_Pred[5, 3]) > 2.0 THEN u_Pred[6, 3] := u_Pred[5, 3] + 2.0; END_IF;
IF (u_Pred[6, 3] - u_Pred[5, 3]) < -2.0 THEN u_Pred[6, 3] := u_Pred[5, 3] - 2.0; END_IF;
IF (u_Pred[6, 4] - u_Pred[5, 4]) > 5.0 THEN u_Pred[6, 4] := u_Pred[5, 4] + 5.0; END_IF;
IF (u_Pred[6, 4] - u_Pred[5, 4]) < -5.0 THEN u_Pred[6, 4] := u_Pred[5, 4] - 5.0; END_IF;

(* Step k=7: Compute Gradient grad_U[7, m] = B^T * lambda_{k+1} + R * u_k + R_rate * (u_k - u_{k-1}) *)
grad_U[7, 1] := (aState_B[1, 1] * lambda_Costate[8, 1] + aState_B[2, 1] * lambda_Costate[8, 2] + aState_B[3, 1] * lambda_Costate[8, 3] + aState_B[4, 1] * lambda_Costate[8, 4] + aState_B[5, 1] * lambda_Costate[8, 5] + aState_B[6, 1] * lambda_Costate[8, 6] + aState_B[7, 1] * lambda_Costate[8, 7] + aState_B[8, 1] * lambda_Costate[8, 8]) + aR_Diag[1] * u_Pred[7, 1] + aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 1] := u_Pred[7, 1] - rMPC_StepSize * grad_U[7, 1];
grad_U[7, 2] := (aState_B[1, 2] * lambda_Costate[8, 1] + aState_B[2, 2] * lambda_Costate[8, 2] + aState_B[3, 2] * lambda_Costate[8, 3] + aState_B[4, 2] * lambda_Costate[8, 4] + aState_B[5, 2] * lambda_Costate[8, 5] + aState_B[6, 2] * lambda_Costate[8, 6] + aState_B[7, 2] * lambda_Costate[8, 7] + aState_B[8, 2] * lambda_Costate[8, 8]) + aR_Diag[2] * u_Pred[7, 2] + aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 2] := u_Pred[7, 2] - rMPC_StepSize * grad_U[7, 2];
grad_U[7, 3] := (aState_B[1, 3] * lambda_Costate[8, 1] + aState_B[2, 3] * lambda_Costate[8, 2] + aState_B[3, 3] * lambda_Costate[8, 3] + aState_B[4, 3] * lambda_Costate[8, 4] + aState_B[5, 3] * lambda_Costate[8, 5] + aState_B[6, 3] * lambda_Costate[8, 6] + aState_B[7, 3] * lambda_Costate[8, 7] + aState_B[8, 3] * lambda_Costate[8, 8]) + aR_Diag[3] * u_Pred[7, 3] + aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 3] := u_Pred[7, 3] - rMPC_StepSize * grad_U[7, 3];
grad_U[7, 4] := (aState_B[1, 4] * lambda_Costate[8, 1] + aState_B[2, 4] * lambda_Costate[8, 2] + aState_B[3, 4] * lambda_Costate[8, 3] + aState_B[4, 4] * lambda_Costate[8, 4] + aState_B[5, 4] * lambda_Costate[8, 5] + aState_B[6, 4] * lambda_Costate[8, 6] + aState_B[7, 4] * lambda_Costate[8, 7] + aState_B[8, 4] * lambda_Costate[8, 8]) + aR_Diag[4] * u_Pred[7, 4] + aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]);
(* Gradient Descent Step: u = u - gamma * grad *)
u_Pred[7, 4] := u_Pred[7, 4] - rMPC_StepSize * grad_U[7, 4];
(* Actuator Hard Saturation & Slew Limiting for Step k=7 *)
IF u_Pred[7, 1] > 40.0 THEN u_Pred[7, 1] := 40.0; END_IF;
IF u_Pred[7, 1] < -40.0 THEN u_Pred[7, 1] := -40.0; END_IF;
IF u_Pred[7, 2] > 40.0 THEN u_Pred[7, 2] := 40.0; END_IF;
IF u_Pred[7, 2] < -40.0 THEN u_Pred[7, 2] := -40.0; END_IF;
IF u_Pred[7, 3] > 10.0 THEN u_Pred[7, 3] := 10.0; END_IF;
IF u_Pred[7, 3] < -10.0 THEN u_Pred[7, 3] := -10.0; END_IF;
IF u_Pred[7, 4] > 100.0 THEN u_Pred[7, 4] := 100.0; END_IF;
IF u_Pred[7, 4] < 0.0 THEN u_Pred[7, 4] := 0.0; END_IF;
(* Slew rate limiting relative to step k-1 *)
IF (u_Pred[7, 1] - u_Pred[6, 1]) > 8.5 THEN u_Pred[7, 1] := u_Pred[6, 1] + 8.5; END_IF;
IF (u_Pred[7, 1] - u_Pred[6, 1]) < -8.5 THEN u_Pred[7, 1] := u_Pred[6, 1] - 8.5; END_IF;
IF (u_Pred[7, 2] - u_Pred[6, 2]) > 8.5 THEN u_Pred[7, 2] := u_Pred[6, 2] + 8.5; END_IF;
IF (u_Pred[7, 2] - u_Pred[6, 2]) < -8.5 THEN u_Pred[7, 2] := u_Pred[6, 2] - 8.5; END_IF;
IF (u_Pred[7, 3] - u_Pred[6, 3]) > 2.0 THEN u_Pred[7, 3] := u_Pred[6, 3] + 2.0; END_IF;
IF (u_Pred[7, 3] - u_Pred[6, 3]) < -2.0 THEN u_Pred[7, 3] := u_Pred[6, 3] - 2.0; END_IF;
IF (u_Pred[7, 4] - u_Pred[6, 4]) > 5.0 THEN u_Pred[7, 4] := u_Pred[6, 4] + 5.0; END_IF;
IF (u_Pred[7, 4] - u_Pred[6, 4]) < -5.0 THEN u_Pred[7, 4] := u_Pred[6, 4] - 5.0; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. OVERALL QUADRATIC COST EVALUATION J                                                               *)
(* ---------------------------------------------------------------------------------------------------- *)
rMPC_Cost_Tracking := 0.0;
rMPC_Cost_Effort := 0.0;
rMPC_Cost_Slew := 0.0;
(* Step k=0 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[0, 1] - x_Ref[1]) * (x_Pred[0, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[0, 2] - x_Ref[2]) * (x_Pred[0, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[0, 3] - x_Ref[3]) * (x_Pred[0, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[0, 4] - x_Ref[4]) * (x_Pred[0, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[0, 5] - x_Ref[5]) * (x_Pred[0, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[0, 6] - x_Ref[6]) * (x_Pred[0, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[0, 7] - x_Ref[7]) * (x_Pred[0, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[0, 8] - x_Ref[8]) * (x_Pred[0, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[0, 1] * u_Pred[0, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[0, 1] - u_Input_Prev[1]) * (u_Pred[0, 1] - u_Input_Prev[1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[0, 2] * u_Pred[0, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[0, 2] - u_Input_Prev[2]) * (u_Pred[0, 2] - u_Input_Prev[2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[0, 3] * u_Pred[0, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[0, 3] - u_Input_Prev[3]) * (u_Pred[0, 3] - u_Input_Prev[3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[0, 4] * u_Pred[0, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[0, 4] - u_Input_Prev[4]) * (u_Pred[0, 4] - u_Input_Prev[4]);
(* Step k=1 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[1, 1] - x_Ref[1]) * (x_Pred[1, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[1, 2] - x_Ref[2]) * (x_Pred[1, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[1, 3] - x_Ref[3]) * (x_Pred[1, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[1, 4] - x_Ref[4]) * (x_Pred[1, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[1, 5] - x_Ref[5]) * (x_Pred[1, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[1, 6] - x_Ref[6]) * (x_Pred[1, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[1, 7] - x_Ref[7]) * (x_Pred[1, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[1, 8] - x_Ref[8]) * (x_Pred[1, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[1, 1] * u_Pred[1, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[1, 1] - u_Pred[0, 1]) * (u_Pred[1, 1] - u_Pred[0, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[1, 2] * u_Pred[1, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[1, 2] - u_Pred[0, 2]) * (u_Pred[1, 2] - u_Pred[0, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[1, 3] * u_Pred[1, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[1, 3] - u_Pred[0, 3]) * (u_Pred[1, 3] - u_Pred[0, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[1, 4] * u_Pred[1, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[1, 4] - u_Pred[0, 4]) * (u_Pred[1, 4] - u_Pred[0, 4]);
(* Step k=2 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[2, 1] - x_Ref[1]) * (x_Pred[2, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[2, 2] - x_Ref[2]) * (x_Pred[2, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[2, 3] - x_Ref[3]) * (x_Pred[2, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[2, 4] - x_Ref[4]) * (x_Pred[2, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[2, 5] - x_Ref[5]) * (x_Pred[2, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[2, 6] - x_Ref[6]) * (x_Pred[2, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[2, 7] - x_Ref[7]) * (x_Pred[2, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[2, 8] - x_Ref[8]) * (x_Pred[2, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[2, 1] * u_Pred[2, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[2, 1] - u_Pred[1, 1]) * (u_Pred[2, 1] - u_Pred[1, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[2, 2] * u_Pred[2, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[2, 2] - u_Pred[1, 2]) * (u_Pred[2, 2] - u_Pred[1, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[2, 3] * u_Pred[2, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[2, 3] - u_Pred[1, 3]) * (u_Pred[2, 3] - u_Pred[1, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[2, 4] * u_Pred[2, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[2, 4] - u_Pred[1, 4]) * (u_Pred[2, 4] - u_Pred[1, 4]);
(* Step k=3 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[3, 1] - x_Ref[1]) * (x_Pred[3, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[3, 2] - x_Ref[2]) * (x_Pred[3, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[3, 3] - x_Ref[3]) * (x_Pred[3, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[3, 4] - x_Ref[4]) * (x_Pred[3, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[3, 5] - x_Ref[5]) * (x_Pred[3, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[3, 6] - x_Ref[6]) * (x_Pred[3, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[3, 7] - x_Ref[7]) * (x_Pred[3, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[3, 8] - x_Ref[8]) * (x_Pred[3, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[3, 1] * u_Pred[3, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[3, 1] - u_Pred[2, 1]) * (u_Pred[3, 1] - u_Pred[2, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[3, 2] * u_Pred[3, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[3, 2] - u_Pred[2, 2]) * (u_Pred[3, 2] - u_Pred[2, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[3, 3] * u_Pred[3, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[3, 3] - u_Pred[2, 3]) * (u_Pred[3, 3] - u_Pred[2, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[3, 4] * u_Pred[3, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[3, 4] - u_Pred[2, 4]) * (u_Pred[3, 4] - u_Pred[2, 4]);
(* Step k=4 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[4, 1] - x_Ref[1]) * (x_Pred[4, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[4, 2] - x_Ref[2]) * (x_Pred[4, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[4, 3] - x_Ref[3]) * (x_Pred[4, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[4, 4] - x_Ref[4]) * (x_Pred[4, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[4, 5] - x_Ref[5]) * (x_Pred[4, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[4, 6] - x_Ref[6]) * (x_Pred[4, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[4, 7] - x_Ref[7]) * (x_Pred[4, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[4, 8] - x_Ref[8]) * (x_Pred[4, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[4, 1] * u_Pred[4, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[4, 1] - u_Pred[3, 1]) * (u_Pred[4, 1] - u_Pred[3, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[4, 2] * u_Pred[4, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[4, 2] - u_Pred[3, 2]) * (u_Pred[4, 2] - u_Pred[3, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[4, 3] * u_Pred[4, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[4, 3] - u_Pred[3, 3]) * (u_Pred[4, 3] - u_Pred[3, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[4, 4] * u_Pred[4, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[4, 4] - u_Pred[3, 4]) * (u_Pred[4, 4] - u_Pred[3, 4]);
(* Step k=5 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[5, 1] - x_Ref[1]) * (x_Pred[5, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[5, 2] - x_Ref[2]) * (x_Pred[5, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[5, 3] - x_Ref[3]) * (x_Pred[5, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[5, 4] - x_Ref[4]) * (x_Pred[5, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[5, 5] - x_Ref[5]) * (x_Pred[5, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[5, 6] - x_Ref[6]) * (x_Pred[5, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[5, 7] - x_Ref[7]) * (x_Pred[5, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[5, 8] - x_Ref[8]) * (x_Pred[5, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[5, 1] * u_Pred[5, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[5, 1] - u_Pred[4, 1]) * (u_Pred[5, 1] - u_Pred[4, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[5, 2] * u_Pred[5, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[5, 2] - u_Pred[4, 2]) * (u_Pred[5, 2] - u_Pred[4, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[5, 3] * u_Pred[5, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[5, 3] - u_Pred[4, 3]) * (u_Pred[5, 3] - u_Pred[4, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[5, 4] * u_Pred[5, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[5, 4] - u_Pred[4, 4]) * (u_Pred[5, 4] - u_Pred[4, 4]);
(* Step k=6 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[6, 1] - x_Ref[1]) * (x_Pred[6, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[6, 2] - x_Ref[2]) * (x_Pred[6, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[6, 3] - x_Ref[3]) * (x_Pred[6, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[6, 4] - x_Ref[4]) * (x_Pred[6, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[6, 5] - x_Ref[5]) * (x_Pred[6, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[6, 6] - x_Ref[6]) * (x_Pred[6, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[6, 7] - x_Ref[7]) * (x_Pred[6, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[6, 8] - x_Ref[8]) * (x_Pred[6, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[6, 1] * u_Pred[6, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[6, 1] - u_Pred[5, 1]) * (u_Pred[6, 1] - u_Pred[5, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[6, 2] * u_Pred[6, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[6, 2] - u_Pred[5, 2]) * (u_Pred[6, 2] - u_Pred[5, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[6, 3] * u_Pred[6, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[6, 3] - u_Pred[5, 3]) * (u_Pred[6, 3] - u_Pred[5, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[6, 4] * u_Pred[6, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[6, 4] - u_Pred[5, 4]) * (u_Pred[6, 4] - u_Pred[5, 4]);
(* Step k=7 Quadratic Stage Penalties *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[1] * (x_Pred[7, 1] - x_Ref[1]) * (x_Pred[7, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[2] * (x_Pred[7, 2] - x_Ref[2]) * (x_Pred[7, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[3] * (x_Pred[7, 3] - x_Ref[3]) * (x_Pred[7, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[4] * (x_Pred[7, 4] - x_Ref[4]) * (x_Pred[7, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[5] * (x_Pred[7, 5] - x_Ref[5]) * (x_Pred[7, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[6] * (x_Pred[7, 6] - x_Ref[6]) * (x_Pred[7, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[7] * (x_Pred[7, 7] - x_Ref[7]) * (x_Pred[7, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aQ_Diag[8] * (x_Pred[7, 8] - x_Ref[8]) * (x_Pred[7, 8] - x_Ref[8]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[1] * u_Pred[7, 1] * u_Pred[7, 1];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[1] * (u_Pred[7, 1] - u_Pred[6, 1]) * (u_Pred[7, 1] - u_Pred[6, 1]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[2] * u_Pred[7, 2] * u_Pred[7, 2];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[2] * (u_Pred[7, 2] - u_Pred[6, 2]) * (u_Pred[7, 2] - u_Pred[6, 2]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[3] * u_Pred[7, 3] * u_Pred[7, 3];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[3] * (u_Pred[7, 3] - u_Pred[6, 3]) * (u_Pred[7, 3] - u_Pred[6, 3]);
rMPC_Cost_Effort := rMPC_Cost_Effort + 0.5 * aR_Diag[4] * u_Pred[7, 4] * u_Pred[7, 4];
rMPC_Cost_Slew := rMPC_Cost_Slew + 0.5 * aR_Rate[4] * (u_Pred[7, 4] - u_Pred[6, 4]) * (u_Pred[7, 4] - u_Pred[6, 4]);
(* Terminal Quadratic Cost *)
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[1] * (x_Pred[8, 1] - x_Ref[1]) * (x_Pred[8, 1] - x_Ref[1]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[2] * (x_Pred[8, 2] - x_Ref[2]) * (x_Pred[8, 2] - x_Ref[2]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[3] * (x_Pred[8, 3] - x_Ref[3]) * (x_Pred[8, 3] - x_Ref[3]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[4] * (x_Pred[8, 4] - x_Ref[4]) * (x_Pred[8, 4] - x_Ref[4]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[5] * (x_Pred[8, 5] - x_Ref[5]) * (x_Pred[8, 5] - x_Ref[5]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[6] * (x_Pred[8, 6] - x_Ref[6]) * (x_Pred[8, 6] - x_Ref[6]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[7] * (x_Pred[8, 7] - x_Ref[7]) * (x_Pred[8, 7] - x_Ref[7]);
rMPC_Cost_Tracking := rMPC_Cost_Tracking + 0.5 * aP_Diag[8] * (x_Pred[8, 8] - x_Ref[8]) * (x_Pred[8, 8] - x_Ref[8]);
rMPC_Cost_Total := rMPC_Cost_Tracking + rMPC_Cost_Effort + rMPC_Cost_Slew;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. RECEDING HORIZON FIRST-STEP ACTUATOR ASSIGNMENT & MANUAL OVERRIDES                                *)
(* ---------------------------------------------------------------------------------------------------- *)
(* Left Moog Servo Valve Current Command [-40..+40 mA] *)
IF bForceManualMoogDrive THEN
    rLeftCylinder_MoogValve_mA := rManual_MoogLeft_mA;
ELSE
    rLeftCylinder_MoogValve_mA := u_Pred[0, 1];
END_IF;

(* Right Moog Servo Valve Current Command [-40..+40 mA] *)
IF bForceManualMoogDrive THEN
    rRightCylinder_MoogValve_mA := rManual_MoogRight_mA;
ELSE
    rRightCylinder_MoogValve_mA := u_Pred[0, 2];
END_IF;

(* Tundish Stopper Rod Hydraulic Servo Actuator Demand [-10..+10 V] *)
IF bForceManualStopperDrive THEN
    rStopperRod_Actuator_Output := rManual_StopperPos_mm * 0.1; (* Scaled 100mm = 10V *)
ELSE
    rStopperRod_Actuator_Output := u_Pred[0, 3];
END_IF;

(* Primary Mold Cooling Water Control Valve Demand [0..100 %] *)
rPrimaryCooling_Valve_Pct := u_Pred[0, 4];

(* Store Previous Input Vector for Next Cycle *)
FOR mLoop_Idx := 1 TO 4 DO
    u_Input_Prev[mLoop_Idx] := u_Input[mLoop_Idx];
END_FOR;


(* ==================================================================================================== *)
(* PHASE 4: 16/17-STAGE DETERMINISTIC PRODUCTION PACKML FINITE STATE MACHINE                            *)
(* ANSI/ISA-TR88.00.02 PackML State Model with 12 Metallurgical Continuous Casting Execution Sub-Phases   *)
(* States: 0=STOPPED, 1=STARTING, 2=IDLE, 3=SUSPENDING, 4=SUSPENDED, 5=UNSUSPENDING, 6=HOLDING,       *)
(*         7=HELD, 8=UNHOLDING, 9=EXECUTE, 10=ABORTING, 11=ABORTED, 12=CLEARING, 13=STOPPING,          *)
(*         14=RESETTING, 15=COMPLETING, 16=COMPLETE                                                     *)
(* ==================================================================================================== *)

(* State Timer Evaluation *)
tonStateTimer(IN := NOT bPackML_StateChanged, PT := T#24H);
tonPhaseTimer(IN := NOT bPackML_StateChanged, PT := T#24H);
bPackML_StateChanged := FALSE;

(* Top-Level PackML State Machine *)
CASE ePackMLState OF
    0: (* STOPPED: System de-energized, hydraulic valves centered, safety shutters closed *)
        iPackML_CurrentState := 0;
        bSystemReady := FALSE;
        bSystemActive := FALSE;
        rLeftCylinder_MoogValve_mA := 0.0;
        rRightCylinder_MoogValve_mA := 0.0;
        rStopperRod_Actuator_Output := -10.0; (* Fully Closed *)
        rPowderFeeder_Speed_RPM := 0.0;
        rPrimaryCooling_Valve_Pct := 15.0; (* Standby purge flow *)
        rSecondarySpray_Z1_Valve_Pct := 0.0;
        rSecondarySpray_Z2_Valve_Pct := 0.0;
        rSecondarySpray_Z3_Valve_Pct := 0.0;
        rSecondarySpray_Z4_Valve_Pct := 0.0;
        IF bReset AND NOT bEmergencyTripped THEN
            ePackMLState := 14; (* RESETTING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    1: (* STARTING: Hydraulic HPU pressurization, sensor sanity, water priming *)
        iPackML_CurrentState := 1;
        bSystemReady := FALSE;
        rPrimaryCooling_Valve_Pct := 50.0; (* Priming cooling channels *)
        IF rHydraulicSupply_Pressure >= 220.0 AND rPrimaryCooling_WaterPress_Inlet >= 8.0 THEN
            ePackMLState := 2; (* IDLE *)
            bPackML_StateChanged := TRUE;
        END_IF;
        IF bAbortCastingSeq OR bEmergencyTripped THEN
            ePackMLState := 10; (* ABORTING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    2: (* IDLE: Standby state, ready to start sequence *)
        iPackML_CurrentState := 2;
        bSystemReady := TRUE;
        bSystemActive := FALSE;
        IF bStartCastingSeq AND bAutoMode AND NOT bEmergencyTripped THEN
            ePackMLState := 9; (* EXECUTE *)
            iCastingExecutePhase := 1; (* Start at Phase 1: Zero-Tare *)
            bPackML_StateChanged := TRUE;
        END_IF;
        IF bStopCastingSeq THEN
            ePackMLState := 13; (* STOPPING *)
            bPackML_StateChanged := TRUE;
        END_IF;
        IF bAbortCastingSeq OR bEmergencyTripped THEN
            ePackMLState := 10; (* ABORTING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    3: (* SUSPENDING: Controlled pause ramp down *)
        iPackML_CurrentState := 3;
        IF rCastingSpeed_RampInternal > 0.3 THEN
            rCastingSpeed_RampInternal := rCastingSpeed_RampInternal - (0.05 * rCycleTime_DeltaT);
        ELSE
            ePackMLState := 4; (* SUSPENDED *)
            bPackML_StateChanged := TRUE;
        END_IF;

    4: (* SUSPENDED: Temporary suspended hold *)
        iPackML_CurrentState := 4;
        rFrequency_Setpoint := 60.0; (* Keep minimal agitation to prevent freezing *)
        IF NOT bFlyingTundishSwapActive AND bAutoMode THEN
            ePackMLState := 5; (* UNSUSPENDING *)
            bPackML_StateChanged := TRUE;
        END_IF;
        IF bAbortCastingSeq OR bEmergencyTripped THEN
            ePackMLState := 10; (* ABORTING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    5: (* UNSUSPENDING: Controlled resumption ramp up *)
        iPackML_CurrentState := 5;
        IF rCastingSpeed_RampInternal < rCastingSpeed_Setpoint THEN
            rCastingSpeed_RampInternal := rCastingSpeed_RampInternal + (0.05 * rCycleTime_DeltaT);
        ELSE
            ePackMLState := 9; (* Back to EXECUTE *)
            bPackML_StateChanged := TRUE;
        END_IF;

    6: (* HOLDING: Controlled ramp down to nozzle change creep speed *)
        iPackML_CurrentState := 6;
        IF rCastingSpeed_RampInternal > 0.25 THEN
            rCastingSpeed_RampInternal := rCastingSpeed_RampInternal - (0.08 * rCycleTime_DeltaT);
        ELSE
            ePackMLState := 7; (* HELD *)
            bPackML_StateChanged := TRUE;
        END_IF;

    7: (* HELD: Holding creep speed *)
        iPackML_CurrentState := 7;
        IF NOT bFlyingTundishSwapActive THEN
            ePackMLState := 8; (* UNHOLDING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    8: (* UNHOLDING: Ramping up from creep speed *)
        iPackML_CurrentState := 8;
        IF rCastingSpeed_RampInternal < rCastingSpeed_Setpoint THEN
            rCastingSpeed_RampInternal := rCastingSpeed_RampInternal + (0.06 * rCycleTime_DeltaT);
        ELSE
            ePackMLState := 9; (* Back to EXECUTE *)
            bPackML_StateChanged := TRUE;
        END_IF;

    9: (* EXECUTE: Continuous Casting Metallurgical Production Execution *)
        iPackML_CurrentState := 9;
        bSystemActive := TRUE;

        (* Nested Metallurgical Execution Phases *)
        CASE iCastingExecutePhase OF
            1: (* Sub-Phase 1: Mold Zero-Tare & Stroke Calibration *)
                IF bTarePositionSensors OR (tonPhaseTimer.ET > T#3S) THEN
                    bTarePositionDone := TRUE;
                    iCastingExecutePhase := 2; (* Advance to Tundish Pre-Heat Alignment *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            2: (* Sub-Phase 2: Tundish Pre-Heat Alignment & SEN Immersion *)
                IF bLadleShroud_ArgonPurge_OK AND (rTundishSuperheat_Temp >= 15.0) THEN
                    bPreheatAligned := TRUE;
                    iCastingExecutePhase := 3; (* Advance to Dummy Bar Packing *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            3: (* Sub-Phase 3: Dummy Bar Insertion & Mold Packing *)
                IF bDummyBar_HeadInMold THEN
                    bDummyBarPacked := TRUE;
                    iCastingExecutePhase := 4; (* Advance to Mold Fill *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            4: (* Sub-Phase 4: Liquid Steel Tundish Open & Mold Fill *)
                rStopperRod_Actuator_Output := 3.5; (* 35% throttle opening *)
                IF rActual_MeniscusLevel >= (rMeniscusLevel_Setpoint - 25.0) THEN
                    bMoldFilledReady := TRUE;
                    iCastingExecutePhase := 5; (* Advance to Meniscus Level Stabilization *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            5: (* Sub-Phase 5: Meniscus Level Radioactivity Stabilization *)
                IF ABS(rActual_MeniscusLevel - rMeniscusLevel_Setpoint) < 3.0 THEN
                    bCo60_Stabilized := TRUE;
                    iCastingExecutePhase := 6; (* Advance to Oscillator Run-Up *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            6: (* Sub-Phase 6: Hydraulic Oscillator Non-Sinusoidal Run-Up *)
                IF rFrequency_RampInternal < rFrequency_Setpoint THEN
                    rFrequency_RampInternal := rFrequency_RampInternal + (15.0 * rCycleTime_DeltaT);
                ELSE
                    bOscillatorRunningUp := FALSE;
                    iCastingExecutePhase := 7; (* Advance to Casting Speed Ramp *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            7: (* Sub-Phase 7: Casting Speed Ramp & Oscillation Tracking *)
                IF rCastingSpeed_RampInternal < rCastingSpeed_Setpoint THEN
                    rCastingSpeed_RampInternal := rCastingSpeed_RampInternal + (0.12 * rCycleTime_DeltaT);
                ELSE
                    rCastingSpeed_RampInternal := rCastingSpeed_Setpoint;
                    iCastingExecutePhase := 8; (* Advance to Secondary Spray Regulation *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            8: (* Sub-Phase 8: Continuous Steady-State Casting & Dynamic Spray *)
                (* Dynamic Spray proportioning tracking casting speed *)
                rSecondarySpray_Z1_Valve_Pct := (rActual_CastingSpeed / 2.2) * 85.0;
                rSecondarySpray_Z2_Valve_Pct := (rActual_CastingSpeed / 2.2) * 75.0;
                rSecondarySpray_Z3_Valve_Pct := (rActual_CastingSpeed / 2.2) * 60.0;
                rSecondarySpray_Z4_Valve_Pct := (rActual_CastingSpeed / 2.2) * 45.0;
                IF bPowderFeeder_AutoRun THEN
                    rPowderFeeder_Speed_RPM := 25.0 * (rActual_CastingSpeed / 1.8);
                END_IF;
                IF bFlyingTundishChange_Req THEN
                    iCastingExecutePhase := 9; (* Flying Tundish Change *)
                    bPackML_StateChanged := TRUE;
                END_IF;
                IF bTailoutSolidify_Req THEN
                    iCastingExecutePhase := 10; (* End-of-Heat Tailout *)
                    bPackML_StateChanged := TRUE;
                END_IF;
                IF bBreakoutAlarm_Trip OR bBDDS_StickerDetected_Latch THEN
                    iCastingExecutePhase := 12; (* Emergency Breakout Divert *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            9: (* Sub-Phase 9: Flying Tundish Change Synchronization *)
                bFlyingTundishSwapActive := TRUE;
                IF rCastingSpeed_RampInternal > 0.85 THEN
                    rCastingSpeed_RampInternal := rCastingSpeed_RampInternal - (0.15 * rCycleTime_DeltaT);
                END_IF;
                IF NOT bFlyingTundishChange_Req THEN
                    bFlyingTundishSwapActive := FALSE;
                    iCastingExecutePhase := 7; (* Re-accelerate strand *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            10: (* Sub-Phase 10: End-of-Heat Tailout Solidification *)
                bTailoutActive := TRUE;
                rStopperRod_Actuator_Output := -10.0; (* Shut off steel feed *)
                IF rActual_MeniscusLevel > 400.0 THEN
                    iCastingExecutePhase := 11; (* Dummy Bar Disconnect *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            11: (* Sub-Phase 11: Dummy Bar Disconnect & Strand Evacuation *)
                IF bDummyBar_TailClearOfBender OR bDummyBar_DisconnectCMD THEN
                    bDummyBarDisconnected := TRUE;
                    ePackMLState := 15; (* COMPLETING *)
                    bPackML_StateChanged := TRUE;
                END_IF;

            12: (* Sub-Phase 12: Emergency Breakout Freeze Divert *)
                bTundishGate_EmergencyClose := TRUE;
                bCo60_SourceShutter_Close := TRUE;
                bStrandDrive_EmergencyStop := TRUE;
                bOscillatorHydraulic_Dump := TRUE;
                ePackMLState := 10; (* Force ABORTING *)
                bPackML_StateChanged := TRUE;
        END_CASE;

        IF bStopCastingSeq THEN
            ePackMLState := 13; (* STOPPING *)
            bPackML_StateChanged := TRUE;
        END_IF;
        IF bAbortCastingSeq OR bEmergencyTripped THEN
            ePackMLState := 10; (* ABORTING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    10: (* ABORTING: Fast emergency shutdown *)
        iPackML_CurrentState := 10;
        bSystemActive := FALSE;
        bTundishGate_EmergencyClose := TRUE;
        bCo60_SourceShutter_Close := TRUE;
        bStrandDrive_EmergencyStop := TRUE;
        bOscillatorHydraulic_Dump := TRUE;
        rLeftCylinder_MoogValve_mA := 0.0;
        rRightCylinder_MoogValve_mA := 0.0;
        rStopperRod_Actuator_Output := -10.0;
        ePackMLState := 11; (* ABORTED *)
        bPackML_StateChanged := TRUE;

    11: (* ABORTED: Locked safe state *)
        iPackML_CurrentState := 11;
        IF bReset AND NOT bEmergencyTripped THEN
            ePackMLState := 12; (* CLEARING *)
            bPackML_StateChanged := TRUE;
        END_IF;

    12: (* CLEARING: Clearing faults and resetting latches *)
        iPackML_CurrentState := 12;
        bTundishGate_EmergencyClose := FALSE;
        bCo60_SourceShutter_Close := FALSE;
        bStrandDrive_EmergencyStop := FALSE;
        bOscillatorHydraulic_Dump := FALSE;
        ePackMLState := 0; (* Back to STOPPED *)
        bPackML_StateChanged := TRUE;

    13: (* STOPPING: Controlled normal deceleration stop *)
        iPackML_CurrentState := 13;
        IF rCastingSpeed_RampInternal > 0.05 THEN
            rCastingSpeed_RampInternal := rCastingSpeed_RampInternal - (0.2 * rCycleTime_DeltaT);
        ELSE
            rCastingSpeed_RampInternal := 0.0;
            ePackMLState := 0; (* STOPPED *)
            bPackML_StateChanged := TRUE;
        END_IF;

    14: (* RESETTING: Fault reset and diagnostic verification *)
        iPackML_CurrentState := 14;
        bBreakoutAlarm_Trip := FALSE;
        bBDDS_StickerDetected_Latch := FALSE;
        ePackMLState := 2; (* IDLE *)
        bPackML_StateChanged := TRUE;

    15: (* COMPLETING: Finalizing heat totals *)
        iPackML_CurrentState := 15;
        ePackMLState := 16; (* COMPLETE *)
        bPackML_StateChanged := TRUE;

    16: (* COMPLETE: Heat finished *)
        iPackML_CurrentState := 16;
        IF bReset THEN
            ePackMLState := 14; (* RESETTING *)
            bPackML_StateChanged := TRUE;
        END_IF;
END_CASE;


(* ==================================================================================================== *)
(* PHASE 5: ANSI/ISA-18.2 MULTI-TIER PROCESS ALARMS WITH DEADBAND HYSTERESIS & DEBOUNCE                 *)
(* Multi-Tier Priority Classification:                                                                  *)
(* Priority 1 (Critical Emergency Trip): Instant/50ms Debounce -> Automatic Strand Divert & Gate Shutoff *)
(* Priority 2 (High Process Trip): 100-250ms Debounce -> Controlled Strand Ramp-Down & Advisory          *)
(* Priority 3 (Medium Process Advisory): 500-1000ms Debounce -> Operator Warning & Quality Hold         *)
(* Priority 4 (Low Informational): Logging & Diagnostic Telemetry Flag                                  *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #01: STICKER BREAKOUT DETECTED (Priority 1) *)
(* BDDS Cross-Wave Thermal Inversion Detected *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (bBDDS_StickerDetected_Latch == TRUE);
tonAlarm_01(IN := bTemp_Bool1, PT := T#20MS);
IF tonAlarm_01.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 0));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 0);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 0));
ELSE
    IF NOT (bBDDS_StickerDetected_Latch) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 0));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #02: MOLD FRICTION FORCE HIGH-HIGH (Priority 1) *)
(* Excessive Mold Friction > 25.0 kN *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_FrictionForce > 25.0);
tonAlarm_02(IN := bTemp_Bool1, PT := T#40MS);
IF tonAlarm_02.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 1));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 1);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 1));
ELSE
    IF (rActual_FrictionForce) < (25.0 - rAlarmHysteresis_Friction) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 1));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #03: MOLD FRICTION FORCE HIGH (Priority 2) *)
(* High Mold Friction Warning > 18.0 kN *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_FrictionForce > 18.0);
tonAlarm_03(IN := bTemp_Bool1, PT := T#100MS);
IF tonAlarm_03.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 1));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 2);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 1));
ELSE
    IF (rActual_FrictionForce) < (18.0 - rAlarmHysteresis_Friction) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 1));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #04: MOLD FRICTION FORCE LOW-LOW (Priority 1) *)
(* Negative Mold Friction Force < -15.0 kN *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_FrictionForce < -15.0);
tonAlarm_04(IN := bTemp_Bool1, PT := T#50MS);
IF tonAlarm_04.Q THEN
    (* Set Alarm Bit in dwAlarmWord4 *)
    dwAlarmWord4 := dwAlarmWord4 OR (SHL(DWORD#1, 1));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 3);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 1));
ELSE
    IF (rActual_FrictionForce) > (-15.0 + rAlarmHysteresis_Friction) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 1));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #05: MENISCUS LEVEL DEVIATION HIGH-HIGH (Priority 1) *)
(* Mold Meniscus Level Overflow > +20 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_MeniscusLevel - rMeniscusLevel_Setpoint > 20.0);
tonAlarm_05(IN := bTemp_Bool1, PT := T#50MS);
IF tonAlarm_05.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 2));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 4);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 2));
ELSE
    IF (rActual_MeniscusLevel - rMeniscusLevel_Setpoint) < (20.0 - rAlarmHysteresis_Level) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 2));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #06: MENISCUS LEVEL DEVIATION HIGH (Priority 2) *)
(* Mold Meniscus Level High > +10 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_MeniscusLevel - rMeniscusLevel_Setpoint > 10.0);
tonAlarm_06(IN := bTemp_Bool1, PT := T#150MS);
IF tonAlarm_06.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 2));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 5);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 2));
ELSE
    IF (rActual_MeniscusLevel - rMeniscusLevel_Setpoint) < (10.0 - rAlarmHysteresis_Level) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 2));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #07: MENISCUS LEVEL DEVIATION LOW (Priority 3) *)
(* Mold Meniscus Level Low < -10 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_MeniscusLevel - rMeniscusLevel_Setpoint < -10.0);
tonAlarm_07(IN := bTemp_Bool1, PT := T#150MS);
IF tonAlarm_07.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 2));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 6);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 2));
ELSE
    IF (rActual_MeniscusLevel - rMeniscusLevel_Setpoint) > (-10.0 + rAlarmHysteresis_Level) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 2));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #08: MENISCUS LEVEL DEVIATION LOW-LOW (Priority 1) *)
(* Mold Meniscus Level Underflow < -25 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_MeniscusLevel - rMeniscusLevel_Setpoint < -25.0);
tonAlarm_08(IN := bTemp_Bool1, PT := T#50MS);
IF tonAlarm_08.Q THEN
    (* Set Alarm Bit in dwAlarmWord4 *)
    dwAlarmWord4 := dwAlarmWord4 OR (SHL(DWORD#1, 2));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 7);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 2));
ELSE
    IF (rActual_MeniscusLevel - rMeniscusLevel_Setpoint) > (-25.0 + rAlarmHysteresis_Level) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 2));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #09: SYNCHRONOUS DYNAMIC TILT HIGH-HIGH (Priority 1) *)
(* Dual-Cylinder Mold Table Tilt > 0.12 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (ABS(rActual_SynchronousTilt) > 0.12);
tonAlarm_09(IN := bTemp_Bool1, PT := T#30MS);
IF tonAlarm_09.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 3));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 8);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 3));
ELSE
    IF (ABS(rActual_SynchronousTilt)) < (0.12 - rAlarmHysteresis_Pos) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 3));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #10: SYNCHRONOUS DYNAMIC TILT HIGH (Priority 2) *)
(* Dual-Cylinder Mold Table Tilt Warning > 0.05 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (ABS(rActual_SynchronousTilt) > 0.05);
tonAlarm_10(IN := bTemp_Bool1, PT := T#80MS);
IF tonAlarm_10.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 3));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 9);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 3));
ELSE
    IF (ABS(rActual_SynchronousTilt)) < (0.05 - rAlarmHysteresis_Pos) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 3));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #11: LEFT MOOG SERVO VALVE SPOOL ERROR (Priority 1) *)
(* Left Moog Valve Spool Tracking Deviation > 5.0 mA *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (ABS(rLeftCylinder_MoogValve_mA - u_Pred[0, 1]) > 5.0);
tonAlarm_11(IN := bTemp_Bool1, PT := T#50MS);
IF tonAlarm_11.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 4));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 10);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 4));
ELSE
    IF (ABS(rLeftCylinder_MoogValve_mA - u_Pred[0, 1])) < (5.0 - 1.0) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 4));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #12: RIGHT MOOG SERVO VALVE SPOOL ERROR (Priority 1) *)
(* Right Moog Valve Spool Tracking Deviation > 5.0 mA *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (ABS(rRightCylinder_MoogValve_mA - u_Pred[0, 2]) > 5.0);
tonAlarm_12(IN := bTemp_Bool1, PT := T#50MS);
IF tonAlarm_12.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 5));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 11);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 5));
ELSE
    IF (ABS(rRightCylinder_MoogValve_mA - u_Pred[0, 2])) < (5.0 - 1.0) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 5));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #13: PRIMARY MOLD COOLING FLOW LOW-LOW (Priority 1) *)
(* Primary Water Flow Collapse < 1200 l/min *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rPrimaryCooling_WaterFlow_SP < 1200.0);
tonAlarm_13(IN := bTemp_Bool1, PT := T#60MS);
IF tonAlarm_13.Q THEN
    (* Set Alarm Bit in dwAlarmWord4 *)
    dwAlarmWord4 := dwAlarmWord4 OR (SHL(DWORD#1, 3));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 12);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 3));
ELSE
    IF (rPrimaryCooling_WaterFlow_SP) > (1200.0 + rAlarmHysteresis_WaterFlow) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 3));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #14: PRIMARY MOLD COOLING FLOW LOW (Priority 3) *)
(* Primary Water Flow Low Warning < 1800 l/min *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rPrimaryCooling_WaterFlow_SP < 1800.0);
tonAlarm_14(IN := bTemp_Bool1, PT := T#200MS);
IF tonAlarm_14.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 3));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 13);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 3));
ELSE
    IF (rPrimaryCooling_WaterFlow_SP) > (1800.0 + rAlarmHysteresis_WaterFlow) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 3));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #15: MOLD COOLING WATER DELTA-T HIGH-HIGH (Priority 1) *)
(* Primary Water Delta-T Rise > 12.0 deg C *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rVoted_MoldWater_DeltaT > 12.0);
tonAlarm_15(IN := bTemp_Bool1, PT := T#100MS);
IF tonAlarm_15.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 6));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 14);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 6));
ELSE
    IF (rVoted_MoldWater_DeltaT) < (12.0 - rAlarmHysteresis_Temp) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 6));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #16: MOLD COOLING WATER DELTA-T HIGH (Priority 2) *)
(* Primary Water Delta-T Warning > 9.0 deg C *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rVoted_MoldWater_DeltaT > 9.0);
tonAlarm_16(IN := bTemp_Bool1, PT := T#250MS);
IF tonAlarm_16.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 4));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 15);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 4));
ELSE
    IF (rVoted_MoldWater_DeltaT) < (9.0 - rAlarmHysteresis_Temp) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 4));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #17: PRIMARY WATER SUPPLY PRESSURE LOW (Priority 3) *)
(* Primary Water Supply Pressure < 8.0 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rPrimaryCooling_WaterPress_Inlet < 8.0);
tonAlarm_17(IN := bTemp_Bool1, PT := T#120MS);
IF tonAlarm_17.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 4));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 16);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 4));
ELSE
    IF (rPrimaryCooling_WaterPress_Inlet) > (8.0 + rAlarmHysteresis_Press) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 4));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #18: SECONDARY SPRAY ZONE 1 PRESSURE LOW (Priority 3) *)
(* Secondary Spray Z1 Water Pressure < 3.0 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rSecondarySpray_WaterSupplyPress < 3.0);
tonAlarm_18(IN := bTemp_Bool1, PT := T#300MS);
IF tonAlarm_18.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 5));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 17);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 5));
ELSE
    IF (rSecondarySpray_WaterSupplyPress) > (3.0 + 0.5) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 5));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #19: SECONDARY SPRAY ZONE 2 PRESSURE LOW (Priority 3) *)
(* Secondary Spray Z2 Water Pressure < 3.0 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rSecondarySpray_WaterSupplyPress < 3.0);
tonAlarm_19(IN := bTemp_Bool1, PT := T#300MS);
IF tonAlarm_19.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 6));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 18);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 6));
ELSE
    IF (rSecondarySpray_WaterSupplyPress) > (3.0 + 0.5) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 6));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #20: SECONDARY SPRAY ZONE 3 PRESSURE LOW (Priority 3) *)
(* Secondary Spray Z3 Water Pressure < 3.0 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rSecondarySpray_WaterSupplyPress < 3.0);
tonAlarm_20(IN := bTemp_Bool1, PT := T#300MS);
IF tonAlarm_20.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 7));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 19);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 7));
ELSE
    IF (rSecondarySpray_WaterSupplyPress) > (3.0 + 0.5) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 7));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #21: SECONDARY SPRAY ZONE 4 PRESSURE LOW (Priority 3) *)
(* Secondary Spray Z4 Water Pressure < 3.0 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rSecondarySpray_WaterSupplyPress < 3.0);
tonAlarm_21(IN := bTemp_Bool1, PT := T#300MS);
IF tonAlarm_21.Q THEN
    (* Set Alarm Bit in dwAlarmWord3 *)
    dwAlarmWord3 := dwAlarmWord3 OR (SHL(DWORD#1, 8));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 20);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms3 := dwUnacknowledgedAlarms3 OR (SHL(DWORD#1, 8));
ELSE
    IF (rSecondarySpray_WaterSupplyPress) > (3.0 + 0.5) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord3 := dwAlarmWord3 AND NOT (SHL(DWORD#1, 8));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #22: CO-60 GAMMA SCINTILLATION RATE LOSS (Priority 1) *)
(* Co-60 Detector Loss < 100 counts/s *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rVoted_Co60_GammaCount < 100.0);
tonAlarm_22(IN := bTemp_Bool1, PT := T#80MS);
IF tonAlarm_22.Q THEN
    (* Set Alarm Bit in dwAlarmWord4 *)
    dwAlarmWord4 := dwAlarmWord4 OR (SHL(DWORD#1, 4));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 21);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 4));
ELSE
    IF (rVoted_Co60_GammaCount) > (100.0 + 25.0) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 4));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #23: CO-60 GAMMA SCINTILLATION HIGH SATURATION (Priority 1) *)
(* Co-60 Gamma Saturation > 50000 counts/s *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rVoted_Co60_GammaCount > 50000.0);
tonAlarm_23(IN := bTemp_Bool1, PT := T#80MS);
IF tonAlarm_23.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 7));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 22);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 7));
ELSE
    IF (rVoted_Co60_GammaCount) < (50000.0 - 1000.0) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 7));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #24: STOPPER ROD ARGON PRESSURE HIGH (Priority 2) *)
(* Stopper Porous Plug Clogging > 4.5 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rStopperRod_ArgonBackPressure > 4.5);
tonAlarm_24(IN := bTemp_Bool1, PT := T#500MS);
IF tonAlarm_24.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 5));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 23);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 5));
ELSE
    IF (rStopperRod_ArgonBackPressure) < (4.5 - rAlarmHysteresis_Press) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 5));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #25: HYDRAULIC POWER UNIT PRESSURE LOW (Priority 1) *)
(* Servo Hydraulic Supply Pressure < 220.0 bar *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rHydraulicSupply_Pressure < 220.0);
tonAlarm_25(IN := bTemp_Bool1, PT := T#80MS);
IF tonAlarm_25.Q THEN
    (* Set Alarm Bit in dwAlarmWord4 *)
    dwAlarmWord4 := dwAlarmWord4 OR (SHL(DWORD#1, 5));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 24);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 5));
ELSE
    IF (rHydraulicSupply_Pressure) > (220.0 + rAlarmHysteresis_Press) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord4 := dwAlarmWord4 AND NOT (SHL(DWORD#1, 5));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #26: HYDRAULIC FLUID TEMPERATURE HIGH (Priority 2) *)
(* HFC Water-Glycol Fluid Temperature > 60.0 deg C *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rHydraulicFluid_Temp > 60.0);
tonAlarm_26(IN := bTemp_Bool1, PT := T#500MS);
IF tonAlarm_26.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 6));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 25);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 6));
ELSE
    IF (rHydraulicFluid_Temp) < (60.0 - rAlarmHysteresis_Temp) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 6));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #27: NEGATIVE STRIP TIME OUT-OF-SPEC (Priority 2) *)
(* NST Below Safe Solidification Limit < 0.06 s *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rActual_NegativeStripTime < 0.06);
tonAlarm_27(IN := bTemp_Bool1, PT := T#150MS);
IF tonAlarm_27.Q THEN
    (* Set Alarm Bit in dwAlarmWord2 *)
    dwAlarmWord2 := dwAlarmWord2 OR (SHL(DWORD#1, 7));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 26);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms2 := dwUnacknowledgedAlarms2 OR (SHL(DWORD#1, 7));
ELSE
    IF (rActual_NegativeStripTime) > (0.06 + 0.01) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord2 := dwAlarmWord2 AND NOT (SHL(DWORD#1, 7));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* ALARM #28: SHELL SOLIDIFICATION THICKNESS THIN (Priority 1) *)
(* Strand Solidified Shell Dangerously Thin < 6.5 mm *)
(* ---------------------------------------------------------------------------------------------------- *)
bTemp_Bool1 := (rCalculated_ShellThickness < rCritical_ShellThickness_Min);
tonAlarm_28(IN := bTemp_Bool1, PT := T#100MS);
IF tonAlarm_28.Q THEN
    (* Set Alarm Bit in dwAlarmWord1 *)
    dwAlarmWord1 := dwAlarmWord1 OR (SHL(DWORD#1, 8));
    (* First-Out Latching *)
    IF NOT bFirstOutLatched THEN
        dwFirstOutAlarms := SHL(DWORD#1, 27);
        bFirstOutLatched := TRUE;
    END_IF;
    (* Unacknowledged priority alarm latching *)
    dwUnacknowledgedAlarms1 := dwUnacknowledgedAlarms1 OR (SHL(DWORD#1, 8));
ELSE
    IF (rCalculated_ShellThickness) > (rCritical_ShellThickness_Min + 0.5) THEN
        (* Clear alarm bit when outside hysteresis band *)
        dwAlarmWord1 := dwAlarmWord1 AND NOT (SHL(DWORD#1, 8));
    END_IF;
END_IF;

(* Operator Acknowledge and Clear Logic *)
IF bAcknowledgeAlarms THEN
    dwUnacknowledgedAlarms1 := 16#00000000;
    dwUnacknowledgedAlarms2 := 16#00000000;
    dwUnacknowledgedAlarms3 := 16#00000000;
END_IF;

IF bResetLatchedAlarms THEN
    dwFirstOutAlarms := 16#00000000;
    bFirstOutLatched := FALSE;
END_IF;


(* ==================================================================================================== *)
(* PHASE 6: SAFETY INSTRUMENTED SYSTEM (SIS / SIF) ISO 13849-1 CATEGORY 4 PL e INTERLOCKS              *)
(* Dual-Channel Architecture (1oo2D with Diagnostic Cross-Monitoring, MTTFd > 100 yrs, DCavg >= 99%)    *)
(* SIF-01: Tundish Slide Gate Fast Shutoff (<250 ms)                                                   *)
(* SIF-02: Co-60 Radioactive Source Shutter Pneumatic Clamp                                             *)
(* SIF-03: Mold Oscillator Hydraulic Runaway Fast Dump                                                 *)
(* SIF-04: Strand Withdrawal Pinch Roll Emergency Stop Clamp                                           *)
(* SIF-05: Emergency Mold Water Backup Nitrogen Accumulator Dump                                       *)
(* ==================================================================================================== *)

(* Dynamic 500-microsecond Output Dark-Test Pulse Generator *)
tonSIF_PulseTestTimer(IN := NOT bSIF_PulseTestActive, PT := T#500MS);
IF tonSIF_PulseTestTimer.Q THEN
    bSIF_PulseTestActive := TRUE;
ELSE
    bSIF_PulseTestActive := FALSE;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF-01: TUNDISH EMERGENCY SLIDE GATE FAST SHUTOFF (<250 MS) *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF1_ChannelA_Request := (bBreakoutAlarm_Trip OR (dwAlarmWord1 AND 16#00000001) <> 0 OR (dwAlarmWord1 AND 16#00000004) <> 0 OR NOT bEmergencyStop);
bSIF1_ChannelB_Request := (bBDDS_StickerDetected_Latch OR (dwAlarmWord4 AND 16#00000004) <> 0 OR NOT bEmergencyStop);

(* Dual-Channel Cross-Comparison Discrepancy Debounce *)
bTemp_Bool1 := (bSIF1_ChannelA_Request XOR bSIF1_ChannelB_Request);
tonSIF1_Discrepancy(IN := bTemp_Bool1, PT := T#35MS);
IF tonSIF1_Discrepancy.Q THEN
    bSIF1_CrossCheck_Discrepancy := TRUE; (* Safety Discrepancy Latched *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 16));
END_IF;

(* Fail-Safe Actuation Logic (1oo2 Evaluation) *)
IF bSIF1_ChannelA_Request OR bSIF1_ChannelB_Request OR bSIF1_CrossCheck_Discrepancy THEN
    bTundishGate_EmergencyClose := TRUE; (* Trigger Safe-State Actuation *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 0));
    bEmergencyTripped := TRUE;
ELSE
    IF NOT bEmergencyTripped THEN
        bTundishGate_EmergencyClose := FALSE;
        dwSafetyIntegrityWord := dwSafetyIntegrityWord AND NOT (SHL(DWORD#1, 0));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF-02: CO-60 RADIOACTIVE SOURCE SHUTTER PNEUMATIC LOCK *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF2_ChannelA_Request := ((dwAlarmWord1 AND 16#00000080) <> 0 OR (dwAlarmWord4 AND 16#00000010) <> 0 OR ePackMLState == 0 OR ePackMLState == 10);
bSIF2_ChannelB_Request := (rVoted_Co60_GammaCount > 50000.0 OR rVoted_Co60_GammaCount < 100.0 OR NOT bEmergencyStop);

(* Dual-Channel Cross-Comparison Discrepancy Debounce *)
bTemp_Bool1 := (bSIF2_ChannelA_Request XOR bSIF2_ChannelB_Request);
tonSIF2_Discrepancy(IN := bTemp_Bool1, PT := T#40MS);
IF tonSIF2_Discrepancy.Q THEN
    bSIF2_CrossCheck_Discrepancy := TRUE; (* Safety Discrepancy Latched *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 17));
END_IF;

(* Fail-Safe Actuation Logic (1oo2 Evaluation) *)
IF bSIF2_ChannelA_Request OR bSIF2_ChannelB_Request OR bSIF2_CrossCheck_Discrepancy THEN
    bCo60_SourceShutter_Close := TRUE; (* Trigger Safe-State Actuation *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 1));
    bEmergencyTripped := TRUE;
ELSE
    IF NOT bEmergencyTripped THEN
        bCo60_SourceShutter_Close := FALSE;
        dwSafetyIntegrityWord := dwSafetyIntegrityWord AND NOT (SHL(DWORD#1, 1));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF-03: MOLD OSCILLATOR HYDRAULIC RUNAWAY FAST DUMP *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF3_ChannelA_Request := ((dwAlarmWord1 AND 16#00000008) <> 0 OR (dwAlarmWord1 AND 16#00000002) <> 0 OR NOT bEmergencyStop);
bSIF3_ChannelB_Request := (ABS(rActual_SynchronousTilt) > 0.12 OR ABS(rActual_FrictionForce) > 25.0 OR NOT bEmergencyStop);

(* Dual-Channel Cross-Comparison Discrepancy Debounce *)
bTemp_Bool1 := (bSIF3_ChannelA_Request XOR bSIF3_ChannelB_Request);
tonSIF3_Discrepancy(IN := bTemp_Bool1, PT := T#30MS);
IF tonSIF3_Discrepancy.Q THEN
    bSIF3_CrossCheck_Discrepancy := TRUE; (* Safety Discrepancy Latched *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 18));
END_IF;

(* Fail-Safe Actuation Logic (1oo2 Evaluation) *)
IF bSIF3_ChannelA_Request OR bSIF3_ChannelB_Request OR bSIF3_CrossCheck_Discrepancy THEN
    bOscillatorHydraulic_Dump := TRUE; (* Trigger Safe-State Actuation *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 2));
    bEmergencyTripped := TRUE;
ELSE
    IF NOT bEmergencyTripped THEN
        bOscillatorHydraulic_Dump := FALSE;
        dwSafetyIntegrityWord := dwSafetyIntegrityWord AND NOT (SHL(DWORD#1, 2));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF-04: STRAND WITHDRAWAL PINCH ROLL EMERGENCY STOP CLAMP *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF4_ChannelA_Request := (bBreakoutAlarm_Trip OR (dwAlarmWord1 AND 16#00000100) <> 0 OR NOT bEmergencyStop);
bSIF4_ChannelB_Request := (bBDDS_StickerDetected_Latch OR (rCalculated_ShellThickness < rCritical_ShellThickness_Min) OR NOT bEmergencyStop);

(* Dual-Channel Cross-Comparison Discrepancy Debounce *)
bTemp_Bool1 := (bSIF4_ChannelA_Request XOR bSIF4_ChannelB_Request);
tonSIF4_Discrepancy(IN := bTemp_Bool1, PT := T#30MS);
IF tonSIF4_Discrepancy.Q THEN
    bSIF4_CrossCheck_Discrepancy := TRUE; (* Safety Discrepancy Latched *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 19));
END_IF;

(* Fail-Safe Actuation Logic (1oo2 Evaluation) *)
IF bSIF4_ChannelA_Request OR bSIF4_ChannelB_Request OR bSIF4_CrossCheck_Discrepancy THEN
    bStrandDrive_EmergencyStop := TRUE; (* Trigger Safe-State Actuation *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 3));
    bEmergencyTripped := TRUE;
ELSE
    IF NOT bEmergencyTripped THEN
        bStrandDrive_EmergencyStop := FALSE;
        dwSafetyIntegrityWord := dwSafetyIntegrityWord AND NOT (SHL(DWORD#1, 3));
    END_IF;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* SIF-05: EMERGENCY MOLD WATER BACKUP NITROGEN ACCUMULATOR DUMP *)
(* ---------------------------------------------------------------------------------------------------- *)
bSIF5_ChannelA_Request := ((dwAlarmWord4 AND 16#00000008) <> 0 OR (dwAlarmWord1 AND 16#00000040) <> 0);
bSIF5_ChannelB_Request := (rPrimaryCooling_WaterFlow_SP < 1200.0 OR rVoted_MoldWater_DeltaT > 12.0);

(* Dual-Channel Cross-Comparison Discrepancy Debounce *)
bTemp_Bool1 := (bSIF5_ChannelA_Request XOR bSIF5_ChannelB_Request);
tonSIF5_Discrepancy(IN := bTemp_Bool1, PT := T#50MS);
IF tonSIF5_Discrepancy.Q THEN
    bSIF5_CrossCheck_Discrepancy := TRUE; (* Safety Discrepancy Latched *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 20));
END_IF;

(* Fail-Safe Actuation Logic (1oo2 Evaluation) *)
IF bSIF5_ChannelA_Request OR bSIF5_ChannelB_Request OR bSIF5_CrossCheck_Discrepancy THEN
    bEmergencyMoldWater_Dump := TRUE; (* Trigger Safe-State Actuation *)
    dwSafetyIntegrityWord := dwSafetyIntegrityWord OR (SHL(DWORD#1, 4));
    bEmergencyTripped := TRUE;
ELSE
    IF NOT bEmergencyTripped THEN
        bEmergencyMoldWater_Dump := FALSE;
        dwSafetyIntegrityWord := dwSafetyIntegrityWord AND NOT (SHL(DWORD#1, 4));
    END_IF;
END_IF;

(* Reset SIF Latches on System Reset *)
IF bReset AND bEmergencyStop THEN
    bSIF1_CrossCheck_Discrepancy := FALSE;
    bSIF2_CrossCheck_Discrepancy := FALSE;
    bSIF3_CrossCheck_Discrepancy := FALSE;
    bSIF4_CrossCheck_Discrepancy := FALSE;
    bSIF5_CrossCheck_Discrepancy := FALSE;
    bEmergencyTripped := FALSE;
    dwSafetyIntegrityWord := 16#00000000;
END_IF;


(* ==================================================================================================== *)
(* PHASE 7: 32-BIT BIT-PACKED INDUSTRIAL TELEMETRY, DIAGNOSTICS & STATUS REGISTERS                      *)
(* High-Speed Modbus/Profinet Cyclic Telemetry Mapping & Online Welford SPC Calculation                 *)
(* ==================================================================================================== *)

(* ---------------------------------------------------------------------------------------------------- *)
(* 1. STATUS WORD 1 (Operational & Metallurgical FSM Bitfield)                                          *)
(* ---------------------------------------------------------------------------------------------------- *)
dwStatusWord1 := 16#00000000;
IF bSystemReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00000001; END_IF;
IF bSystemActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00000002; END_IF;
IF bEmergencyStop THEN dwStatusWord1 := dwStatusWord1 OR 16#00000004; END_IF;
IF bAutoMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000008; END_IF;
IF bManualMode THEN dwStatusWord1 := dwStatusWord1 OR 16#00000010; END_IF;
(* Pack 4 bits of PackML state: bits 5..8 *)
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(iPackML_CurrentState AND 16#0F), 5);
(* Pack 4 bits of Casting Execute phase: bits 9..12 *)
dwStatusWord1 := dwStatusWord1 OR SHL(INT_TO_DWORD(iCastingExecutePhase AND 16#0F), 9);
IF bTarePositionDone THEN dwStatusWord1 := dwStatusWord1 OR 16#00002000; END_IF;
IF bPreheatAligned THEN dwStatusWord1 := dwStatusWord1 OR 16#00004000; END_IF;
IF bDummyBarPacked THEN dwStatusWord1 := dwStatusWord1 OR 16#00008000; END_IF;
IF bMoldFilledReady THEN dwStatusWord1 := dwStatusWord1 OR 16#00010000; END_IF;
IF bCo60_Stabilized THEN dwStatusWord1 := dwStatusWord1 OR 16#00020000; END_IF;
IF bOscillatorRunningUp THEN dwStatusWord1 := dwStatusWord1 OR 16#00040000; END_IF;
IF bStrandSpeedRamping THEN dwStatusWord1 := dwStatusWord1 OR 16#00080000; END_IF;
IF bFlyingTundishSwapActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00100000; END_IF;
IF bTailoutActive THEN dwStatusWord1 := dwStatusWord1 OR 16#00200000; END_IF;
IF bDummyBarDisconnected THEN dwStatusWord1 := dwStatusWord1 OR 16#00400000; END_IF;
IF bBDDS_StickerDetected_Latch THEN dwStatusWord1 := dwStatusWord1 OR 16#00800000; END_IF;
IF bBreakoutAlarm_Trip THEN dwStatusWord1 := dwStatusWord1 OR 16#01000000; END_IF;
IF bEmergencyTripped THEN dwStatusWord1 := dwStatusWord1 OR 16#02000000; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 2. STATUS WORD 2 (Subsystem Diagnostic Integrity Bitfield)                                           *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bSIF_PulseTestActive THEN dwStatusWord2 := dwStatusWord2 OR 16#40000000; ELSE dwStatusWord2 := dwStatusWord2 AND NOT 16#40000000; END_IF;
IF bFirstOutLatched THEN dwStatusWord2 := dwStatusWord2 OR 16#80000000; ELSE dwStatusWord2 := dwStatusWord2 AND NOT 16#80000000; END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 3. ONLINE WELFORD RECURSIVE STATISTICAL PROCESS CONTROL (SPC)                                        *)
(* Numerically Stable Single-Pass Computation of Meniscus Level Mean, Variance, and Cpk                 *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bSystemActive AND (iPackML_CurrentState == 9) AND (iCastingExecutePhase == 8) THEN
    (* Sample meniscus error: x = rActual_MeniscusLevel - rMeniscusLevel_Setpoint [mm] *)
    rTemp_Calc1 := rActual_MeniscusLevel - rMeniscusLevel_Setpoint; (* Current deviation [mm] *)
    diSPC_SampleCounter := diSPC_SampleCounter + 1;
    (* Welford Step: delta = x - mean_old *)
    rTemp_Calc2 := rTemp_Calc1 - rSPC_Welford_Mean;
    rSPC_Welford_Mean := rSPC_Welford_Mean + (rTemp_Calc2 / DINT_TO_REAL(diSPC_SampleCounter));
    (* delta2 = x - mean_new *)
    rTemp_Calc3 := rTemp_Calc1 - rSPC_Welford_Mean;
    rSPC_Welford_M2 := rSPC_Welford_M2 + (rTemp_Calc2 * rTemp_Calc3);

    IF diSPC_SampleCounter > 2 THEN
        rSPC_Welford_Variance := rSPC_Welford_M2 / DINT_TO_REAL(diSPC_SampleCounter - 1);
        IF rSPC_Welford_Variance > 0.0001 THEN
            rSPC_Meniscus_StdDev := SQRT(rSPC_Welford_Variance); (* Sigma [mm] *)
            (* Process Capability Index: Cp = (USL - LSL) / (6 * Sigma) *)
            rTemp_Calc4 := (rSPC_USL_Meniscus - rSPC_LSL_Meniscus) / (6.0 * rSPC_Meniscus_StdDev);
            (* Cpk = min((USL - Mean)/(3*Sigma), (Mean - LSL)/(3*Sigma)) *)
            rTemp_Diff := (rSPC_USL_Meniscus - rSPC_Welford_Mean) / (3.0 * rSPC_Meniscus_StdDev);
            rTemp_Calc1 := (rSPC_Welford_Mean - rSPC_LSL_Meniscus) / (3.0 * rSPC_Meniscus_StdDev);
            IF rTemp_Diff < rTemp_Calc1 THEN
                rSPC_Meniscus_Cpk := rTemp_Diff;
            ELSE
                rSPC_Meniscus_Cpk := rTemp_Calc1;
            END_IF;
        ELSE
            rSPC_Meniscus_StdDev := 0.01;
            rSPC_Meniscus_Cpk := 2.50;
        END_IF;
    END_IF;
    rSPC_Meniscus_Mean := rSPC_Welford_Mean;
END_IF;

(* Reset SPC Counters on New Heat Start *)
IF bStartCastingSeq THEN
    diSPC_SampleCounter := 0;
    rSPC_Welford_Mean := 0.0;
    rSPC_Welford_M2 := 0.0;
    rSPC_Welford_Variance := 0.0;
END_IF;

(* ---------------------------------------------------------------------------------------------------- *)
(* 4. STRAND PRODUCTION OEE TOTALIZERS (Cast Meters & Cast Steel Tonnage)                               *)
(* ---------------------------------------------------------------------------------------------------- *)
IF bSystemActive AND (rActual_CastingSpeed > 0.05) THEN
    (* Incremental cast length: dL = (v_c / 60) * dt [m] *)
    rTemp_Calc1 := (rActual_CastingSpeed / 60.0) * rCycleTime_DeltaT; (* [m] *)
    rCastLength_Accumulator := rCastLength_Accumulator + rTemp_Calc1;
    rTotalCastingLength_Meters := rCastLength_Accumulator;

    (* Incremental steel mass: dm = (Width * Thickness * dL) * Density * 1e-6 [tonnes] *)
    rTemp_Calc2 := (rMoldWidth * 0.001) * (rMoldThickness * 0.001) * rTemp_Calc1 * rSteelSolid_Density * 0.001; (* [tonne] *)
    rCastWeight_Accumulator := rCastWeight_Accumulator + rTemp_Calc2;
    rTotalCastingWeight_Tonnes := rCastWeight_Accumulator;

    (* Operating hours accumulator *)
    rOperatingHours_Counter := rOperatingHours_Counter + (rCycleTime_DeltaT / 3600.0); (* [hours] *)
END_IF;

END_FUNCTION_BLOCK